import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/storage/database.dart';
import '../../../core/errors/failure.dart';
part 'settings_bloc.freezed.dart';
part 'settings_bloc.g.dart';

enum Alert { low, empty, key, session, update }

@freezed
abstract class Preferences with _$Preferences {
  const factory Preferences({
    @Default(true) bool monitor,
    @Default(5) int minutes,
    @Default(15) int threshold,
    @Default(true) bool notify,
    @Default([]) List<Alert> muted,
    @Default(true) bool tray,
    @Default(false) bool startup,
    @Default(false) bool minimized,
    @Default('system') String theme,
    @Default(true) bool autoUpdates,
    @Default(false) bool prerelease,
    @Default('https://api.github.com/repos/fmotalleb/clirelay-desktop/releases')
    String source,
  }) = _Preferences;
  factory Preferences.fromJson(Map<String, dynamic> json) =>
      _$PreferencesFromJson(json);
}

abstract interface class Startup {
  bool configure(bool enabled);
}

typedef Change = Preferences Function(Preferences current);

class SettingsBloc extends Bloc<Change, Preferences> {
  SettingsBloc(Database db, Startup startup, Preferences initial, this.failure)
    : super(initial) {
    on<Change>((event, emit) async {
      final next = event(state);
      if (next.minutes < 1 ||
          next.minutes > 1440 ||
          next.threshold < 1 ||
          next.threshold > 100) {
        return;
      }
      try {
        if (next.startup != state.startup && !startup.configure(next.startup)) {
          throw const Failure(Problem.permission);
        }
        await db.put('app', 'preferences', next.toJson());
        emit(next);
      } catch (_) {
        failure(const Failure(Problem.permission));
      }
    }, transformer: sequential());
  }
  final void Function(Failure) failure;
}
