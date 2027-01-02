import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../data/integration.dart';
import '../../../core/errors/failure.dart';
import '../../codex/domain/config.dart';

sealed class OpenCodeAction {
  const OpenCodeAction();
}

final class OpenCodeInspect extends OpenCodeAction {
  const OpenCodeInspect();
}

final class OpenCodePrepare extends OpenCodeAction {
  const OpenCodePrepare(this.choice);
  final OpenCodeChoice choice;
}

final class OpenCodeApply extends OpenCodeAction {
  const OpenCodeApply(this.preview);
  final OpenCodePreview preview;
}

class OpenCodeState {
  const OpenCodeState({
    this.status,
    this.preview,
    this.busy = false,
    this.error,
    this.result,
  });
  final OpenCodeStatus? status;
  final OpenCodePreview? preview;
  final bool busy;
  final Failure? error;
  final String? result;
}

class OpenCodeBloc extends Bloc<OpenCodeAction, OpenCodeState> {
  OpenCodeBloc(OpenCodeIntegration files) : super(const OpenCodeState()) {
    on<OpenCodeAction>((action, emit) async {
      final approved = state.preview;
      emit(OpenCodeState(status: state.status, busy: true));
      try {
        switch (action) {
          case OpenCodeInspect():
            emit(OpenCodeState(status: await files.inspect()));
          case OpenCodePrepare(:final choice):
            emit(
              OpenCodeState(
                status: state.status,
                preview: await files.preview(choice),
              ),
            );
          case OpenCodeApply(:final preview):
            if (approved != preview) throw conflict;
            await files.apply(preview);
            emit(
              OpenCodeState(
                status: await files.inspect(),
                result: 'OpenCode configuration updated',
              ),
            );
        }
      } catch (e) {
        emit(
          OpenCodeState(
            status: action is OpenCodeInspect ? null : state.status,
            error: Failure.from(e, Problem.permission),
          ),
        );
      }
    }, transformer: droppable());
  }
}
