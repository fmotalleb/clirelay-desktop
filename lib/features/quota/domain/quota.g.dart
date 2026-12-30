// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quota.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_QuotaBucket _$QuotaBucketFromJson(Map<String, dynamic> json) => _QuotaBucket(
  keyId: json['keyId'] as String?,
  ruleId: json['ruleId'] as String?,
  metric: json['metric'] as String,
  window: json['window'] as String,
  limit: (json['limit'] as num).toDouble(),
  used: (json['used'] as num).toDouble(),
  resetsAt: json['resetsAt'] == null
      ? null
      : DateTime.parse(json['resetsAt'] as String),
);

Map<String, dynamic> _$QuotaBucketToJson(_QuotaBucket instance) =>
    <String, dynamic>{
      'keyId': instance.keyId,
      'ruleId': instance.ruleId,
      'metric': instance.metric,
      'window': instance.window,
      'limit': instance.limit,
      'used': instance.used,
      'resetsAt': instance.resetsAt?.toIso8601String(),
    };

_ApiKey _$ApiKeyFromJson(Map<String, dynamic> json) => _ApiKey(
  id: json['id'] as String,
  disabled: json['disabled'] as bool? ?? false,
  isDefault: json['isDefault'] as bool? ?? false,
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
  rules:
      (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$ApiKeyToJson(_ApiKey instance) => <String, dynamic>{
  'id': instance.id,
  'disabled': instance.disabled,
  'isDefault': instance.isDefault,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'rules': instance.rules,
};

_Snapshot _$SnapshotFromJson(Map<String, dynamic> json) => _Snapshot(
  at: DateTime.parse(json['at'] as String),
  buckets: (json['buckets'] as List<dynamic>)
      .map((e) => QuotaBucket.fromJson(e as Map<String, dynamic>))
      .toList(),
  keys: (json['keys'] as List<dynamic>)
      .map((e) => ApiKey.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SnapshotToJson(_Snapshot instance) => <String, dynamic>{
  'at': instance.at.toIso8601String(),
  'buckets': instance.buckets,
  'keys': instance.keys,
};
