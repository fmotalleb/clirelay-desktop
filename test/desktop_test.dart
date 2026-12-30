// The app uses the legacy plugin adapters for Flutter desktop.
// ignore_for_file: deprecated_member_use
import 'package:clirelay_companion/core/platform/desktop.dart';
import 'package:clirelay_companion/features/quota/domain/quota.dart';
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

QuotaState _quota(double remaining) => QuotaState(
  snapshot: Snapshot(
    at: DateTime.utc(2026),
    buckets: [
      const QuotaBucket(
        keyId: 'key',
        metric: 'tokens',
        window: 'day',
        limit: 100,
        used: 100,
      ),
      QuotaBucket(
        metric: 'tokens',
        window: 'day',
        limit: 100,
        used: 100 - remaining,
      ),
    ],
    keys: const [],
  ),
);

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
    when(() => window.setIcon(any())).thenAnswer((_) async {});
    when(() => window.show()).thenAnswer((_) async => events.add('show'));
    when(() => window.restore()).thenAnswer((_) async => events.add('restore'));
    when(() => window.focus()).thenAnswer((_) async => events.add('focus'));
    when(() => tray.destroy())
        .thenAnswer((_) async => events.add('remove tray'));
    when(() => window.destroy()).thenAnswer((_) async => events.add('quit'));
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('tray and taskbar drain in 5% steps with the account quota', () async {
    for (var level = 100; level >= 0; level -= 5) {
      await desktop.update(_quota(level.toDouble()), const Preferences());
      final name = switch (level) {
        0 => 'empty',
        < 10 => 'critical-$level',
        < 20 => 'low-$level',
        <= 25 => 'warning-$level',
        _ => 'healthy-$level',
      };
      verify(() => tray.setIcon('assets/quota/$name.png')).called(1);
      verify(() => window.setIcon('assets/quota/$name.ico')).called(1);
    }
    for (final level in [0.1, 2.4, 5.1]) {
      await desktop.update(_quota(level), const Preferences());
    }
    verify(() => tray.setIcon('assets/quota/critical-5.png')).called(3);
    verify(() => window.setIcon('assets/quota/critical-5.ico')).called(1);
    verify(() => tray.setToolTip(any(that: contains('<1% remaining'))))
        .called(1);
  });

  test(
    'window colors use exact quota independent of tray and alerts',
    () async {
      when(() => tray.isSupported).thenReturn(false);
      await desktop.update(_quota(25.1), const Preferences(threshold: 40));
      verify(() => window.setIcon('assets/quota/healthy-25.ico')).called(1);
      await desktop.update(_quota(25), const Preferences());
      verify(() => window.setIcon('assets/quota/warning-25.ico')).called(1);
      await desktop.update(_quota(20), const Preferences());
      verify(() => window.setIcon('assets/quota/warning-20.ico')).called(1);
      await desktop.update(_quota(19.9), const Preferences());
      verify(() => window.setIcon('assets/quota/low-20.ico')).called(1);
      await desktop.update(_quota(10), const Preferences());
      verify(() => window.setIcon('assets/quota/low-10.ico')).called(1);
      await desktop.update(_quota(9.9), const Preferences(threshold: 1));
      verify(() => window.setIcon('assets/quota/critical-10.ico')).called(1);
      verifyNever(() => tray.setIcon(any()));
    },
  );

  test(
    'non-live states override the fill even when a window icon fails',
    () async {
      when(() => window.setIcon(any())).thenThrow(UnsupportedError('icon'));
      final state = _quota(50);
      await desktop.update(state.copyWith(stale: true), const Preferences());
      await desktop.update(state, const Preferences(monitor: false));
      await desktop.update(const QuotaState(), const Preferences());
      await desktop.update(null, const Preferences());
      expect(desktop.available, isTrue);
      expect(verify(() => tray.setIcon(captureAny())).captured, [
        'assets/stale.png',
        'assets/off.png',
        'assets/off.png',
        'assets/locked.png',
      ]);
    },
  );

  test('every quota level has bundled PNG and ICO assets', () async {
    for (final name in [
      'empty',
      'critical-5',
      'critical-10',
      for (var level = 10; level <= 20; level += 5) 'low-$level',
      'warning-20',
      'warning-25',
      for (var level = 25; level <= 100; level += 5) 'healthy-$level',
    ]) {
      for (final ext in ['png', 'ico']) {
        final data = await rootBundle.load('assets/quota/$name.$ext');
        expect(data.getUint32(0), ext == 'png' ? 0x89504e47 : 0x00000100);
      }
    }
  });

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
