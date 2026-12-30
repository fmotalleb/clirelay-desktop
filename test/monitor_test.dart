import 'package:clirelay_companion/features/notifications/domain/alerts.dart';
import 'package:clirelay_companion/features/monitoring/domain/retry.dart';
import 'package:clirelay_companion/features/quota/domain/quota.dart';
import 'package:clirelay_companion/features/quota/domain/quotas.dart';
import 'package:clirelay_companion/features/quota/presentation/quota_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Source extends Mock implements Quotas {}

void main() {
  Snapshot snap(double used) => Snapshot(
    at: DateTime.utc(2026),
    buckets: [
      QuotaBucket(metric: 'tokens', window: 'day', limit: 100, used: used),
    ],
    keys: [],
  );
  test('strict threshold, suppression across observations and rearm', () {
    final memory = <String, dynamic>{};
    for (final (value, count) in [
      (85, 0),
      (86, 1),
      (90, 0),
      (100, 1),
      (100, 0),
      (85, 0),
      (89, 1),
    ]) {
      expect(
        observe(memory, snap(value.toDouble()), null, 15),
        hasLength(count),
      );
    }
  });
  test('jitter, cap and server retry minimum', () {
    expect(retryDelay(0, 0).inSeconds, 27);
    expect(retryDelay(25, 1).inMinutes, 30);
    expect(retryDelay(1, 1, const Duration(hours: 1)).inMinutes, 60);
  });
  test('disable stops scheduling, resume polls immediately', () async {
    final source = Source();
    when(source.fetch).thenAnswer((_) async => snap(50));
    final bloc = QuotaBloc(source)..add(Poll.refresh);
    await bloc.stream.firstWhere((s) => s.next != null);
    bloc.add((enabled: false, minutes: 1));
    await bloc.stream.firstWhere((s) => s.next == null);
    bloc.add((enabled: true, minutes: 1));
    await bloc.stream.firstWhere((s) => s.busy);
    await bloc.stream.firstWhere((s) => !s.busy);
    verify(source.fetch).called(2);
    await bloc.close();
  });
}
