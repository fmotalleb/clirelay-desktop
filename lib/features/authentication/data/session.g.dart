// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Session _$SessionFromJson(Map<String, dynamic> json) => Session(
  json['access_token'] as String,
  json['refresh_token'] as String,
  DateTime.parse(json['expires_at'] as String),
  DateTime.parse(json['refresh_expires_at'] as String),
  json['user'] as Map<String, dynamic>,
);

Map<String, dynamic> _$SessionToJson(Session instance) => <String, dynamic>{
  'access_token': instance.accessToken,
  'refresh_token': instance.refreshToken,
  'expires_at': instance.expiresAt.toIso8601String(),
  'refresh_expires_at': instance.refreshExpiresAt.toIso8601String(),
  'user': instance.user,
};
