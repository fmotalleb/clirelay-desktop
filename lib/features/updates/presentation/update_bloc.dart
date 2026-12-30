import 'dart:async';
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

class ConfigureUpdates extends UpdateAction {
  const ConfigureUpdates(this.source, this.preview, this.enabled);
  final String source;
  final bool preview;
  final bool enabled;
}

class Check extends UpdateAction {
  const Check({this.automatic = false});
  final bool automatic;
}

class Download extends UpdateAction {
  const Download(this.release);
  final Release release;
}

class Install extends UpdateAction {
  const Install(this.release);
  final Release release;
}

class UpdateBloc extends Bloc<UpdateAction, UpdateState> {
  UpdateBloc(this.releases)
    : super((
        step: UpdateStep.initial,
        release: null,
        progress: null,
        error: null,
      )) {
    on<UpdateAction>(_handle, transformer: sequential());
  }

  static const interval = Duration(hours: 12);
  final Releases releases;
  ConfigureUpdates? _policy;
  Timer? _timer;
  File? _file;

  Future<void> _handle(UpdateAction action, Emitter<UpdateState> emit) async {
    var release = state.release;
    void show(UpdateStep step, {double? progress, Failure? error}) =>
        emit((step: step, release: release, progress: progress, error: error));
    try {
      switch (action) {
        case ConfigureUpdates():
          final previous = _policy;
          _policy = action;
          _timer?.cancel();
          if (action.enabled && !isClosed) {
            _timer = Timer.periodic(interval, (_) {
              if (state.step != UpdateStep.checking &&
                  state.step != UpdateStep.downloading) {
                add(const Check(automatic: true));
              }
            });
          }
          final changed =
              previous != null &&
              (previous.source != action.source ||
                  previous.preview != action.preview);
          if (changed) {
            release = null;
            _file = null;
            show(UpdateStep.initial);
          }
          // A new source is saved only by explicitly requesting a check.
          if (!isClosed &&
              (action.enabled ||
                  previous != null && previous.source != action.source)) {
            add(Check(automatic: action.enabled));
          }
        case Check():
          final policy = _policy;
          if (policy == null ||
              state.step == UpdateStep.verified ||
              state.step == UpdateStep.launched ||
              action.automatic && !policy.enabled) {
            return;
          }
          release = null;
          show(UpdateStep.checking);
          release = await releases.check(policy.source, policy.preview);
          show(release == null ? UpdateStep.current : UpdateStep.available);
        case Download():
          if (release == null ||
              action.release != release ||
              (state.step != UpdateStep.available &&
                  state.step != UpdateStep.failed)) {
            return;
          }
          show(UpdateStep.downloading);
          _file = await releases.download(
            release,
            (p) => show(UpdateStep.downloading, progress: p),
          );
          show(UpdateStep.verified);
        case Install():
          if (release == null ||
              action.release != release ||
              state.step != UpdateStep.verified ||
              _file == null) {
            return;
          }
          await releases.install(release, _file!);
          show(UpdateStep.launched);
      }
    } catch (error) {
      show(UpdateStep.failed, error: Failure.from(error, Problem.update));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
