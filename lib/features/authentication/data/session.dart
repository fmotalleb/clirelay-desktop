import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/relay.dart';
import '../../../core/errors/failure.dart';
part 'session.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Session {
  const Session(
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.refreshExpiresAt,
    this.user,
  );
  final String accessToken, refreshToken;
  final DateTime expiresAt, refreshExpiresAt;
  final Json user;
  factory Session.fromJson(Json data) {
    if (data['must_change_password'] == true ||
        object(data['user'])['must_change_password'] == true) {
      throw const Failure(Problem.password);
    }
    try {
      final s = _$SessionFromJson(data);
      token(s.accessToken);
      token(s.refreshToken);
      identifier(s.user['id']);
      identifier(s.user['username']);
      return s;
    } catch (_) {
      throw const Failure(Problem.response);
    }
  }
  Json toJson() =>
      _$SessionToJson(this)
        ..['user'] = {'id': user['id'], 'username': user['username']};
}
