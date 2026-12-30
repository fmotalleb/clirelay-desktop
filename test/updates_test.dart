import 'dart:ffi';
import 'dart:io';

import 'package:clirelay_companion/features/updates/data/releases.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'tag releases keep MSI, EXE and Debian installations on their own format',
    () {
      const names = [
        'clirelay-companion-windows-amd64.msi',
        'clirelay-companion-windows-amd64.exe',
        'clirelay-companion-linux-amd64.deb',
      ];
      final feed = [
        {
          'tag_name': 'v1.2.3',
          'assets': [
            for (final name in names)
              {
                'name': name,
                'digest': 'sha256:${'a' * 64}',
                'browser_download_url': 'https://example.org/$name',
              },
          ],
        },
      ];
      final formats = [
        artifactName(Abi.windowsX64, msi: true),
        artifactName(Abi.windowsX64),
        artifactName(Abi.linuxX64),
      ];
      for (final (index, format) in formats.indexed) {
        final release = newest(feed, '1.2.2', false, format)!;
        expect(release.name, names[index]);
        expect(release.url.pathSegments.last, names[index]);
      }
    },
  );

  test('release channel respects semantic version ordering and platform', () {
    final feed = [
      for (final tag in ['v1.9.0', 'v1.11.0-beta.1', 'v1.10.0'])
        {
          'tag_name': tag,
          'assets': [
            {
              'name': 'test.deb',
              'digest': 'sha256:${'a' * 64}',
              'browser_download_url': 'https://test.org/release',
            },
          ],
        },
    ];
    feed.insert(0, {'tag_name': 'v1.5.0', 'assets': []});
    feed.add({'tag_name': 'v3.0.0', 'draft': true});
    expect(newest(feed, '1.10.0', false, 'test.deb'), isNull);
    expect(
      newest(feed, '1.8.0', false, 'test.deb')?.version.toString(),
      '1.10.0',
    );
    expect(
      newest(feed, '1.8.0', true, 'test.deb')?.version.toString(),
      '1.11.0-beta.1',
    );
    expect(
      () => newest(feed, '1.8.0', true, 'other.exe'),
      throwsA(invalidUpdate),
    );
    expect(() => secureUri('http://example.org'), throwsA(invalidUpdate));
  });
  test('reject damaged artifact before installation', () async {
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    final file = await File('${directory.path}/sample').writeAsString('abc');
    final service = Distribution('1.0.0');
    await service.verify(
      file,
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    await expectLater(service.verify(file, '0' * 64), throwsA(invalidUpdate));
  });
}
