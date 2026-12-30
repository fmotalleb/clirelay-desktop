// The compatibility adapters bind the Flutter runner window and asset paths.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dbus/dbus.dart';
import 'package:window_manager/legacy.dart';
import 'package:tray_manager/legacy.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:launch_at_startup/launch_at_startup.dart';

import '../../features/settings/presentation/settings_bloc.dart';
import '../../features/quota/presentation/quota_bloc.dart';
import '../errors/failure.dart';

abstract interface class Desktop implements Startup {
  Stream<String> get commands;
  Future<void> update(QuotaState? state, Preferences prefs);
  Future<void> notify(String message, String target);
  Future<void> quit();
  Future<void> minimize();
  bool get available;
}

class NativeDesktop with WindowListener, TrayListener implements Desktop {
  final _commands = StreamController<String>.broadcast();
  @override
  Stream<String> get commands => _commands.stream;
  @override
  bool available = false;
  bool _hide = false;
  @override
  bool configure(bool enabled) {
    final manager = LaunchAtLogin.createWithIdAndDisplayName(
      'dev.fmotalleb.clirelay_companion',
      'CLIRelay Companion',
    );
    if (manager == null) {
      return false;
    }
    try {
      manager.setProgram(Platform.resolvedExecutable, []);
      return enabled ? manager.enable() : manager.disable();
    } finally {
      manager.dispose();
    }
  }

  Future<bool> _supported() async {
    if (!trayManager.isSupported) {
      return false;
    }
    if (!Platform.isLinux) {
      return true;
    }
    final bus = DBusClient.session();
    try {
      if (!await bus.nameHasOwner('org.kde.StatusNotifierWatcher')) {
        return false;
      }
      final watcher = DBusRemoteObject(
        bus,
        name: 'org.kde.StatusNotifierWatcher',
        path: DBusObjectPath('/StatusNotifierWatcher'),
      );
      return (await watcher.getProperty(
        'org.kde.StatusNotifierWatcher',
        'IsStatusNotifierHostRegistered',
      )).asBoolean();
    } catch (_) {
      return false;
    } finally {
      await bus.close();
    }
  }

  Future<void> init(Preferences prefs) async {
    await windowManager.ensureInitialized();
    windowManager.addListener(this);
    trayManager.addListener(this);
    await windowManager.setMinimumSize(const Size(700, 560));
    await update(null, prefs);
  }

  @override
  Future<void> minimize() async {
    if (_hide && await _supported()) {
      await windowManager.hide();
    } else {
      await windowManager.minimize();
    }
  }

  Future<void> open([String action = 'overview']) async {
    await windowManager.show();
    await windowManager.restore();
    await windowManager.focus();
    _commands.add(action);
  }

  @override
  void onWindowClose() async {
    if (_hide && await _supported()) {
      await windowManager.hide();
    } else {
      await quit();
    }
  }

  @override
  void onTrayIconMouseDown() => open();
  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();
  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'quit':
        quit();
      case 'pause' || 'refresh':
        _commands.add(menuItem.key!);
      default:
        open(menuItem.key ?? 'overview');
    }
  }

  @override
  Future<void> quit() async {
    await windowManager.setPreventClose(false);
    await trayManager.destroy();
    await windowManager.destroy();
  }

  Future<void> _pending = Future.value();
  @override
  Future<void> update(QuotaState? state, Preferences prefs) =>
      _pending = _pending.then((_) => _update(state, prefs));
  Future<void> _update(QuotaState? state, Preferences prefs) async {
    final snap = state?.snapshot;
    final main = snap?.primary;
    final icon = state == null
        ? 'locked'
        : !prefs.monitor
        ? 'off'
        : state.stale || state.error != null
        ? 'stale'
        : main == null
        ? 'off'
        : main.remaining == 0
        ? 'empty'
        : main.remainingPercent < prefs.threshold
        ? 'low'
        : 'healthy';
    final label = state == null
        ? 'Sign in required'
        : 'Account   ${main?.percent ?? '—'}   ·   ${state.status}';
    try {
      available = await _supported();
      if (available) {
        await trayManager.setIcon(
          'assets/$icon.${Platform.isWindows ? 'ico' : 'png'}',
        );
        await trayManager.setToolTip('CLIRelay   ·   $label');
        await trayManager.setContextMenu(
          Menu(
            items: [
              MenuItem(label: label, disabled: true),
              if (snap != null) ...[
                for (final b in snap.limits().take(8))
                  MenuItem(label: '${b.label}   ${b.percent}', disabled: true),
                MenuItem(
                  label:
                      'Updated ${snap.at.toLocal().toString().split('.').first}',
                  disabled: true,
                ),
              ],
              MenuItem.separator(),
              MenuItem(key: 'overview', label: 'Open dashboard'),
              if (state != null) ...[
                MenuItem(key: 'refresh', label: 'Refresh now'),
                MenuItem(
                  key: 'pause',
                  label: prefs.monitor
                      ? 'Pause monitoring'
                      : 'Resume monitoring',
                ),
                MenuItem(key: 'settings', label: 'Settings'),
              ],
              MenuItem.separator(),
              MenuItem(key: 'quit', label: 'Quit'),
            ],
          ),
        );
        available = trayManager.trayIcon?.isVisible() ?? false;
      }
    } catch (_) {
      available = false;
    }
    final wasHidden = _hide;
    _hide = available && prefs.monitor && prefs.tray && state != null;
    await windowManager.setPreventClose(_hide);
    if (wasHidden && !_hide) {
      await windowManager.show();
    }
  }

  @override
  Future<void> notify(String message, String target) async {
    try {
      await localNotifier.setup(appName: 'CLIRelay Companion');
      final notification = LocalNotification(
        title: 'CLIRelay Companion',
        body: message,
      );
      notification.onClick = () => open(target);
      notification.onClose = (_) => localNotifier.removeListener(notification);
      await notification.show();
    } catch (_) {
      throw const Failure(Problem.notification);
    }
  }
}
