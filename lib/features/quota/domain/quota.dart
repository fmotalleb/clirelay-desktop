import 'dart:convert';
import 'dart:math';

import 'package:freezed_annotation/freezed_annotation.dart';
part 'quota.freezed.dart';
part 'quota.g.dart';

@freezed
abstract class QuotaBucket with _$QuotaBucket {
  const QuotaBucket._();
  const factory QuotaBucket({
    String? keyId,
    String? ruleId,
    required String metric,
    required String window,
    required double limit,
    required double used,
    DateTime? resetsAt,
  }) = _QuotaBucket;
  factory QuotaBucket.fromJson(Map<String, dynamic> json) =>
      _$QuotaBucketFromJson(json);
  String get scope => keyId == null ? 'account' : 'key';
  String get identity => jsonEncode([scope, keyId, ruleId, metric, window]);
  double get remaining => max(0, limit - used);
  double get remainingPercent => (remaining / limit * 100).clamp(0, 100);
  double get usedPercent => 100 - remainingPercent;
  String get percent => remainingPercent > 0 && remainingPercent < 1
      ? '<1%'
      : '${remainingPercent.floor()}%';
  String get label =>
      '${metric[0].toUpperCase()}${metric.substring(1)} · ${const {'5h': '5 hours', 'day': 'Daily', 'week': 'Weekly', 'month': 'Monthly', 'lifetime': 'Lifetime'}[window] ?? window}';
}

@freezed
abstract class ApiKey with _$ApiKey {
  const ApiKey._();
  const factory ApiKey({
    required String id,
    @Default(false) bool disabled,
    @Default(false) bool isDefault,
    DateTime? expiresAt,
    @Default([]) List<String> rules,
  }) = _ApiKey;
  factory ApiKey.fromJson(Map<String, dynamic> json) => _$ApiKeyFromJson(json);
  String status(DateTime now) => disabled
      ? 'Disabled'
      : expiresAt?.isAfter(now) == false
      ? 'Expired'
      : 'Active';
  bool active(DateTime now) => id.trim().isNotEmpty && status(now) == 'Active';
}

@freezed
abstract class Snapshot with _$Snapshot {
  const Snapshot._();
  const factory Snapshot({
    required DateTime at,
    required List<QuotaBucket> buckets,
    required List<ApiKey> keys,
  }) = _Snapshot;
  factory Snapshot.fromJson(Map<String, dynamic> json) =>
      _$SnapshotFromJson(json);
  Iterable<QuotaBucket> limits([String? key]) =>
      buckets.where((b) => b.keyId == key);
  QuotaBucket? get primary => limits().firstOrNull;
  ApiKey? active(String? id, DateTime now) =>
      keys.where((k) => k.id == id && k.active(now)).firstOrNull;
  String? suggest(DateTime now) {
    final available = keys.where((k) => k.active(now));
    return available.where((k) => k.isDefault).firstOrNull?.id ??
        available.singleOrNull?.id;
  }
}
