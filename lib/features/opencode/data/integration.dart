import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:path/path.dart' as p;

import '../../../core/network/relay.dart';
import '../../api_keys/data/key_repository.dart';
import '../../codex/data/environment.dart';
import '../../codex/domain/config.dart';

Directory opencodeDirectory() {
  final environment = Platform.environment;
  if (Platform.isWindows) {
    final appData = environment['APPDATA'];
    if (appData != null && appData.isNotEmpty) {
      return Directory(p.join(appData, 'opencode'));
    }
  }
  return Directory(
    p.join(
      environment['XDG_CONFIG_HOME'] ??
          p.join(environment['HOME'] ?? environment['USERPROFILE']!, '.config'),
      'opencode',
    ),
  );
}

typedef OpenCodeChoice = ({
  String base,
  String id,
  String model,
  String provider,
  Exposure exposure,
});

class OpenCodeStatus {
  const OpenCodeStatus(
    this.path, {
    this.provider,
    this.base,
    this.model,
    this.models = 0,
    this.freeProvider = 'clirelay',
  });
  final String path;
  final String? provider, base, model;
  final int models;
  final String freeProvider;
  bool get managed => provider != null && base != null;
}

typedef OpenCodePreview = ({
  String text,
  String before,
  String variable,
  OpenCodeChoice choice,
  String next,
});

abstract interface class OpenCodeIntegration {
  Future<OpenCodeStatus> inspect();
  Future<OpenCodePreview> preview(OpenCodeChoice choice);
  Future<void> apply(OpenCodePreview preview);
}

class OpenCodeFiles implements OpenCodeIntegration {
  OpenCodeFiles(
    this.home,
    this.keys,
    this.environment, {
    this.time = const Clock(),
  });

  final Directory home;
  final KeyRepository keys;
  final Environment environment;
  final Clock time;

  File get config => File(p.join(home.path, 'opencode.json'));
  File get jsonc => File(p.join(home.path, 'opencode.jsonc'));
  File get target =>
      config.existsSync() || !jsonc.existsSync() ? config : jsonc;

  @override
  Future<OpenCodeStatus> inspect() async {
    final file = target;
    final parsed = await _read(file);
    final provider = parsed['provider'];
    if (provider is! Json) return OpenCodeStatus(file.path);
    for (final entry in provider.entries) {
      final value = entry.value;
      if (value is! Json) continue;
      final options = value['options'];
      if (options is! Json || options['baseURL'] is! String) continue;
      final base = _base(options['baseURL'] as String);
      if (base == null || options['apiKey'] != '{env:CLIRELAY_API_KEY}') {
        continue;
      }
      final models = value['models'];
      return OpenCodeStatus(
        file.path,
        provider: entry.key,
        base: base,
        model: models is Json && models.isNotEmpty ? models.keys.first : null,
        models: models is Json ? models.length : 0,
      );
    }
    var free = 'clirelay';
    for (var n = 2; provider.containsKey(free); n++) {
      free = 'clirelay-$n';
    }
    return OpenCodeStatus(file.path, freeProvider: free);
  }

  @override
  Future<OpenCodePreview> preview(OpenCodeChoice choice) async {
    final verified = await keys.verify(choice.id, choice.model);
    final current = await content(target);
    final parsed = await _read(target);
    final next = _updated(parsed, choice, verified.models);
    final previous = choice.exposure == Exposure.external
        ? null
        : await environment.read(choice.exposure);
    return (
      text:
          'Provider · ${choice.provider}\n'
          'Endpoint · ${choice.base}/v1/\n'
          'API key · ${choice.id}\n'
          'Model list · ${verified.models.length} models from this API key.\n'
          '${choice.exposure == Exposure.external ? 'Set CLIRELAY_API_KEY yourself before starting OpenCode.' : 'Set CLIRELAY_API_KEY in the ${choice.exposure.name} environment.'}\n'
          'The existing OpenCode settings will be preserved.',
      before: digest(current),
      variable: digest(previous),
      choice: choice,
      next: next,
    );
  }

  @override
  Future<void> apply(OpenCodePreview preview) async {
    final verified = await keys.verify(preview.choice.id, preview.choice.model);
    final current = await content(target);
    if (digest(current) != preview.before) throw conflict;
    final parsed = await _read(target);
    final next = _updated(parsed, preview.choice, verified.models);
    if (next != preview.next) throw conflict;
    final previous = preview.choice.exposure == Exposure.external
        ? null
        : await environment.read(preview.choice.exposure);
    if (digest(previous) != preview.variable) throw conflict;
    final value = preview.choice.exposure == Exposure.external
        ? null
        : verified.secret;
    if (preview.choice.exposure != Exposure.external) {
      await environment.write(preview.choice.exposure, previous, value);
    }
    var written = false;
    try {
      await atomic(target, next, expected: current);
      written = true;
    } catch (_) {
      if (written) await atomic(target, current, expected: next);
      if (preview.choice.exposure != Exposure.external) {
        await environment.write(preview.choice.exposure, value, previous);
      }
      rethrow;
    }
  }

  Future<Json> _read(File file) async {
    final text = await content(file);
    if (text.trim().isEmpty) return {};
    try {
      return object(jsonDecode(_jsonc(text)));
    } catch (_) {
      throw conflict;
    }
  }

  String _jsonc(String text) {
    final out = StringBuffer();
    var string = false;
    var escaped = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (string) {
        out.write(c);
        if (escaped) {
          escaped = false;
        } else if (c == r'\') {
          escaped = true;
        } else if (c == '"') {
          string = false;
        }
        continue;
      }
      if (c == '"') {
        string = true;
        out.write(c);
      } else if (c == '/' && i + 1 < text.length && text[i + 1] == '/') {
        while (i < text.length && text[i] != '\n') {
          i++;
        }
        out.write('\n');
      } else if (c == '/' && i + 1 < text.length && text[i + 1] == '*') {
        i += 2;
        while (i + 1 < text.length && !(text[i] == '*' && text[i + 1] == '/')) {
          i++;
        }
        i++;
      } else {
        out.write(c);
      }
    }
    return out.toString().replaceAll(RegExp(r',\s*([}\]])'), r'$1');
  }

  String? _base(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      return null;
    }
    final path = uri.path
        .replaceFirst(RegExp(r'/v1/?$'), '')
        .replaceFirst(RegExp(r'/$'), '');
    return '${uri.origin}$path';
  }

  String _updated(Json parsed, OpenCodeChoice choice, List<String> models) {
    final next = jsonDecode(jsonEncode(parsed)) as Json;
    final providers = next['provider'] is Json
        ? next['provider'] as Json
        : <String, dynamic>{};
    next['provider'] = providers;
    providers[choice.provider] = {
      ...(providers[choice.provider] is Json
          ? providers[choice.provider] as Json
          : const <String, dynamic>{}),
      'npm': '@ai-sdk/openai-compatible',
      'name': 'CLI Relay',
      'options': {
        'baseURL': '${choice.base}/v1/',
        'apiKey': '{env:CLIRELAY_API_KEY}',
      },
      'models': {
        for (final id in models) id: {'name': id},
      },
    };
    return '${const JsonEncoder.withIndent('  ').convert(next)}\n';
  }
}
