import 'dart:convert';
import 'dart:io';

import 'package:clirelay_companion/core/errors/failure.dart';
import 'package:clirelay_companion/core/network/relay.dart';
import 'package:clirelay_companion/core/storage/vault.dart';
import 'package:clirelay_companion/features/authentication/data/portal.dart';
import 'package:clirelay_companion/features/authentication/presentation/auth_bloc.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:clirelay_companion/features/authentication/domain/auth.dart';

class MemoryVault implements Vault {
  String? value;
  @override
  Future<String?> read(String key) async => value;
  @override
  Future<void> save(String key, String? value) async {
    this.value = value;
  }
}

class MockAuth extends Mock implements Auth {}

void main() {
  test('deployment prefix and port survive normalization', () {
    expect(
      normalize('https://host:8443/sub/manage/apikey-lookup/'),
      'https://host:8443/sub',
    );
    expect(normalize('http://localhost:8317/manage'), 'http://localhost:8317');
    for (final bad in [
      'https://x@y',
      'https://user:pass@host',
      'https://x?',
      'https://x#',
      'file:///x',
      'host',
      'https://bad host',
    ]) {
      expect(() => normalize(bad), throwsA(isA<Failure>()));
    }
  });
  blocTest<AuthBloc, AuthState>(
    'restores and logs out',
    build: () {
      final auth = MockAuth();
      when(() => auth.failures).thenAnswer((_) => const Stream.empty());
      when(auth.restore).thenAnswer(
        (_) async =>
            (id: '1', username: 'a', base: 'https://host', persistent: true),
      );
      when(auth.logout).thenAnswer((_) async {});
      return AuthBloc(auth);
    },
    act: (bloc) => bloc
      ..add(const Restore())
      ..add(const Logout()),
    expect: () => [
      AuthPhase.restoring,
      AuthPhase.authenticated,
      AuthPhase.restoring,
      AuthPhase.unauthenticated,
    ].map((p) => isA<AuthState>().having((s) => s.phase, 'phase', p)),
  );
  for (final early in [true, false]) {
    test(
      'single flight, replay and secure restart (near expiry $early)',
      () async {
        final now = DateTime.utc(2026);
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final base = 'http://127.0.0.1:${server.port}';
        final vault = MemoryVault();
        final portal = Portal(vault, Clock.fixed(now));
        int rotations = 0, rejections = 0;
        server.listen((request) async {
          final path = request.uri.path;
          final auth = request.headers.value('authorization');
          final response = request.response;
          await request.drain<void>();
          if (path.endsWith('login') || path.endsWith('refresh')) {
            if (path.endsWith('refresh')) {
              rotations++;
              await Future<void>.delayed(const Duration(milliseconds: 30));
            }
            response.write(
              jsonEncode({
                'user': {'id': '1', 'username': 'alice'},
                'access_token': 'access$rotations',
                'refresh_token': 'rotation$rotations',
                'expires_at': now
                    .add(Duration(seconds: early && rotations == 0 ? 25 : 3600))
                    .toIso8601String(),
                'refresh_expires_at': '2027-01-01T00:00:00Z',
              }),
            );
          } else if (path == '/v1/models') {
            expect(auth, 'Bearer private');
            response.write('{"data":[]}');
          } else if (auth == 'Bearer access0') {
            rejections++;
            response.statusCode = 401;
          } else {
            expect(auth, 'Bearer access1');
            response.write('{"user":{"id":"1"}}');
          }
          await response.close();
        });
        await portal.login(base, 'alice', 'never-store', true);
        await Future.wait([portal.me(), portal.me(), portal.me()]);
        expect(rotations, 1);
        expect(rejections, early ? 0 : greaterThan(0));
        expect(vault.value, isNot(contains('never-store')));
        expect(vault.value, contains('rotation1'));
        final restarted = Portal(vault, Clock.fixed(now));
        expect((await restarted.restore())!.username, 'alice');
        await restarted.me();
        await restarted.models('private');
        await restarted.logout();
        await portal.logout();
        expect(vault.value, isNull);
      },
    );
  }
}
