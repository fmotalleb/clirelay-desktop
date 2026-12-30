import 'dart:convert';

import '../../../core/network/relay.dart';
import '../../../core/errors/failure.dart';
import '../domain/quota.dart';

List<Json> _list(Object? data) => records(data ?? []);
Json _map(Object? data) => object(data ?? <String, dynamic>{});
DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

ApiKey parseKey(Json data) => ApiKey(
  id: identifier(data['id']),
  disabled: (data['disabled'] ?? false) as bool,
  isDefault: data['is_default'] == true,
  expiresAt: data['expires_at'] == null
      ? null
      : _date(data['expires_at']) ?? (throw const Failure(Problem.response)),
  rules: _list(data['model-rules']).map((r) => identifier(r['id'])).toList(),
);

Snapshot normalizeQuota(Json summary, Json me, List<Json> keys, DateTime now) {
  if (summary['found'] == false) {
    throw const Failure(Problem.unavailable);
  }
  if (summary['found'] != true) {
    throw const Failure(Problem.response);
  }
  final buckets = <String, QuotaBucket>{};
  void add(
    String? key,
    String? rule,
    String metric,
    String window,
    Object? limit,
    Object? used,
    DateTime? reset,
  ) {
    if (window.isEmpty) {
      return;
    }
    final identity = jsonEncode([
      key == null ? 'account' : 'key',
      key,
      rule,
      metric,
      window,
    ]);
    final existing = buckets[identity];
    if (existing != null) {
      if (reset != null) {
        buckets[identity] = existing.copyWith(resetsAt: reset);
      }
      return;
    }
    if (limit is! num ||
        !limit.isFinite ||
        limit <= 0 ||
        used is! num ||
        !used.isFinite ||
        used < 0) {
      return;
    }
    buckets[identity] = QuotaBucket(
      keyId: key,
      ruleId: rule,
      metric: metric,
      window: window,
      limit: limit.toDouble(),
      used: used.toDouble(),
      resetsAt: reset,
    );
  }

  void scope(Json data, [String? key]) {
    final usage = _map(data['quota-usage']);
    void matrix(Json limits, Json used, [String? rule]) {
      for (final metric in ['requests', 'tokens', 'cost']) {
        for (final cell in _map(limits[metric]).entries) {
          final window = cell.key;
          add(
            key,
            rule,
            metric,
            window,
            cell.value,
            _map(used[metric])[window] ?? 0,
            _date(
              usage[window == '5h'
                  ? 'five-hour-resets-at'
                  : '$window-resets-at'],
            ),
          );
        }
      }
    }

    if (usage['total'] != null) {
      matrix(_map(data['quota-limits']), object(usage['total']));
    }
    for (final p in _list(data['period-spending'])) {
      add(
        key,
        null,
        'cost',
        identifier(p['period']),
        p['limit'],
        p['used'],
        _date(p['resets_at']),
      );
    }
    final byId = {for (final r in _list(usage['rules'])) r['id']: r['used']};
    for (final rule in _list(data['model-rules'])) {
      final id = rule['id'];
      if (id is String && id.isNotEmpty && byId[id] != null) {
        matrix(_map(rule['limits']), object(byId[id]), id);
      }
    }
  }

  for (final data in _list(
    summary['quota-scopes'],
  ).where((s) => s['scope'] == 'account')) {
    scope(data);
  }
  scope(me);
  final legacy = _map(summary['limits'] ?? summary);
  for (final (metric, window, limit, used) in [
    ('requests', 'day', 'daily-limit', 'daily-used'),
    ('requests', 'lifetime', 'total-quota', 'total-used'),
    ('cost', 'day', 'daily-spending-limit', 'daily-spending-used'),
    ('cost', 'lifetime', 'spending-limit', 'spending-used'),
  ]) {
    add(null, null, metric, window, legacy[limit], legacy[used], null);
  }
  final parsed = keys.map(parseKey).toList();
  if (parsed.map((k) => k.id).toSet().length != keys.length) {
    throw const Failure(Problem.response);
  }
  for (final key in keys) {
    scope(key, identifier(key['id']));
  }
  return Snapshot(
    at: now,
    keys: parsed,
    buckets: buckets.values.toList()
      ..sort((a, b) => a.remainingPercent.compareTo(b.remainingPercent)),
  );
}
