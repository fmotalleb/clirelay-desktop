import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/storage/database.dart';
import '../../quota/domain/quota.dart';
import '../data/key_repository.dart';
part 'keys_bloc.freezed.dart';

@freezed
abstract class Selection with _$Selection {
  const factory Selection({
    String? id,
    String? model,
    @Default([]) List<String> models,
    @Default(false) bool loading,
    Failure? error,
  }) = _Selection;
}

@freezed
sealed class KeyAction with _$KeyAction {
  const factory KeyAction.select(Snapshot snapshot, String? id) = Select;
  const factory KeyAction.discover() = Discover;
  const factory KeyAction.choose(String model) = Choose;
}

class KeysBloc extends Bloc<KeyAction, Selection> {
  KeysBloc(
    KeyRepository repository,
    Database db,
    String scope,
    Clock clock,
    Selection initial,
  ) : this._(
        repository,
        clock,
        initial,
        (selection) => db.put(scope, 'selection', {
          'id': selection.id,
          'model': selection.model,
        }),
      );

  // Editing Codex should not change the key used by the dashboard.
  KeysBloc draft(Selection initial) => KeysBloc._(repository, clock, initial);

  KeysBloc._(
    this.repository,
    this.clock,
    Selection initial, [
    Future<void> Function(Selection)? persist,
  ]) : super(initial) {
    on<KeyAction>((action, emit) async {
      try {
        switch (action) {
          case Select(:final snapshot, :final id):
            if (id == null && state.id != null) {
              return;
            }
            final next = id ?? snapshot.suggest(clock.now());
            if (snapshot.active(next, clock.now()) == null ||
                state.id == next) {
              return;
            }
            emit(Selection(id: next));
          case Discover():
            if (state.id == null) {
              return;
            }
            emit(state.copyWith(loading: true, error: null));
            final models = await repository.models(state.id!);
            emit(
              state.copyWith(
                models: models,
                loading: false,
                model: models.contains(state.model)
                    ? state.model
                    : models.firstOrNull,
              ),
            );
          case Choose(:final model):
            if (!state.models.contains(model)) {
              return;
            }
            emit(state.copyWith(model: model));
        }
        if (!emit.isDone) {
          await persist?.call(state);
        }
      } catch (e) {
        emit(state.copyWith(loading: false, error: Failure.from(e)));
      }
    }, transformer: sequential());
  }
  final KeyRepository repository;
  final Clock clock;
}
