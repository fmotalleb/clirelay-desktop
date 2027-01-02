import 'dart:async';

import 'package:clock/clock.dart';
import 'package:pub_semver/pub_semver.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:clirelay_companion/app/app.dart';
import 'package:clirelay_companion/app/router/workspace_sidebar.dart';
import 'package:clirelay_companion/core/errors/failure.dart';
import 'package:clirelay_companion/core/storage/database.dart';
import 'package:clirelay_companion/core/platform/desktop.dart';
import 'package:clirelay_companion/features/authentication/data/portal.dart';
import 'package:clirelay_companion/features/activity/presentation/activity.dart';
import 'package:clirelay_companion/features/api_keys/data/key_repository.dart';
import 'package:clirelay_companion/features/notifications/data/notifications.dart';
import 'package:clirelay_companion/features/settings/presentation/settings_bloc.dart';
import 'package:clirelay_companion/features/codex/data/integration.dart';
import 'package:clirelay_companion/features/codex/domain/config.dart';
import 'package:clirelay_companion/features/opencode/data/integration.dart';
import 'package:clirelay_companion/features/updates/data/releases.dart';

class TestDatabase extends Mock implements Database {}

class FakeDesktop extends Mock implements Desktop {}

class FakePortal extends Mock implements Portal {}

class FakeFiles implements Integration {
  Choice? managed = (
    base: 'https://test',
    id: 'first',
    model: 'custom-model',
    mode: Mode.cli,
    provider: 'gateway',
    profile: 'work',
    exposure: Exposure.external,
  );
  final applied = <CodexChange>[];

  @override
  Future<CodexStatus> inspect() async => CodexStatus(
    '/test/config.toml',
    managed: managed,
    backup: 'test.bak',
    freeProvider: 'clirelay-2',
    freeProfile: 'clirelay-3',
  );

  @override
  Future<Preview> preview(CodexChange change) async => (
    text: 'Example preview',
    change: change,
    before: '',
    variable: '',
    installation: null,
    stamp: '',
  );

  @override
  Future<void> apply(Preview preview) async {
    applied.add(preview.change);
    managed = switch (preview.change) {
      Configure(:final choice) => choice,
      Restore() => null,
    };
  }
}

class FakeReleases extends Mock implements Releases {}

class FakeKeys extends Mock implements KeyRepository {}

class FakeOpenCode implements OpenCodeIntegration {
  @override
  Future<OpenCodeStatus> inspect() async =>
      const OpenCodeStatus('/test/opencode.json');

  @override
  Future<OpenCodePreview> preview(OpenCodeChoice choice) async => (
    text: 'Example preview',
    before: '',
    variable: '',
    choice: choice,
    next: '',
  );

  @override
  Future<void> apply(OpenCodePreview preview) async {}
}

