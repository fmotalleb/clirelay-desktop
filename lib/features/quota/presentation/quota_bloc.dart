import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../monitoring/domain/retry.dart';
import '../../../core/errors/failure.dart';
import '../domain/quotas.dart';
import '../domain/quota.dart';
part 'quota_bloc.freezed.dart';

@freezed
abstract class QuotaState with _$QuotaState {
  const QuotaState._();
  const factory QuotaState({
    Snapshot? snapshot,
    @Default(false) bool stale,
    @Default(false) bool busy,
    Failure? error,
    DateTime? next,
  }) = _QuotaState;
  String get status => busy
      ? (snapshot == null ? 'Starting' : 'Refreshing')
      : error?.signedOut == true
      ? 'Authentication required'
      : next == null
      ? 'Monitoring paused'
      : error?.problem == Problem.network
      ? 'Offline'
      : error != null
      ? 'Retrying'
      : 'Monitoring active';
}

enum Poll { start, refresh, cache, resume }

typedef Schedule = ({bool enabled, int minutes});

class QuotaBloc extends Bloc<Object, QuotaState> {
  QuotaBloc(
    Quotas quotas, {
    Clock? time,
    Schedule initial = (enabled: true, minutes: 5),
  }) : _clock = time ?? clock,
       _schedule = initial,
       super(const QuotaState()) {
    on<Schedule>((schedule, emit) {
      if (_schedule == schedule) {
        return;
      }
      final start = !_schedule.enabled && schedule.enabled;
      _schedule = schedule;
      _timer?.cancel();
      if (!state.busy) {
        emit(state.copyWith(next: _plan()));
        if (start) {
          add(Poll.refresh);
        }
      }
    });
    on<Poll>((event, emit) async {
      if (event == Poll.resume &&
          (!_schedule.enabled || state.next?.isAfter(_clock.now()) != false)) {
        return;
      }
      _timer?.cancel();
      emit(state.copyWith(busy: true, error: null, next: null));
      if (event == Poll.start || event == Poll.cache) {
        try {
          final cached = await quotas.cached();
          if (cached != null) {
            emit(QuotaState(snapshot: cached, stale: true, busy: true));
          }
        } catch (_) {
          /* A damaged snapshot should not prevent a live poll. */
        }
      }
      if (isClosed) {
        return;
      }
      if (event == Poll.cache) {
        emit(state.copyWith(busy: false, next: _plan()));
        return;
      }
      try {
        final snapshot = await quotas.fetch();
        _failures = 0;
        emit(QuotaState(snapshot: snapshot, next: _plan()));
      } catch (e) {
        if (isClosed) {
          return;
        }
        final failure = Failure.from(e);
        emit(
          state.copyWith(
            busy: false,
            stale: state.snapshot != null,
            error: failure,
            next: _plan(failure),
          ),
        );
      }
    }, transformer: droppable());
  }
  final Clock _clock;
  Schedule _schedule;
  int _failures = 0;
  Timer? _timer;
  DateTime? _plan([Failure? error]) {
    if (!_schedule.enabled || isClosed || error?.signedOut == true) {
      return null;
    }
    final delay = error == null
        ? Duration(minutes: _schedule.minutes)
        : retryDelay(_failures++, Random().nextDouble(), error.retryAfter);
    _timer = Timer(delay, () => add(Poll.refresh));
    return _clock.now().add(delay);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
