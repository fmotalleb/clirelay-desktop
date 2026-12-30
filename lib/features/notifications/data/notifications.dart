import '../../updates/data/releases.dart';
import '../../../core/errors/failure.dart';
import '../../../core/platform/desktop.dart';
import '../../../core/storage/database.dart';
import '../../activity/presentation/activity.dart';
import '../../settings/presentation/settings_bloc.dart';
import '../../quota/domain/quota.dart';
import '../domain/alerts.dart';

class Notifications {
  Notifications(this.db, this.desktop, this.history);
  final Database db;
  final Desktop desktop;
  final ActivityBloc history;
  Future<void> updateAvailable(Preferences prefs, Release release) async {
    if (!prefs.notify || prefs.muted.contains(Alert.update)) {
      return;
    }
    final id = '${release.version}:${release.digest}';
    try {
      if ((await db.read('app', 'update-notice'))?['id'] == id) {
        return;
      }
      final message = 'Companion ${release.version} is ready to download';
      await desktop.notify(message, 'settings');
      history.log('Updates', message);
      await db.put('app', 'update-notice', {'id': id});
    } catch (_) {
      history.log('Notifications', Problem.notification.message, warning: true);
    }
  }

  Future<void> send(
    Preferences prefs,
    Alert? type,
    String text, [
    String target = 'overview',
  ]) async {
    if (type != null && (!prefs.notify || prefs.muted.contains(type))) {
      return;
    }
    try {
      await desktop.notify(text, target);
    } catch (_) {
      history.log('Notifications', Problem.notification.message, warning: true);
    }
  }

  Future<void> check(
    String scope,
    Preferences prefs,
    Snapshot snap,
    String? key,
  ) async {
    final memory = await db.read(scope, 'alerts') ?? {};
    final alerts = observe(memory, snap, key, prefs.threshold);
    await db.put(scope, 'alerts', memory);
    for (final alert in alerts) {
      final b = alert.bucket;
      final text = b == null
          ? 'Selected API key unavailable'
          : '${b.scope == 'key' ? 'API key' : 'Account'} · ${b.label} · ${b.percent} remaining';
      history.log(b == null ? 'Keys' : 'Quota', text, warning: true);
      if (alert.type == Alert.low &&
          b?.remaining == 0 &&
          !prefs.muted.contains(Alert.empty)) {
        continue;
      }
      await send(
        prefs,
        alert.type,
        text,
        b?.keyId != null ? 'selected' : 'overview',
      );
    }
  }
}
