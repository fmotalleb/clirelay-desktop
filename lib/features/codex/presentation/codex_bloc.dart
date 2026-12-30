import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/integration.dart';
import '../domain/config.dart';
import '../../../core/errors/failure.dart';
part 'codex_bloc.freezed.dart';

@freezed
sealed class CodexAction with _$CodexAction {
  const factory CodexAction.inspect() = Inspect;
  const factory CodexAction.preview(CodexChange change) = Prepare;
  const factory CodexAction.confirm(Preview preview) = Apply;
}

@freezed
abstract class CodexState with _$CodexState {
  const factory CodexState({
    CodexStatus? status,
    @Default(false) bool busy,
    Preview? preview,
    Failure? error,
    String? result,
  }) = _CodexState;
}

class CodexBloc extends Bloc<CodexAction, CodexState> {
  CodexBloc(Integration files) : super(const CodexState()) {
    on<CodexAction>((event, emit) async {
      final approved = state.preview;
      emit(CodexState(status: state.status, busy: true));
      try {
        switch (event) {
          case Inspect():
            emit(CodexState(status: await files.inspect()));
          case Prepare(:final change):
            emit(
              CodexState(
                status: state.status,
                preview: await files.preview(change),
              ),
            );
          case Apply(:final preview):
            if (approved != preview) {
              throw conflict;
            }
            await files.apply(preview);
            emit(
              CodexState(
                status: await files.inspect(),
                result: switch (preview.change) {
                  Restore.defaults => 'Codex defaults restored',
                  Restore.previous => 'Previous settings restored',
                  Configure() => 'Configuration updated',
                },
              ),
            );
        }
      } catch (e) {
        emit(
          CodexState(
            status: event is Inspect ? null : state.status,
            error: Failure.from(e, Problem.permission),
          ),
        );
      }
    }, transformer: droppable());
  }
}
