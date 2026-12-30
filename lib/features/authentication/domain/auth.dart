import '../../../core/errors/failure.dart';

typedef Account = ({String base, String id, String username, bool persistent});

abstract interface class Auth {
  Future<Account?> restore();
  Future<Account> login(
    String base,
    String user,
    String password,
    bool remember,
  );
  Future<void> logout();
  Stream<Failure> get failures;
}
