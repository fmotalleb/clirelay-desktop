// The compatibility adapters bind the Flutter runner window and asset paths.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:dbus/dbus.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:window_manager/legacy.dart';
import 'package:tray_manager/legacy.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:launch_at_startup/launch_at_startup.dart';

import '../../features/settings/presentation/settings_bloc.dart';
import '../../features/quota/domain/quota.dart';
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

String _quotaIcon(QuotaBucket bucket) {
  if (bucket.remaining == 0) return 'quota/empty';
  final percent = bucket.remainingPercent;
  // Reserve the empty icon for actual exhaustion, even below 2.5%.
  final level = (percent / 5).round().clamp(1, 20) * 5;
  final color = switch (percent) {
    < 10 => 'critical',
    < 20 => 'low',
    <= 25 => 'warning',
    _ => 'healthy',
  };
  return 'quota/$color-$level';
}

class NativeDesktop with WindowListener, TrayListener implements Desktop {
  NativeDesktop({WindowManager? window, TrayManager? tray, bool? windows})
    : _window = window ?? windowManager,
      _tray = tray ?? trayManager,
      _windows = windows ?? Platform.isWindows;

  final WindowManager _window;
  final TrayManager _tray;
  final bool _windows;
  static const _channel = MethodChannel(
    'dev.fmotalleb.clirelay_companion/window',
  );
  bool _quitting = false;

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
    if (!_tray.isSupported) {
      return false;
    }
    if (_windows || !Platform.isLinux) {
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
    await _window.ensureInitialized();
    if (!_windows) {
      _window.addListener(this);
    }
    _tray.addListener(this);
    await _window.setMinimumSize(const Size(700, 560));
    await update(null, prefs);
  }

  @override
  Future<void> minimize() async {
    if (_hide && await _supported()) {
      await _window.hide();
    } else {
      await _window.minimize();
    }
  }

  Future<void> open([String action = 'overview']) async {
    await _window.show();
    await _window.restore();
    await _window.focus();
    _commands.add(action);
  }

  @override
  void onWindowClose() async {
    if (_hide && await _supported()) {
      await _window.hide();
    } else {
      await quit();
    }
  }

  @override
  void onTrayIconMouseDown() => open();
  @override
  void onTrayIconRightMouseDown() => _tray.popUpContextMenu();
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

  Future<void> _setCloseToTray(bool enabled) async {
    if (_windows) {
      await _channel.invokeMethod<void>('setCloseToTray', enabled);
    } else {
      await _window.setPreventClose(enabled);
    }
  }

  @override
  Future<void> quit() async {
    if (_quitting) return;
    _quitting = true;
    await _pending;
    await _setCloseToTray(false);
    try {
      await _tray.destroy();
    } finally {
      await _window.destroy();
    }
  }

  Future<void> _pending = Future.value();
  String? _windowIcon;
  @override
  Future<void> update(QuotaState? state, Preferences prefs) =>
      _pending = _pending.then((_) => _update(state, prefs));
  Future<void> _update(QuotaState? state, Preferences prefs) async {
    if (_quitting) return;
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
        : _quotaIcon(main);
    final label = state == null
        ? 'Sign in required'
        : 'Account   ${main == null ? '—' : '${main.percent} remaining'}   ·   ${state.status}';
    // The running window can have a taskbar icon even without a tray host.
    if (_windowIcon != icon) {
      try {
        await _window.setIcon('assets/$icon.${_windows ? 'ico' : 'png'}');
        _windowIcon = icon;
      } catch (_) {
        // A desktop that rejects window icons can still support tray icons.
      }
    }
    try {
      available = await _supported();
      if (available) {
        // The native image loader decodes pixels and builds the Windows HICON.
        await _tray.setIcon('assets/$icon.png');
        await _tray.setToolTip('CLIRelay   ·   $label');
        await _tray.setContextMenu(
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
        // Explorer may keep a registered icon in the overflow area where
        // querying its screen rectangle (isVisible) fails.
        final trayIcon = _tray.trayIcon;
        available =
            trayIcon != null &&
            (_windows ? trayIcon.setVisible(true) : trayIcon.isVisible());
      }
    } catch (_) {
      available = false;
    }
    final wasHidden = _hide;
    _hide =
        available && prefs.monitor && prefs.tray && (_windows || state != null);
    await _setCloseToTray(_hide);
    if (wasHidden && !_hide) {
      await _window.show();
    }
  }

  @override
  Future<void> notify(String message, String target) async {
    try {
      if (Platform.isLinux) {
        await _linuxNotification(message, target);
        return;
      }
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

  final _targets = <int, String>{};
  late final _bus = DBusClient.session();
  static const _interface = 'org.freedesktop.Notifications';
  late final _notifier = DBusRemoteObject(
    _bus,
    name: _interface,
    path: DBusObjectPath('/org/freedesktop/Notifications'),
  );
  late final _actions =
      DBusRemoteObjectSignalStream(
        object: _notifier,
        interface: _interface,
        name: 'ActionInvoked',
      ).listen((signal) {
        final target = _targets.remove(signal.values.first.asUint32());
        if (target != null) {
          open(target);
        }
      });
  late final _closed = DBusRemoteObjectSignalStream(
    object: _notifier,
    interface: _interface,
    name: 'NotificationClosed',
  ).listen((signal) => _targets.remove(signal.values.first.asUint32()));
  Future<void> _linuxNotification(String message, String target) async {
    _actions;
    _closed;
    final result = await _notifier.callMethod(_interface, 'Notify', [
      const DBusString('CLIRelay Companion'),
      const DBusUint32(0),
      const DBusString('dialog-information'),
      const DBusString('CLIRelay Companion'),
      DBusString(message.replaceAll('&', '&amp;').replaceAll('<', '&lt;')),
      DBusArray.string(['default', 'Open']),
      DBusDict.stringVariant({}),
      const DBusInt32(-1),
    ], replySignature: DBusSignature('u'));
    _targets[result.returnValues.single.asUint32()] = target;
  }
}
