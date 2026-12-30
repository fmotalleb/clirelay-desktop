// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_bloc.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Preferences _$PreferencesFromJson(Map<String, dynamic> json) => _Preferences(
  monitor: json['monitor'] as bool? ?? true,
  minutes: (json['minutes'] as num?)?.toInt() ?? 5,
  threshold: (json['threshold'] as num?)?.toInt() ?? 15,
  notify: json['notify'] as bool? ?? true,
  muted:
      (json['muted'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AlertEnumMap, e))
          .toList() ??
      const [],
  tray: json['tray'] as bool? ?? true,
  startup: json['startup'] as bool? ?? false,
  minimized: json['minimized'] as bool? ?? false,
  theme: json['theme'] as String? ?? 'system',
  autoUpdates: json['autoUpdates'] as bool? ?? true,
  prerelease: json['prerelease'] as bool? ?? false,
  source:
      json['source'] as String? ??
      'https://api.github.com/repos/fmotalleb/clirelay-desktop/releases',
);

Map<String, dynamic> _$PreferencesToJson(_Preferences instance) =>
    <String, dynamic>{
      'monitor': instance.monitor,
      'minutes': instance.minutes,
      'threshold': instance.threshold,
      'notify': instance.notify,
      'muted': instance.muted.map((e) => _$AlertEnumMap[e]!).toList(),
      'tray': instance.tray,
      'startup': instance.startup,
      'minimized': instance.minimized,
      'theme': instance.theme,
      'autoUpdates': instance.autoUpdates,
      'prerelease': instance.prerelease,
      'source': instance.source,
    };

const _$AlertEnumMap = {
  Alert.low: 'low',
  Alert.empty: 'empty',
  Alert.key: 'key',
  Alert.session: 'session',
  Alert.update: 'update',
};
