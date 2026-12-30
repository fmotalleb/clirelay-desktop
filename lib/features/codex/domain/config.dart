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
const conflict = Failure(Problem.conflict);
Map<String, dynamic> parseConfig(String text) {
  try {
    return TomlDocument.parse(text).toMap();
  } catch (_) {
    throw conflict;
  }
}

class Patch {
  const Patch(this.root, this.tables, this.lines);
  final String root, tables;
  final Map<String, String> lines;
  Map<String, dynamic> toJson() => {
    'root': root,
    'tables': tables,
    'lines': lines,
  };
  factory Patch.read(Map<String, dynamic> data) => Patch(
    data['root'],
    data['tables'],
    Map<String, String>.from(data['lines']),
  );
  static const marker = '# CLIRelay Companion';
  static final assignment = RegExp(
    r'''^[ \t]*(model_provider|model)[ \t]*=[ \t]*("[^"\r\n]*"|'[^'\r\n]*')[ \t]*(?:#[^\r\n]*)?\r?$''',
    multiLine: true,
  );
  static String reserved(String key) => '$marker saved $key';
  static Patch plan(String text, Choice c) {
    final config = parseConfig(text);
    if (text.contains(marker)) {
      throw conflict;
    }
    for (final id in [c.profile, c.provider]) {
      if (!RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(id)) {
        throw conflict;
      }
    }
    if (config['model_providers']?[c.provider] != null ||
        c.mode != Mode.desktop && config['profiles']?[c.profile] != null) {
      throw conflict;
    }
    final root = <String, String>{};
    final settings =
        'model_provider = ${jsonEncode(c.provider)}\nmodel = ${jsonEncode(c.model)}\n';
    if (c.mode != Mode.cli) {
      final firstTable =
          RegExp(r'^[ \t]*\[', multiLine: true).firstMatch(text)?.start ??
          text.length;
      for (final key in ['model_provider', 'model']) {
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
    final tables =
        '\n$marker begin\n[model_providers.${c.provider}]\nname = "CLIRelay Companion"\nbase_url = ${jsonEncode('${c.base}/v1/')}\nwire_api = "responses"\nenv_key = "CLIRELAY_API_KEY"\nrequires_openai_auth = false\n${c.mode == Mode.desktop ? '' : '\n[profiles.${c.profile}]\n$settings'}$marker end\n';
    return Patch(
      c.mode == Mode.cli ? '' : '$marker defaults\n$settings',
      tables,
      root,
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
    // Reject additions to a managed table that would change their parent on removal.
    final after = current.split(tables).last;
    final leading = after.split(RegExp(r'^[ \t]*\[', multiLine: true)).first;
    if (leading
        .split('\n')
        .any((s) => s.trim().isNotEmpty && !s.trim().startsWith('#'))) {
      throw conflict;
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
