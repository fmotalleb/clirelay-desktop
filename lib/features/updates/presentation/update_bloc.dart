import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../core/errors/failure.dart';
import '../data/releases.dart';

enum UpdateStep {
  initial,
  checking,
  current,
  available,
  downloading,
  verified,
  launched,
  failed,
}

typedef UpdateState = ({
  UpdateStep step,
  Release? release,
  double? progress,
  Failure? error,
});

sealed class UpdateAction {
  const UpdateAction();
}

class Check extends UpdateAction {
  const Check(this.source, this.preview);
  final String source;
  final bool preview;
}

class Download extends UpdateAction {
  const Download();
}

class Install extends UpdateAction {
  const Install();
}

class UpdateBloc extends Bloc<UpdateAction, UpdateState> {
  UpdateBloc(Releases releases)
    : super((
        step: UpdateStep.initial,
        release: null,
        progress: null,
        error: null,
      )) {
    on<UpdateAction>((action, emit) async {
      var release = state.release;
      void show(UpdateStep step, [double? progress, Failure? error]) => emit((
        step: step,
        release: release,
        progress: progress,
        error: error,
      ));
      try {
        switch (action) {
          case Check():
            release = null;
            _file = null;
            show(UpdateStep.checking);
            release = await releases.check(action.source, action.preview);
            show(release == null ? UpdateStep.current : UpdateStep.available);
          case Download():
            if (release == null) {
              return;
            }
            show(UpdateStep.downloading);
            _file = await releases.download(
              release,
              (p) => show(UpdateStep.downloading, p),
            );
            show(UpdateStep.verified);
          case Install():
            if (release == null ||
                state.step != UpdateStep.verified ||
                _file == null) {
              return;
            }
            await releases.install(release, _file!);
            show(UpdateStep.launched);
        }
      } catch (_) {
        show(UpdateStep.failed, null, invalidUpdate);
      }
    }, transformer: droppable());
  }
  File? _file;
}
