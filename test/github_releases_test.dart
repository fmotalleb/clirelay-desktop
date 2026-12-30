import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clirelay_companion/features/settings/presentation/settings_bloc.dart';
import 'package:clirelay_companion/features/updates/data/releases.dart';

class GithubFixture implements HttpClientAdapter {
  final requests = <Uri>[];
  final bytes = utf8.encode('test installer');
  String redirect = 'https://release-assets.githubusercontent.com/example';
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    expect(options.headers.containsKey('Authorization'), isFalse);
    expect(options.followRedirects, isFalse);
    requests.add(options.uri);
    if (options.uri.host == 'api.github.com') {
      final release = {
        'tag_name': 'v1.2.0',
        'draft': false,
        'prerelease': false,
        'body': 'Test notes',
        'assets': [
          {
            'name': artifactName(Abi.current()),
            'digest': 'sha256:${sha256.convert(bytes)}',
            'browser_download_url': 'https://github.com/example/download',
          },
        ],
      };
      return ResponseBody.fromString(
        jsonEncode(options.uri.path.endsWith('/latest') ? release : [release]),
        200,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    if (options.uri.host == 'github.com') {
      return ResponseBody.fromString(
        '',
        302,
        headers: {
          'location': [redirect],
        },
      );
    }
    return ResponseBody.fromBytes(
      bytes,
      200,
      headers: {
        'content-length': ['${bytes.length}'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final source = const Preferences().source;
  test('GitHub release check is metadata only, download follows HTTPS and verifies bytes', () async {
    final fixture = GithubFixture();
    final service = Distribution('1.1.0', transport: fixture);
    final release = (await service.check(source, false))!;
    expect(fixture.requests, [Uri.parse(source)]);
    expect(release.version.toString(), '1.2.0');
    final progress = <double>[];
    final file = await service.download(release, progress.add);
    addTearDown(() => file.parent.delete(recursive: true));
    expect(await file.readAsBytes(), fixture.bytes);
    expect(progress.last, 1);
    expect(fixture.requests.last, Uri.parse(fixture.redirect));
  });
  test('GitHub latest object supported and HTTP downgrade blocked', () async {
    final fixture = GithubFixture()..redirect = 'http://example.org/unsafe';
    final service = Distribution('1.1.0', transport: fixture);
    final release = (await service.check('$source/latest', false))!;
    await expectLater(
      service.download(release, (_) {}),
      throwsA(invalidUpdate),
    );
    expect(fixture.requests, hasLength(2));
  });
}
