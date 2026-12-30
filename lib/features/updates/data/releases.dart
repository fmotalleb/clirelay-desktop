import 'dart:ffi';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';

import '../../../core/errors/failure.dart';
import '../../../core/network/relay.dart';

typedef Release = ({
  Version version,
  String notes,
  String digest,
  Uri url,
  String name,
});
const invalidUpdate = Failure(Problem.update);
String artifactName(Abi abi) => switch (abi) {
  Abi.linuxX64 => 'clirelay-companion-linux-amd64.deb',
  Abi.linuxArm64 => 'clirelay-companion-linux-arm64.deb',
  Abi.windowsX64 => 'clirelay-companion-windows-amd64.exe',
  Abi.windowsArm64 => 'clirelay-companion-windows-arm64.exe',
  _ => throw invalidUpdate,
};
Uri secureUri(String input) {
  final uri = Uri.parse(input);
  if (uri.scheme != 'https' ||
      uri.authority.contains('@') ||
      uri.host.isEmpty ||
      uri.hasFragment) {
    throw invalidUpdate;
  }
  return uri;
}

Release? newest(
  List<Json> releases,
  String current,
  bool prerelease,
  String name,
) {
  Release? result;
  final installed = Version.parse(current);
  for (final item in releases) {
    if (item['draft'] == true) {
      continue;
    }
    Version version;
    try {
      version = Version.parse(
        identifier(item['tag_name']).replaceFirst(RegExp('^v'), ''),
      );
    } on FormatException {
      continue;
    }
    if (!prerelease && (version.isPreRelease || item['prerelease'] == true) ||
        version <= (result?.version ?? installed)) {
      continue;
    }
    final asset = records(item['assets'])
        .where((a) => a['name'] == name)
        .firstOrNull;
    if (asset == null) {
      throw invalidUpdate;
    }
    final digest = asset['digest'];
    if (digest is! String ||
        !RegExp(r'^sha256:[a-f0-9]{64}$').hasMatch(digest)) {
      throw invalidUpdate;
    }
    result = (
      version: version,
      name: name,
      notes: item['body'] ?? '',
      digest: digest.substring(7),
      url: secureUri(asset['browser_download_url']),
    );
  }
  return result;
}

abstract interface class Releases {
  Future<Release?> check(String source, bool prerelease);
  Future<File> download(Release release, void Function(double) progress);
  Future<void> install(Release release, File file);
}

class Distribution implements Releases {
  Distribution(this.version);
  final String version;
  final _client = Dio(
    BaseOptions(
      followRedirects: false,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 45),
      headers: {'User-Agent': 'CLIRelay-Companion'},
    ),
  );
  @override
  Future<Release?> check(String source, bool prerelease) async {
    final response = await _client.getUri(secureUri(source));
    return newest(
      records(response.data),
      version,
      prerelease,
      artifactName(Abi.current()),
    );
  }

  Future<void> verify(File file, String expected) async {
    if ((await sha256.bind(file.openRead()).first).toString() != expected) {
      throw invalidUpdate;
    }
  }

  @override
  Future<File> download(Release release, void Function(double) progress) async {
    final folder = await Directory.systemTemp.createTemp('clirelay-update-');
    final file = File(p.join(folder.path, release.name));
    try {
      var url = release.url;
      for (int i = 0; i < 5; i++) {
        final res = await _client.getUri<ResponseBody>(
          url,
          options: Options(
            responseType: ResponseType.stream,
            validateStatus: (status) =>
                status != null && status >= 200 && status < 400,
          ),
        );
        final body = res.data!.stream;
        if (res.statusCode != 200) {
          await body.listen(null).cancel();
          url = secureUri(
            url.resolve(res.headers.value('location')!).toString(),
          );
          continue;
        }
        final total =
            int.tryParse(res.headers.value('content-length') ?? '') ?? 0;
        var size = 0;
        await body
            .map<List<int>>((chunk) {
              size += chunk.length;
              if (size > 512 * 1024 * 1024) {
                throw invalidUpdate;
              }
              if (total > 0) {
                progress((size / total).clamp(0, 1));
              }
              return chunk;
            })
            .pipe(file.openWrite());
        await verify(file, release.digest);
        return file;
      }
      throw invalidUpdate;
    } catch (_) {
      await folder.delete(recursive: true);
      rethrow;
    }
  }

  @override
  Future<void> install(Release release, File file) async {
    await verify(file, release.digest);
    if (Platform.isWindows) {
      await Process.start(file.path, [], mode: ProcessStartMode.detached);
    } else if ((await Process.run('xdg-open', [file.path])).exitCode != 0) {
      throw invalidUpdate;
    }
  }
}
