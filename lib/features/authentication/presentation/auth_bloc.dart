import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth.dart';
part 'auth_bloc.freezed.dart';

enum AuthPhase {
  initial,
  restoring,
  unauthenticated,
  authenticating,
  authenticated,
  reauthenticate,
  failed,
}

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthPhase.initial) AuthPhase phase,
    Account? account,
    Failure? error,
  }) = _AuthState;
}

@Freezed(toStringOverride: false)
sealed class AuthEvent with _$AuthEvent {
  const factory AuthEvent.restore() = Restore;
  const factory AuthEvent.login(
    String base,
    String username,
    String password,
    bool remember,
  ) = Login;
  const factory AuthEvent.logout([Failure? reason]) = Logout;
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.auth) : super(const AuthState()) {
    _sub = auth.failures.listen((failure) => add(Logout(failure)));
    on<AuthEvent>(_handle, transformer: sequential());
  }
  final Auth auth;
  late final StreamSubscription<Failure> _sub;
  Future<void> _handle(AuthEvent e, Emitter<AuthState> emit) async {
    try {
      if (e is Logout) {
        if (e.reason != null && state.account == null) {
          return;
        }
        emit(const AuthState(phase: AuthPhase.restoring));
        await auth.logout();
        emit(
          AuthState(
            phase: e.reason == null
                ? AuthPhase.unauthenticated
                : AuthPhase.reauthenticate,
            error: e.reason,
          ),
        );
        return;
      }
      if (state.account != null) {
        return;
      }
      emit(
        AuthState(
          phase: e is Login ? AuthPhase.authenticating : AuthPhase.restoring,
        ),
      );
      final account = e is Login
          ? await auth.login(e.base, e.username, e.password, e.remember)
          : await auth.restore();
      emit(
        AuthState(
          phase: account == null
              ? AuthPhase.unauthenticated
              : AuthPhase.authenticated,
          account: account,
        ),
      );
    } catch (error) {
      final failure = Failure.from(error);
      emit(
        AuthState(
          phase: failure.signedOut
              ? AuthPhase.reauthenticate
              : AuthPhase.failed,
          error: failure,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
