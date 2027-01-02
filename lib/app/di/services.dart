import 'package:package_info_plus/package_info_plus.dart';

import '../../features/updates/data/releases.dart';
import '../../features/codex/data/integration.dart';
import '../../features/codex/data/environment.dart';
import '../../features/opencode/data/integration.dart';
import '../../core/platform/desktop.dart';
import '../../features/activity/presentation/activity.dart';
import '../../features/notifications/data/notifications.dart';
import '../../features/settings/presentation/settings_bloc.dart';

import 'package:clock/clock.dart';
import 'package:get_it/get_it.dart';

import '../../core/storage/database.dart';
import '../../core/storage/vault.dart';
import '../../features/authentication/data/portal.dart';
import '../../features/api_keys/data/key_repository.dart';

Future<GetIt> services() async {
  final db = await Database.open();
  final portal = Portal(
    const Keyring(),
    clock,
    clearCache: (a) => db.clear(owner(a)),
  );
  final desktop = NativeDesktop();
  final prefs = Preferences.fromJson(await db.read('app', 'preferences') ?? {});
  final history = ActivityBloc(db, clock)..log('Account', 'Application opened');
  await desktop.init(prefs);
  final keys = LiveKeys(portal, clock);
  final info = await PackageInfo.fromPlatform();
  return GetIt.asNewInstance()
    ..registerSingleton<Clock>(clock)
    ..registerSingleton(db)
    ..registerSingleton(info)
    ..registerSingleton<Releases>(Distribution(info.version))
    ..registerSingleton<Desktop>(desktop)
    ..registerSingleton(history)
    ..registerSingleton(Notifications(db, desktop, history))
    ..registerSingleton(
      SettingsBloc(
        db,
        desktop,
        prefs,
        (e) => history.log('Monitoring', e.toString(), warning: true),
      ),
    )
    ..registerSingleton(portal)
    ..registerSingleton<Integration>(
      CodexFiles(
        codexDirectory(),
        db,
        keys,
        SystemEnvironment(),
        const Keyring(),
      ),
    )
    ..registerSingleton<OpenCodeIntegration>(
      OpenCodeFiles(opencodeDirectory(), keys, SystemEnvironment()),
    )
    ..registerSingleton<KeyRepository>(keys);
}
