import 'package:clirelay_companion/features/quota/data/normalize.dart';
import 'package:clirelay_companion/features/quota/domain/quota.dart';
import 'package:clirelay_companion/features/quota/domain/quotas.dart';
import 'package:clirelay_companion/features/quota/presentation/quota_bloc.dart';
import 'package:clirelay_companion/core/errors/failure.dart';
import 'package:clirelay_companion/core/storage/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockQuotas extends Mock implements Quotas {}

void main() {
  final now = DateTime.utc(2026);
  final snap = normalizeQuota(
    {
      'found': true,
      'quota-scopes': [
        {
          'scope': 'account',
          'quota-limits': {
            'requests': {'day': 100, 'week': -4},
            'cost': {'month': 50},
            'tokens': {'day': double.nan, 'week': 4, '5h': 100000},
          },
          'quota-usage': {
            'total': {
              'requests': {'day': 25},
              'cost': {'month': 5},
              'tokens': {'5h': 61000, 'week': -1},
            },
          },
          'period-spending': [
            {
              'period': 'month',
              'limit': 50,
              'used': 5,
              'resets_at': '2030-01-02T00:00:00Z',
            },
            {'period': 'hour', 'limit': 5, 'used': 1},
          ],
        },
      ],
      'limits': {
        'daily-limit': 50,
        'daily-used': 45,
        'total-quota': 300,
        'total-used': 1,
      },
    },
    {
      'model-rules': [
        {
          'id': 'g',
          'limits': {
            'tokens': {'day': 1000},
          },
        },
      ],
      'quota-usage': {
        'rules': [
          {'id': 'x', 'used': {}},
          {
            'id': 'g',
            'used': {
              'tokens': {'day': 995},
            },
          },
        ],
      },
    },
    [
      {
        'id': 'k',
        'quota-limits': {
          'tokens': {'month': 200},
        },
        'quota-usage': {
          'total': {
            'tokens': {'month': 400},
          },
        },
      },
      {'id': 'old', 'expires_at': now.toIso8601String()},
    ],
    now,
  );
  test('sort, clamp, merge periods, match rules, exclude keys and prefer modern limits', () {
    expect(snap.buckets, hasLength(7));
    expect(snap.primary!.percent, '<1%');
    expect(snap.primary!.ruleId, 'g');
    expect(snap.limits().elementAt(1).percent, '39%');
    expect(
      snap
          .limits()
          .singleWhere((b) => b.metric == 'requests' && b.window == 'day')
          .limit,
      100,
    );
    expect(
      snap.limits().singleWhere((b) => b.window == 'month').resetsAt?.year,
      2030,
    );
    expect(snap.limits('k').single.remaining, 0);
    expect(snap.limits('k').single.used, 400);
    expect(snap.active('old', now), isNull);
    expect(snap.suggest(now), 'k');
    expect(
      () => normalizeQuota({'found': false}, {}, [], now),
      throwsA(isA<Failure>()),
    );
  });
  test('Drift round trip and scoped deletion', () async {
    final db = Database(NativeDatabase.memory());
    await db.put('user', 'quota', snap.toJson());
    expect(Snapshot.fromJson((await db.read('user', 'quota'))!), snap);
    await db.clear('user');
    expect(await db.read('user', 'quota'), isNull);
    await db.close();
  });
  test('restore cached, preserve stale on error, recover', () async {
    final repo = MockQuotas();
    when(repo.cached).thenAnswer((_) async => snap);
    when(repo.fetch).thenThrow(const Failure(Problem.timeout));
    final bloc = QuotaBloc(repo)..add(Poll.start);
    final failed = await bloc.stream.firstWhere((s) => s.error != null);
    expect(failed.snapshot, snap);
    expect(failed.stale, isTrue);
    when(repo.fetch).thenAnswer((_) async => snap);
    bloc.add(Poll.refresh);
    expect((await bloc.stream.firstWhere((s) => !s.busy)).stale, isFalse);
    await bloc.close();
  });
}
