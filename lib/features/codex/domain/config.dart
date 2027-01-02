import 'dart:convert';

import 'package:toml/toml.dart';

import '../../../core/errors/failure.dart';

enum Mode { cli, desktop, both }

enum Exposure { user, machine, external }

typedef Choice = ({
  String base,
  String id,
  String model,
  String profile,
  String provider,
  Mode mode,
  Exposure exposure,
});

sealed class CodexChange {
  const CodexChange();
}

final class Configure extends CodexChange {
  const Configure(this.choice);
  final Choice choice;
}

enum Restore implements CodexChange { previous, defaults }

const routingKeys = {
  'model',
  'model_provider',
  'model_catalog_json',
  'profile',
  'openai_base_url',
};

const conflict = Failure(Problem.conflict);
Map<String, dynamic> parseConfig(String text) {
  try {
    return TomlDocument.parse(text).toMap();
  } catch (_) {
    throw conflict;
  }
}

// Walk complete TOML expressions so a table, embedded string or inline
// comment that resembles a root assignment is never treated as one.
String restoreDefaults(String text) {
  parseConfig(text);
  if (text.contains(Patch.marker)) {
    throw conflict;
  }
  final out = StringBuffer();
  var start = 0;
  while (start < text.length) {
    final result = TomlExpression.parser.parse(text, start: start);
    final expression = result.value;
    if (expression is TomlTable) {
      out.write(text.substring(start));
      break;
    }
    final end = result.position;
    final next = end == text.length ? end : end + (text[end] == '\r' ? 2 : 1);
    if (expression is TomlKeyValuePair &&
        expression.key.parts.length == 1 &&
        routingKeys.contains(expression.key.childKey.name)) {
      if (expression.value is! TomlString) {
        throw conflict;
      }
      final line = text.substring(start, end).trimLeft();
      final pair = TomlKeyValuePair.parser.parse(line);
      final comment = line.substring(pair.position).trimLeft();
      if (comment.isNotEmpty) {
        out.write(comment + text.substring(end, next));
      }
    } else {
      out.write(text.substring(start, next));
    }
    start = next;
  }
  final updated = out.toString();
  if (parseConfig(updated).keys.any(routingKeys.contains)) {
    throw conflict;
  }
  return updated;
}

// Only share a provider whose connection and authentication match the
// settings Companion would generate. Leave custom credentials and headers alone.
String? reusableBase(Object? provider) {
  if (provider
      case {
        'name': String _,
        'base_url': String url,
        'wire_api': 'responses',
        'env_key': 'CLIRELAY_API_KEY',
        'requires_openai_auth': false,
      }
      when provider.length == 5) {
    return RegExp(r'^(.+)/v1/?$').firstMatch(url)?.group(1);
  }
  return null;
}

class Patch {
  const Patch(this.root, this.tables, this.lines, {this.reusedProvider});
  final String root, tables;
  // Generated provider description for inspection only. The existing TOML
  // stays outside our managed blocks and must survive undo.
  final String? reusedProvider;
  final Map<String, String> lines;
  Map<String, dynamic> toJson() => {
    'root': root,
    'tables': tables,
    'lines': lines,
    if (reusedProvider != null) 'reusedProvider': reusedProvider,
  };
  factory Patch.read(Map<String, dynamic> data) => Patch(
    data['root'],
    data['tables'],
    Map<String, String>.from(data['lines']),
    reusedProvider: data['reusedProvider'] as String?,
  );
  static const marker = '# CLIRelay Companion';
  static final assignment = RegExp(
    r'''^[ \t]*(model_provider|model|model_catalog_json)[ \t]*=[ \t]*("(?:\\.|[^"\\\r\n])*"|'[^'\r\n]*')[ \t]*(?:#[^\r\n]*)?\r?$''',
    multiLine: true,
  );
  static String reserved(String key) => '$marker saved $key';
  static Patch plan(String text, Choice c, {String? catalog}) {
    final config = parseConfig(text);
    if (text.contains(marker)) {
      throw conflict;
    }
    for (final id in [c.profile, c.provider]) {
      if (!RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(id)) {
        throw conflict;
      }
    }
    final existing = config['model_providers']?[c.provider];
    if (existing != null && reusableBase(existing) != c.base) {
      throw const Failure(Problem.providerTaken);
    }
    if (c.mode != Mode.desktop && config['profiles']?[c.profile] != null) {
      throw const Failure(Problem.profileTaken);
    }
    final root = <String, String>{};
    final settings =
        'model_provider = ${jsonEncode(c.provider)}\nmodel = ${jsonEncode(c.model)}\n'
        '${catalog == null ? '' : 'model_catalog_json = ${jsonEncode(catalog)}\n'}';
    if (c.mode != Mode.cli) {
      final firstTable =
          RegExp(r'^[ \t]*\[', multiLine: true).firstMatch(text)?.start ??
          text.length;
      for (final key in [
        'model_provider',
        'model',
        if (catalog != null) 'model_catalog_json',
      ]) {
        if (!config.containsKey(key)) {
          continue;
        }
        final matches = assignment
            .allMatches(text.substring(0, firstTable))
            .where((m) => m[1] == key);
        if (matches.length != 1 ||
            parseConfig(matches.single[0]!)[key] != config[key]) {
          throw conflict;
        }
        root[key] = matches.single[0]!;
      }
    }
    final provider =
        '[model_providers.${c.provider}]\nname = "CLIRelay Companion"\n'
        'base_url = ${jsonEncode('${c.base}/v1/')}\nwire_api = "responses"\n'
        'env_key = "CLIRELAY_API_KEY"\nrequires_openai_auth = false\n';
    final tables = [
      if (existing == null) provider,
      if (c.mode != Mode.desktop) '[profiles.${c.profile}]\n$settings',
    ].join('\n');
    return Patch(
      c.mode == Mode.cli ? '' : '$marker defaults\n$settings',
      tables.isEmpty ? '' : '\n$marker begin\n$tables$marker end\n',
      root,
      reusedProvider: existing == null ? null : provider,
    );
  }

  String apply(String text) {
    var out = text;
    for (final entry in lines.entries) {
      out = out.replaceFirst(
        RegExp('^${RegExp.escape(entry.value)}\$', multiLine: true),
        reserved(entry.key),
      );
    }
    out = root + out + tables;
    parseConfig(out);
    return out;
  }

  String undo(String current) {
    final parsed = parseConfig(current);
    if (!current.contains(tables) || !current.contains(root)) {
      throw conflict;
    }
    if (tables.isNotEmpty) {
      // Reject additions that would change their parent on removal.
      final after = current.split(tables).last;
      final leading = after.split(RegExp(r'^[ \t]*\[', multiLine: true)).first;
      if (leading
          .split('\n')
          .any((s) => s.trim().isNotEmpty && !s.trim().startsWith('#'))) {
        throw conflict;
      }
    }
    var out = current.replaceFirst(tables, '').replaceFirst(root, '');
    for (final entry in lines.entries) {
      if (!out.contains(reserved(entry.key))) {
        throw conflict;
      }
      out = out.replaceFirst(reserved(entry.key), entry.value);
    }
    final restored = parseConfig(out);
    if (parsed.isEmpty || restored.isEmpty && out.contains(marker)) {
      throw conflict;
    }
    return out;
  }
}
