import 'dart:async';
import 'dart:io';

import 'package:clirelay_companion/core/platform/desktop.dart';
import 'package:clirelay_companion/core/storage/database.dart';
import 'package:clirelay_companion/features/activity/presentation/activity.dart';
import 'package:clirelay_companion/features/notifications/data/notifications.dart';
import 'package:clirelay_companion/features/settings/presentation/settings_bloc.dart';
import 'package:clirelay_companion/features/updates/data/releases.dart';
import 'package:clirelay_companion/features/updates/presentation/update_banner.dart';
import 'package:clirelay_companion/features/updates/presentation/update_bloc.dart';
import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pub_semver/pub_semver.dart';

class TestDesktop extends Mock implements Desktop {}

class TestReleases implements Releases {
  int checks = 0, downloads = 0, installs = 0;
  final release = (
    version: Version(2, 0, 0),
    notes: 'Improvements',
    name: 'companion.deb',
    digest: 'a' * 64,
    url: Uri.parse('https://example.org/companion.deb'),
  );
  Completer<Release?>? waiting;
  bool offline = false;
  @override
  Future<Release?> check(String source, bool prerelease) async {
    checks++;
    if (offline) {
      throw invalidUpdate;
    }
    if (waiting != null) {
      return waiting!.future;
    }
    return release;
  }

  @override
  Future<File> download(Release choice, void Function(double) progress) async {
    downloads++;
    progress(0.5);
    return File('fixture.deb');
  }

  @override
  Future<void> install(Release choice, File file) async {
    installs++;
  }
}

void main() {
  const enabled = ConfigureUpdates('https://example.org/releases', false, true);
  const disabled = ConfigureUpdates(
    'https://example.org/releases',
    false,
    false,
  );
  testWidgets('startup, retry after failure, periodic checks and opt-out', (
    tester,
  ) async {
    final feed = TestReleases()..offline = true;
    final bloc = UpdateBloc(feed)..add(enabled);
    await tester.pump();
    expect(bloc.state.step, UpdateStep.failed);
    feed.offline = false;
    await tester.pump(UpdateBloc.interval);
    expect(feed.checks, 2);
    expect(bloc.state.step, UpdateStep.available);
    bloc.add(disabled);
    await tester.pump();
    await tester.pump(UpdateBloc.interval * 2);
    expect(feed.checks, 2);
    bloc.add(const Check());
    await tester.pump();
    expect(feed.checks, 3);
    expect(feed.downloads, 0);
    unawaited(bloc.close());
    await tester.pump();
  });
  testWidgets('disabled startup and no overlapping scheduled checks', (
    tester,
  ) async {
    final feed = TestReleases()..waiting = Completer();
    final bloc = UpdateBloc(feed)..add(disabled);
    await tester.pump();
    expect(feed.checks, 0);
    bloc.add(enabled);
    await tester.pump();
    await tester.pump(UpdateBloc.interval);
    expect(feed.checks, 1);
    feed.waiting!.complete(null);
    await tester.pump();
    expect(bloc.state.step, UpdateStep.current);
    unawaited(bloc.close());
    await tester.pump();
  });
  testWidgets(
    'explicit download, staged update survives automatic check, install requires confirmation',
    (tester) async {
      final feed = TestReleases();
      final bloc = UpdateBloc(feed)..add(enabled);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: const MaterialApp(home: UpdateFrame(child: Scaffold())),
        ),
      );
      await tester.pumpAndSettle();
      expect(feed.downloads, 0);
      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(feed.downloads, 1);
      expect(bloc.state.step, UpdateStep.verified);
      await tester.pump(UpdateBloc.interval);
      expect(feed.checks, 1);
      expect(feed.installs, 0);
      await tester.tap(find.text('Install update'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(feed.installs, 0);
      await tester.tap(find.text('Install update'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Install'));
      await tester.pumpAndSettle();
      expect(feed.installs, 1);
      unawaited(bloc.close());
      await tester.pump();
    },
  );
  test('update alerts honor preferences and suppress the same version across sessions', () async {
    final db = Database(NativeDatabase.memory());
    final history = ActivityBloc(db, clock);
    final desktop = TestDesktop();
    when(() => desktop.notify(any(), any())).thenAnswer((_) async {});
    final update = TestReleases().release;
    final alerts = Notifications(db, desktop, history);
    await alerts.updateAvailable(
      const Preferences(muted: [Alert.update]),
      update,
    );
    verifyNever(() => desktop.notify(any(), any()));
    await alerts.updateAvailable(const Preferences(), update);
    await Notifications(
      db,
      desktop,
      history,
    ).updateAvailable(const Preferences(), update);
    verify(
      () => desktop.notify('Companion 2.0.0 is ready to download', 'settings'),
    ).called(1);
    await history.close();
    await db.close();
  });
}
