import 'dart:io';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clirelay_companion/core/errors/failure.dart';
import 'package:clirelay_companion/core/network/relay.dart';
import 'package:clirelay_companion/core/storage/database.dart';
import 'package:clirelay_companion/features/authentication/data/portal.dart';
import 'package:clirelay_companion/features/quota/data/repository.dart';
import 'package:drift/native.dart';

import 'auth_test.dart' show MemoryVault;

void main() {
  test(
    'quota poll, isolated secrets, restart, rate limiting and recovery',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final base = 'http://127.0.0.1:${server.port}/sub';
      final directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/test.sqlite');
      final vault = MemoryVault(), portal = Portal(vault, clock);
      var status = 200, rotations = 0;
      final routes = <String>[];
      server.listen((req) async {
        final res = req.response;
        final path = req.uri.pathSegments.last;
        routes.add(path);
        final body = await utf8.decoder.bind(req).join();
        if (path == 'login' || path == 'refresh') {
          if (path == 'refresh') {
            rotations++;
          }
          res.write(
            jsonEncode({
              'access_token': 'access',
              'refresh_token': 'rotate',
              'expires_at': clock
                  .now()
                  .add(const Duration(hours: 1))
                  .toUtc()
                  .toIso8601String(),
              'refresh_expires_at': '2100-01-01T00:00:00Z',
              'user': {'username': 'test', 'id': 'a'},
            }),
          );
        } else {
          expect(req.headers.value('authorization'), 'Bearer access');
          if (path == 'summary') {
            expect(req.method, 'POST');
            expect(jsonDecode(body), {});
            if (status == 503) {
              await (await res.detachSocket(writeHeaders: false)).close();
              return;
            }
            res.statusCode = status;
            if (status == 429) {
              res.headers.set('retry-after', '180');
            }
            res.write(
              '{"found":true,"quota-scopes":[{"scope":"account","quota-limits":{"tokens":{"5h":100000}},"quota-usage":{"total":{"tokens":{"5h":61000}}}}]}',
            );
          } else if (path == 'api-keys') {
            res.write('{"items":[{"id":"x/y"}]}');
          } else if (path == 'me') {
            res.write('{"user":{"id":"a"}}');
          } else if (path == 'secret') {
            expect(
              req.uri.pathSegments[req.uri.pathSegments.length - 2],
              'x/y',
            );
            res.write('{"id":"x/y","key":"sensitive"}');
          }
        }
        await res.close();
      });
      final account = await portal.login(base, 'test', 'password', true);
      var db = Database(NativeDatabase(file));
      final repo = LiveQuotas(portal, db, account, clock);
      final snapshot = await repo.fetch();
      expect(snapshot.primary!.percent, '39%');
      expect(routes, isNot(contains('secret')));
      expect(await portal.secret('x/y'), 'sensitive');
      await db.close();
      final persisted = latin1.decode(await file.readAsBytes());
      for (final secret in ['password', 'sensitive', 'access', 'rotate']) {
        expect(persisted, isNot(contains(secret)));
      }
      db = Database(NativeDatabase(file));
      final after = LiveQuotas(portal, db, account, clock);
      expect(await after.cached(), snapshot);
      status = 429;
      await expectLater(
        after.fetch(),
        throwsA(
          isA<Failure>().having(
            (e) => e.retryAfter,
            'retry',
            const Duration(minutes: 3),
          ),
        ),
      );
      status = 503;
      await expectLater(after.fetch(), throwsA(isA<Failure>()));
      status = 200;
      expect((await after.fetch()).primary!.percent, '39%');
      status = 401;
      final failure = portal.failures.first;
      await expectLater(portal.summary(), throwsA(isA<Failure>()));
      expect((await failure).signedOut, isTrue);
      expect(rotations, 1);
      await portal.logout();
      await db.close();
    },
  );
  test('refuse redirect and discard response details', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = Relay(clock);
    addTearDown(() => server.close(force: true));
    addTearDown(client.close);
    var hits = 0;
    server.listen((request) async {
      hits++;
      request.response.statusCode = 302;
      request.response.headers.set('Location', '/elsewhere');
      request.response.write('sensitive');
      await request.response.close();
    });
    await expectLater(
      client.request('http://127.0.0.1:${server.port}/', bearer: 'private'),
      throwsA(
        isA<Failure>().having(
          (e) => e.toString(),
          'redacted',
          isNot(contains('sensitive')),
        ),
      ),
    );
    expect(hits, 1);
  });
}
