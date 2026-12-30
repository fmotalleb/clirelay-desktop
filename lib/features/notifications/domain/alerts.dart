import '../../settings/presentation/settings_bloc.dart';
import '../../quota/domain/quota.dart';

typedef Crossing = ({Alert type, QuotaBucket? bucket});
List<Crossing> observe(
  Map<String, dynamic> memory,
  Snapshot snapshot,
  String? selected,
  int threshold,
) {
  final alerts = <Crossing>[];
  for (final b in snapshot.buckets.where(
    (b) => b.keyId == null || b.keyId == selected,
  )) {
    final low = b.remainingPercent < threshold;
    final previous = memory[b.identity];
    if (low && previous == null) {
      alerts.add((type: Alert.low, bucket: b));
    }
    if (b.remaining == 0 && previous != 'empty') {
      alerts.add((type: Alert.empty, bucket: b));
    }
    if (low) {
      memory[b.identity] = b.remaining == 0 ? 'empty' : 'low';
    } else {
      memory.remove(b.identity);
    }
  }
  if (selected != null && snapshot.active(selected, snapshot.at) == null) {
    if (memory['missing'] != selected) {
      alerts.add((type: Alert.key, bucket: null));
    }
    memory['missing'] = selected;
  } else {
    memory.remove('missing');
  }
  return alerts;
}
