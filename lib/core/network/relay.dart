import 'dart:io';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:clock/clock.dart';

import '../errors/failure.dart';

typedef Json = Map<String, dynamic>;
Json object(Object? value) =>
    value is Json ? value : throw const Failure(Problem.response);
List<Json> records(Object? value) => value is List
    ? value.map(object).toList()
    : throw const Failure(Problem.response);
String identifier(Object? value) {
  if (value is! String ||
      value.trim().isEmpty ||
      value == '.' ||
      value == '..' ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) {
    throw const Failure(Problem.response);
  }
  return value;
}

String token(Object? value) {
  if (value is! String || !RegExp(r'^[!-~]+$').hasMatch(value)) {
    throw const Failure(Problem.response);
  }
  return value;
}

String normalize(String input) {
  final raw = input.trim();
  final uri = Uri.tryParse(raw);
  if (uri == null ||
      !{'http', 'https'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.authority.contains('@') ||
      RegExp(r'^[^:]+://[^/]*@').hasMatch(raw) ||
      uri.hasQuery ||
      uri.hasFragment ||
      RegExp(r'[\s\\]').hasMatch(raw) ||
      uri.port < 1 ||
      uri.port > 65535) {
    throw const Failure(Problem.url);
  }
  final path = uri.path
      .replaceFirst(RegExp(r'/+$'), '')
      .replaceFirst(RegExp(r'/manage(?:/apikey-lookup)?$'), '')
      .replaceFirst(RegExp(r'/+$'), '');
  return '${uri.origin}$path';
}

class Relay {
  Relay(
    this.clock, {
    Duration connect = const Duration(seconds: 10),
    Duration receive = const Duration(seconds: 25),
  }) : _dio = Dio(
         BaseOptions(
           connectTimeout: connect,
           receiveTimeout: receive,
           sendTimeout: receive,
           followRedirects: false,
           validateStatus: (_) => true,
           responseType: ResponseType.plain,
         ),
       );
  final Clock clock;
  final Dio _dio;
  final cancel = CancelToken();
  void close() {
    cancel.cancel();
    _dio.close(force: true);
  }

  Future<Json> request(
    String url, {
    String? bearer,
    Json? body,
    bool gateway = false,
  }) async {
    try {
      final response = await _dio.request<String>(
        url,
        data: body,
        cancelToken: cancel,
        options: Options(
          method: body == null ? 'GET' : 'POST',
          headers: {
            if (bearer != null) 'Authorization': 'Bearer $bearer',
            'Accept': 'application/json',
          },
        ),
      );
      final status = response.statusCode!;
      Object? value;
      try {
        value = jsonDecode(response.data ?? '');
      } on FormatException {
        value = null;
      }
      if (status >= 200 && status < 300) {
        return object(value);
      }
      final error = value is Json ? value['error'] : null;
      final code = error is Json
          ? error['code']
          : error ?? (value is Json ? value['code'] : null);
      final retry = response.headers.value('retry-after');
      Duration? after;
      if (retry != null) {
        try {
          after = int.tryParse(retry) != null
              ? Duration(seconds: int.parse(retry))
              : HttpDate.parse(retry).difference(clock.now());
        } on Exception {
          after = null;
        }
      }
      throw Failure(switch (code) {
        'rate_limited' || 'login_cooldown' => Problem.rate,
        _ when status == 429 => Problem.rate,
        _ when gateway && (status == 401 || status == 403) => Problem.key,
        'invalid_credentials' => Problem.credentials,
        'session_revoked' => Problem.revoked,
        'account_disabled' || 'account_locked' => Problem.disabled,
        'must_change_password' => Problem.password,
        'session_expired' => Problem.expired,
        _ when status == 401 =>
          url.endsWith('/auth/login') ? Problem.credentials : Problem.expired,
        _ when status >= 500 => Problem.network,
        _ => Problem.response,
      }, after);
    } on DioException catch (e) {
      throw Failure(switch (e.type) {
        DioExceptionType.cancel => Problem.cancelled,
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout => Problem.timeout,
        DioExceptionType.badCertificate => Problem.tls,
        _ => e.error is HandshakeException ? Problem.tls : Problem.network,
      });
    }
  }
}