void main() {
  for (final width in [720.0, 1200.0]) {
    testWidgets(
      'sign in, onboard, monitor, select key, configure settings, sign out at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final db = TestDatabase();
        when(() => db.read(any(), any())).thenAnswer((_) async => null);
        when(() => db.put(any(), any(), any())).thenAnswer((_) async {});

        const account = (
          base: 'https://test',
          id: 'alice',
          username: 'Alice',
          persistent: true,
        );
        final desktop = FakeDesktop(),
            portal = FakePortal(),
            codex = FakeFiles(),
            keys = FakeKeys();
        registerFallbackValue(const Preferences());
        final commands = StreamController<String>.broadcast();
        when(() => desktop.commands).thenAnswer((_) => commands.stream);
        when(() => desktop.available).thenReturn(false);
        when(() => desktop.update(any(), any())).thenAnswer((_) async {});
        when(() => desktop.notify(any(), any())).thenAnswer((_) async {});
        when(() => portal.current).thenReturn(account);
        when(() => portal.failures).thenAnswer((_) => const Stream.empty());
        when(portal.restore).thenAnswer((_) async => null);
        when(() => portal.login(any(), any(), any(), any()))
            .thenAnswer((_) async => account);
        when(portal.logout).thenAnswer((_) async {});
        when(portal.me).thenAnswer((_) async => {'id': 'alice'});
        when(portal.keys).thenAnswer(
          (_) async => [
            {'id': 'first', 'is_default': true},
            {'id': 'second'},
          ],
        );
        when(portal.summary).thenAnswer((_) async => {'found': true});
        when(() => keys.models('first'))
            .thenAnswer((_) async => ['custom-model']);
        when(() => keys.models('second'))
            .thenAnswer((_) async => ['newest', 'old']);
        final releases = FakeReleases();
        final release = (
          version: Version(1, 2, 3),
          notes: 'Release news',
          digest: 'a' * 64,
          url: Uri.parse('https://example.org/setup'),
          name: 'setup',
        );
        when(() => releases.check(any(), any()))
            .thenAnswer((_) async => release);
        final history = ActivityBloc(db, clock);
        final settings = SettingsBloc(db, desktop, const Preferences(), (_) {});
        final services = GetIt.asNewInstance()
          ..registerSingleton<Portal>(portal)
          ..registerSingleton<Desktop>(desktop)
          ..registerSingleton<KeyRepository>(keys)
          ..registerSingleton<Integration>(codex)
          ..registerSingleton<OpenCodeIntegration>(FakeOpenCode())
          ..registerSingleton<Releases>(releases)
          ..registerSingleton<Clock>(clock)
          ..registerSingleton<Database>(db)
          ..registerSingleton(settings)
          ..registerSingleton(history)
          ..registerSingleton(Notifications(db, desktop, history))
          ..registerSingleton(
            PackageInfo(
              appName: 'Test',
              packageName: 'test',
              version: '1.0.0',
              buildNumber: '1',
            ),
          );
        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder.first);
          await tester.tap(finder.first);
          await tester.pumpAndSettle();
        }

        await tester.pumpWidget(Companion(services: services));
        await tester.pumpAndSettle();
        expect(
          find.text('Companion 1.2.3 is ready to download'),
          findsOneWidget,
        );
        verify(() => releases.check(const Preferences().source, false))
            .called(1);
        verify(
          () => desktop.notify(
            'Companion 1.2.3 is ready to download',
            'settings',
          ),
        ).called(1);
        await tap(find.text('Sign in'));
        expect(find.text('Enter your username'), findsOneWidget);
        for (final (i, value) in [
          'https://test',
          'Alice',
          'password',
        ].indexed) {
          await tester.enterText(find.byType(TextFormField).at(i), value);
        }
        await tap(find.text('Sign in'));
        expect(find.text('Set up Companion'), findsOneWidget);
        final sidebar = find.byType(WorkspaceSidebar);
        final originalSidebar = tester.state(sidebar);
        final originalRoute = ModalRoute.of(tester.element(sidebar))!;
        final originalScaffold = tester.state(find.byType(Scaffold));
        void expectSameWorkspace() {
          expect(tester.state(sidebar), same(originalSidebar));
          expect(tester.state(find.byType(Scaffold)), same(originalScaffold));
          expect(ModalRoute.of(tester.element(sidebar)), same(originalRoute));
        }

        await tap(find.text('Skip setup'));
        expectSameWorkspace();
        final user = find.descendant(of: sidebar, matching: find.text('Alice'));
        final signOut = find.byTooltip('Sign out');
        void expectAccountRow(String status) {
          final name = tester.getCenter(user);
          final indicator = tester.getCenter(find.byTooltip(status));
          final button = tester.getCenter(signOut);
          expect(indicator.dx, lessThan(name.dx));
          expect(name.dx, lessThan(button.dx));
          expect(indicator.dy, closeTo(name.dy, 1));
          expect(button.dy, closeTo(name.dy, 1));
        }

        if (width >= 920) {
          expectAccountRow('Connected');
        } else {
          expect(user, findsNothing);
          expect(signOut, findsOneWidget);
        }
        expect(find.text('No account limits reported'), findsOneWidget);
        expect(find.text('Selected API key  ·  first'), findsOneWidget);
        when(portal.summary).thenAnswer(
          (_) async => {
            'found': true,
            'limits': {'daily-limit': 100, 'daily-used': 97},
          },
        );
        await tap(find.byTooltip('Refresh now'));
        expect(find.text('3%'), findsWidgets);
        when(portal.summary).thenThrow(const Failure(Problem.network));
        await tap(find.byTooltip('Refresh now'));
        expect(find.textContaining('Stale data'), findsOneWidget);
        if (width >= 920) {
          expectAccountRow('Check connection');
          await tap(find.byTooltip('Toggle sidebar'));
          expect(user, findsNothing);
          expect(signOut, findsOneWidget);
        }
        await tester.tap(find.byTooltip('API Keys'));
        await tester.pump();
        expect(
          find.byType(WorkspaceSidebar, skipOffstage: false),
          findsOneWidget,
        );
        expect(find.text('Account quota remaining'), findsNothing);
        await tester.pumpAndSettle();
        expectSameWorkspace();
        expect(find.text('CLIRelay'), findsNothing);
        if (width >= 920) {
          await tap(find.byTooltip('Toggle sidebar'));
        }
        await tap(find.byTooltip('API Keys'));
        expectSameWorkspace();
        await tap(find.text('Select'));
        expect(
          find.textContaining('Newest available   newest'),
          findsOneWidget,
        );
        await tap(find.byTooltip('Activity'));
        expectSameWorkspace();
        expect(find.byTooltip('Codex'), findsNothing);
        await tap(find.byTooltip('Clients'));
        expectSameWorkspace();
        expect(find.text('Clients'), findsWidgets);
        expect(find.text('Codex'), findsOneWidget);
        expect(find.byType(ExpansionTile), findsOneWidget);
        expect(find.text('Restore previous settings'), findsOneWidget);
        await tap(find.text('Set up again'));
        await tap(find.text('Codex'));
        expect(find.text('Preview changes'), findsNothing);
        await tap(find.text('Codex'));
        expect(find.text('gateway'), findsOneWidget);
        expect(find.text('work'), findsOneWidget);
        expect(
          find.textContaining('Newest available   custom-model'),
          findsOneWidget,
        );
        await tap(find.text('Preview changes'));
        expect(find.text('Review Codex changes'), findsOneWidget);
        await tap(find.text('Cancel'));
        expect(codex.applied, isEmpty);
        await tap(find.byType(DropdownButton<String>));
        await tap(find.text('second').last);
        expect(
          find.textContaining('Newest available   newest'),
          findsOneWidget,
        );
        await tap(find.text('Preview changes'));
        await tap(find.text('Apply changes'));
        expect(codex.managed?.id, 'second');
        expect(codex.managed?.model, 'newest');
        expect(codex.managed?.mode, Mode.cli);
        expect(codex.managed?.exposure, Exposure.external);
        expect(codex.managed?.profile, 'work');
        expect(codex.managed?.provider, 'gateway');
        await tap(find.text('Restore Codex defaults'));
        expect(find.text('Restore Codex defaults?'), findsOneWidget);
        await tap(find.text('Cancel'));
        expect(codex.applied, hasLength(1));
        await tap(find.text('Restore Codex defaults'));
        await tap(find.text('Restore'));
        expect(codex.applied.last, Restore.defaults);
        expect(find.text('Restore previous settings'), findsNothing);
        expect(find.textContaining('Codex defaults restored'), findsOneWidget);
        await tap(find.text('Set up Codex'));
        expect(find.text('clirelay-2'), findsOneWidget);
        expect(find.text('clirelay-3'), findsOneWidget);
        await tap(find.text('Cancel setup'));
        expectSameWorkspace();
        await tap(find.byTooltip('Settings'));
        expectSameWorkspace();
        await tester.enterText(find.byType(TextFormField).first, '0');
        await tester.pumpAndSettle();
        await tap(find.byTooltip('Settings'));
        expectSameWorkspace();
        expect(find.text('Enter 1 to 1440 minutes'), findsOneWidget);
        commands.add('selected');
        await tester.pumpAndSettle();
        expectSameWorkspace();
        expect(
          tester.getTopLeft(find.text('Selected API key  ·  second')).dy,
          lessThan(tester.getTopLeft(find.text('Account quota remaining')).dy),
        );
        commands.add('settings');
        await tester.pumpAndSettle();
        expectSameWorkspace();
        expect(find.text('Reauthenticate'), findsOneWidget);
        await tap(find.byTooltip('Sign out'));
        await tap(find.text('Review clients'));
        expectSameWorkspace();
        expect(find.text('Set up Codex'), findsOneWidget);
        commands.add('codex');
        await tester.pumpAndSettle();
        expectSameWorkspace();
        expect(find.text('Set up Codex'), findsOneWidget);
        await tap(find.byTooltip('Sign out'));
        await tap(find.widgetWithText(FilledButton, 'Sign out'));
        expect(find.text('Sign in'), findsOneWidget);
        expect(find.text('Download'), findsOneWidget);
        verifyNever(() => releases.download(release, any()));
        verifyNever(() => releases.check(any(), any()));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
        unawaited(commands.close());
        history.close();
        settings.close();
        await tester.pumpAndSettle();
      },
    );
  }
}
