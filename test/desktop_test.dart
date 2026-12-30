// The app uses the legacy plugin adapters for Flutter desktop.
// ignore_for_file: deprecated_member_use
import 'package:clirelay_companion/core/platform/desktop.dart';
import 'package:clirelay_companion/features/quota/presentation/quota_bloc.dart';
import 'package:clirelay_companion/features/settings/presentation/settings_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tray_manager/legacy.dart';
import 'package:tray_manager/tray_manager.dart' show TrayIcon;
import 'package:window_manager/legacy.dart';

class _Window extends Mock implements WindowManager {}

class _Tray extends Mock implements TrayManager {}

class _Icon extends Mock implements TrayIcon {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.fmotalleb.clirelay_companion/window');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late _Window window;
  late _Tray tray;
  late _Icon icon;
  late NativeDesktop desktop;
  final events = <String>[];

  setUpAll(() => registerFallbackValue(Menu()));
  setUp(() {
    events.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      events.add('${call.method} ${call.arguments}');
      return null;
    });
    window = _Window();
    tray = _Tray();
    icon = _Icon();
    desktop = NativeDesktop(window: window, tray: tray, windows: true);
    when(() => tray.isSupported).thenReturn(true);
    when(() => tray.trayIcon).thenReturn(icon);
    when(() => icon.setVisible(true)).thenReturn(true);
    when(() => tray.setIcon(any())).thenAnswer((_) async {});
    when(() => tray.setToolTip(any())).thenAnswer((_) async {});
    when(() => tray.setContextMenu(any())).thenAnswer((_) async {});
    when(() => window.show()).thenAnswer((_) async => events.add('show'));
    when(() => window.restore()).thenAnswer((_) async => events.add('restore'));
    when(() => window.focus()).thenAnswer((_) async => events.add('focus'));
    when(() => tray.destroy())
        .thenAnswer((_) async => events.add('remove tray'));
    when(() => window.destroy()).thenAnswer((_) async => events.add('quit'));
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Windows uses Explorer registration even for overflow icons and restores the window', () async {
    await desktop.update(null, const Preferences());
    expect(events, ['setCloseToTray true']);
    await desktop.update(const QuotaState(), const Preferences());
    expect(desktop.available, isTrue);
    verifyNever(icon.isVisible);
    final command = desktop.commands.first;
    desktop.onTrayIconMouseDown();
    expect(await command, 'overview');
    expect(events, [
      'setCloseToTray true',
      'setCloseToTray true',
      'show',
      'restore',
      'focus',
    ]);
  });

  test(
    'losing the Windows tray host restores the window and allows close',
    () async {
      await desktop.update(const QuotaState(), const Preferences());
      when(() => icon.setVisible(true)).thenReturn(false);
      await desktop.update(const QuotaState(), const Preferences());
      expect(desktop.available, isFalse);
      expect(events, ['setCloseToTray true', 'setCloseToTray false', 'show']);
    },
  );

  test(
    'Windows respects disabled monitoring and close-to-tray settings',
    () async {
      await desktop.update(
        const QuotaState(),
        const Preferences(monitor: false),
      );
      await desktop.update(const QuotaState(), const Preferences(tray: false));
      expect(events, ['setCloseToTray false', 'setCloseToTray false']);
    },
  );

  test(
    'explicit quit disarms Windows close interception before removing the icon',
    () async {
      await desktop.update(const QuotaState(), const Preferences());
      await desktop.quit();
      await desktop.update(const QuotaState(), const Preferences());
      expect(events, [
        'setCloseToTray true',
        'setCloseToTray false',
        'remove tray',
        'quit',
      ]);
    },
  );
}
