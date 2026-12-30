import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';

import 'package:path/path.dart' as p;

import '../../../core/network/relay.dart';
import '../../../core/storage/vault.dart';
import '../../../core/storage/database.dart';
import '../domain/config.dart';
import '../../api_keys/data/key_repository.dart';
import 'environment.dart';

Directory codexDirectory() {
  final env = Platform.environment;
  final home = env['CODEX_HOME'];
  return Directory(
    home != null && home.isNotEmpty
        ? home
        : p.join(env[Platform.isWindows ? 'USERPROFILE' : 'HOME']!, '.codex'),
  );
}

typedef Preview = ({
  String text,
  String before,
  String variable,
  Choice? choice,
});

abstract interface class Integration {
  Future<String> inspect();
  Future<Preview> preview(Choice? choice);
  Future<void> apply(Preview preview);
}

class CodexFiles implements Integration {
  CodexFiles(
    this.home,
    this.db,
    this.keys,
    this.env,
    this.vault, {
    this.time = const Clock(),
  });
  final Clock time;
  final Directory home;
  final Database db;
  final KeyRepository keys;
  final Environment env;
  final Vault vault;
  File get config => File(p.join(home.path, 'config.toml'));
  String get slot => 'codex.${digest(config.absolute.path)}';
  Future<Json?> get metadata => db.read('codex', slot);
  Future<Patch> _patch(Json meta) async {
    final data = await content(
      File(p.join(home.path, '.clirelay-${meta['backup']}.json')),
    );
    if (digest(data) != meta['patch']) {
      throw conflict;
    }
    return Patch.read(object(jsonDecode(data)));
  }

  @override
  Future<String> inspect() async {
    final meta = await metadata;
    final text = await content(config);
    final parsed = parseConfig(text);
    if (meta == null) {
      return '${config.path}\n${text.isEmpty ? 'No configuration yet' : 'Current provider · ${parsed['model_provider'] ?? 'default'}'}';
    }
    (await _patch(meta)).undo(text);
    return '${config.path}\nManaged · ${meta['mode']} · ${meta['model']} · key ${meta['id']} · ${meta['scope']} environment\nBackup · config.toml.${meta['backup']}.bak';
  }

  Future<
    ({String original, Patch? patch, String? prior, Exposure scope, Json? meta})
  >
  _read(String current, Choice? c) async {
    final meta = await metadata;
    if (c == null && meta == null) {
      throw conflict;
    }
    final scope = meta == null
        ? c!.exposure
        : Exposure.values.byName(meta['scope']);
    if (c != null && scope != c.exposure) {
      throw conflict;
    }
    final original = meta == null
        ? current
        : (await _patch(meta)).undo(current);
    final patch = c == null ? null : Patch.plan(original, c);
    final prior = await env.read(scope);
    if (meta != null && digest(prior) != meta['variable']) {
      throw conflict;
    }
    return (
      original: original,
      patch: patch,
      prior: prior,
      scope: scope,
      meta: meta,
    );
  }

  @override
  Future<Preview> preview(Choice? choice) async {
    if (choice != null) {
      await keys.verify(choice.id, choice.model);
    }
    final current = await content(config);
    final info = await _read(current, choice);
    final patch = info.patch;
    patch?.apply(info.original);
    final summary = patch == null
        ? 'Remove managed provider and restore previous defaults and environment.'
        : '${patch.lines.isEmpty ? '' : 'Replace existing root settings: ${patch.lines.keys.join(', ')}\n'}${patch.root}${patch.tables}';
    final variable = info.scope == Exposure.external
        ? 'Set CLIRELAY_API_KEY yourself before starting Codex.'
        : '${info.scope.name} environment · ${info.prior == null ? 'set' : 'replace existing'} CLIRELAY_API_KEY (masked).';
    return (
      text:
          '$summary\n$variable\nA private backup will be saved in ${home.path}.',
      before: digest(current),
      variable: digest(info.prior),
      choice: choice,
    );
  }

  @override
  Future<void> apply(Preview preview) async {
    final c = preview.choice;
    final key = c == null ? null : await keys.verify(c.id, c.model);
    final current = await content(config);
    if (digest(current) != preview.before) {
      throw conflict;
    }
    final info = await _read(current, c);
    if (digest(info.prior) != preview.variable) {
      throw conflict;
    }
    final next = info.patch?.apply(info.original) ?? info.original;
    final stamp = time.now().microsecondsSinceEpoch.toString();
    await atomic(File('${config.path}.$stamp.bak'), current);
    final patchText = jsonEncode(info.patch);
    if (c != null) {
      await atomic(File(p.join(home.path, '.clirelay-$stamp.json')), patchText);
    }
    final external = info.scope == Exposure.external;
    String? value = external ? null : key;
    if (!external) {
      if (c == null) {
        final saved = await vault.read(slot);
        if (saved == null) {
          throw conflict;
        }
        value = object(jsonDecode(saved))['previous'];
      } else if (info.meta == null) {
        await vault.save(slot, jsonEncode({'previous': info.prior}));
      }
    }
    await env.write(info.scope, info.prior, value);
    var written = false;
    try {
      await atomic(config, next, expected: current);
      written = true;
      if (c == null) {
        await db.clear('codex', slot);
      } else {
        await db.put('codex', slot, {
          'scope': c.exposure.name,
          'mode': c.mode.name,
          'id': c.id,
          'model': c.model,
          'patch': digest(patchText),
          'backup': stamp,
          'variable': digest(value),
        });
      }
    } catch (_) {
      if (written) {
        await atomic(config, current, expected: next);
      }
      await env.write(info.scope, value, info.prior);
      rethrow;
    }
    if (c == null && !external) {
      await vault.save(slot, null);
    }
  }
}
