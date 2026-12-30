import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/failure.dart';
import '../domain/config.dart';

String digest(String? text) =>
    sha256.convert(utf8.encode(jsonEncode(text))).toString();
Future<String> content(File file) async {
  if (await FileSystemEntity.isLink(file.path)) {
    throw conflict;
  }
  return await file.exists() ? file.readAsString() : '';
}

Future<void> atomic(File target, String value, {String? expected}) async {
  await target.parent.create(recursive: true);
  final temp = await target.parent.createTemp('.companion-');
  try {
    final file = File(p.join(temp.path, 'pending'));
    await file.create(exclusive: true);
    if (Platform.isLinux &&
        (await Process.run('/usr/bin/chmod', ['600', file.path])).exitCode !=
            0) {
      throw const Failure(Problem.permission);
    }
    await file.writeAsString(value, flush: true);
    if (expected != null && await content(target) != expected) {
      throw conflict;
    }
    await file.rename(target.path);
  } finally {
    await temp.delete(recursive: true);
  }
}

abstract interface class Environment {
  Future<String?> read(Exposure scope);
  Future<void> write(Exposure scope, String? previous, String? next);
}

class SystemEnvironment implements Environment {
  static const name = 'CLIRELAY_API_KEY';
  final _line = RegExp(
    r'^[ \t]*(?:export[ \t]+)?CLIRELAY_API_KEY[ \t]*=([^\r\n]*)',
    multiLine: true,
  );
  File _file(Exposure scope) => File(
    scope == Exposure.machine
        ? '/etc/environment'
        : p.join(
            Platform.environment['XDG_CONFIG_HOME'] ??
                p.join(Platform.environment['HOME']!, '.config'),
            'environment.d',
            '90-clirelay.conf',
          ),
  );
  Future<String?> _windows(
    Exposure scope, {
    bool write = false,
    String? value,
  }) async {
    final target = scope == Exposure.machine ? 'Machine' : 'User';
    final exe = p.join(
      Platform.environment['SystemRoot']!,
      'System32',
      'WindowsPowerShell',
      'v1.0',
      'powershell.exe',
    );
    final script = write
        ? """\$ErrorActionPreference='Stop'
 \$value=[Console]::In.ReadToEnd()
 [Environment]::SetEnvironmentVariable('$name',\$value,'$target')
 """
        : "[Console]::Write([Environment]::GetEnvironmentVariable('$name','$target'))";
    final process = await Process.start(exe, [
      '-NoProfile',
      '-NonInteractive',
      '-Command',
      script,
    ]);
    process.stdin.write(value ?? '');
    await process.stdin.close();
    final result = process.stdout.transform(utf8.decoder).join();
    await process.stderr.drain<void>();
    if (await process.exitCode != 0) {
      throw const Failure(Problem.permission);
    }
    final raw = await result;
    return raw.isEmpty ? null : raw;
  }

  @override
  Future<String?> read(Exposure scope) async {
    if (scope == Exposure.external) {
      return null;
    }
    if (Platform.isWindows) {
      return _windows(scope);
    }
    return _extract(await content(_file(scope)));
  }

  String? _extract(String text) {
    final matches = _line.allMatches(text);
    if (matches.length > 1) {
      throw conflict;
    }
    final value = matches.firstOrNull?[1];
    if (value != null && !RegExp(r'^[A-Za-z0-9_./+=:-]+$').hasMatch(value)) {
      throw conflict;
    }
    return value;
  }

  @override
  Future<void> write(Exposure scope, String? previous, String? next) async {
    if (scope == Exposure.external) {
      return;
    }
    if (Platform.isWindows) {
      if (await read(scope) != previous) {
        throw conflict;
      }
      await _windows(scope, write: true, value: next);
    } else {
      if (next != null && !RegExp(r'^[A-Za-z0-9_./+=:-]+$').hasMatch(next)) {
        throw conflict;
      }
      final file = _file(scope);
      final text = await content(file);
      if (_extract(text) != previous) {
        throw conflict;
      }
      final line = next == null ? '' : '$name=$next';
      final updated = previous == null
          ? '$text${text.isEmpty || text.endsWith('\n') ? '' : '\n'}$line\n'
          : text.replaceFirst(_line, line);
      if (scope == Exposure.machine) {
        // The elevated helper only edits the fixed variable in the fixed system file.
        final process = await Process.start('/usr/bin/pkexec', [
          '/bin/sh',
          '-c',
          r'''
 set -eu
 file=/etc/environment
 test -f "$file" && test ! -L "$file" || exit 1
 IFS= read -r expected
 IFS= read -r value
 case "$value" in *[!A-Za-z0-9_./+=:-]*) exit 1;; esac
 test "$(sha256sum "$file" | cut -d' ' -f1)" = "$expected" || exit 1
 tmp=$(mktemp /etc/.clirelay.XXXXXX)
 trap 'rm -f "$tmp"' EXIT
 sed -E '/^[[:space:]]*(export[[:space:]]+)?CLIRELAY_API_KEY[[:space:]]*=/d' "$file" >"$tmp"
 if test -n "$value"; then printf '\nCLIRELAY_API_KEY=%s\n' "$value" >>"$tmp"; fi
 chmod --reference="$file" "$tmp"
 mv "$tmp" "$file"
 ''',
        ]);
        process.stdin.writeln(sha256.convert(utf8.encode(text)));
        process.stdin.writeln(next ?? '');
        await process.stdin.close();
        await process.stderr.drain<void>();
        if (await process.exitCode != 0) {
          throw const Failure(Problem.permission);
        }
      } else {
        await atomic(file, updated, expected: text);
      }
    }
    if (await read(scope) != next) {
      throw const Failure(Problem.permission);
    }
  }
}
