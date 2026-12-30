import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../domain/quotas.dart';
import '../domain/quota.dart';
part 'quota_bloc.freezed.dart';

@freezed
abstract class QuotaState with _$QuotaState {
  const factory QuotaState({
    Snapshot? snapshot,
    @Default(false) bool stale,
    @Default(false) bool busy,
    Failure? error,
  }) = _QuotaState;
}

enum Poll { start, refresh, cache }

class QuotaBloc extends Bloc<Poll, QuotaState> {
  QuotaBloc(Quotas quotas) : super(const QuotaState()) {
    on<Poll>((event, emit) async {
      emit(state.copyWith(busy: true, error: null));
      if (event != Poll.refresh) {
        try {
          final cached = await quotas.cached();
          if (cached != null) {
            emit(QuotaState(snapshot: cached, stale: true, busy: true));
          }
        } catch (_) {
          /* A corrupt cache must not prevent a live poll. */
        }
      }
      if (event == Poll.cache) {
        emit(state.copyWith(busy: false));
        return;
      }
      try {
        emit(QuotaState(snapshot: await quotas.fetch()));
      } catch (e) {
        emit(
          state.copyWith(
            busy: false,
            stale: state.snapshot != null,
            error: Failure.from(e),
          ),
        );
      }
    }, transformer: droppable());
  }
}
