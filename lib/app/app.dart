import 'package:package_info_plus/package_info_plus.dart';

import '../features/settings/presentation/settings.dart';
import '../features/updates/data/releases.dart';
import '../features/updates/presentation/update_bloc.dart';
import '../features/updates/presentation/update_banner.dart';
import '../features/codex/presentation/codex_bloc.dart';
import '../features/codex/presentation/page.dart';
import '../features/codex/data/integration.dart';

import 'dart:async';

import '../core/platform/desktop.dart';
import '../features/activity/presentation/activity.dart';
import '../features/notifications/data/notifications.dart';
import '../features/settings/presentation/settings_bloc.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:clock/clock.dart';

import '../features/authentication/data/portal.dart';
import '../features/authentication/domain/auth.dart';
import '../features/authentication/presentation/auth_bloc.dart';
import '../features/authentication/presentation/login.dart';
import '../features/quota/data/repository.dart';
import '../features/quota/presentation/quota_bloc.dart';
import '../features/api_keys/data/key_repository.dart';
import '../features/api_keys/presentation/keys_bloc.dart';
import '../features/api_keys/presentation/keys_page.dart';
import '../features/dashboard/presentation/dashboard.dart';
import '../features/onboarding/presentation/setup.dart';
import '../core/storage/database.dart';
import 'theme/theme.dart';
import 'router/routes.dart';

class Companion extends StatelessWidget {
  const Companion({super.key, required this.services});
  final GetIt services;
  ConfigureUpdates _configuration(Preferences p) =>
      ConfigureUpdates(p.source, p.prerelease, p.autoUpdates);
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: services<SettingsBloc>()),
      BlocProvider.value(value: services<ActivityBloc>()),
      BlocProvider(
        create: (context) =>
            UpdateBloc(services<Releases>())
              ..add(_configuration(context.read<SettingsBloc>().state)),
      ),
      BlocProvider(
        create: (_) => AuthBloc(services<Portal>())..add(const Restore()),
      ),
    ],
    child: MultiBlocListener(
      listeners: [
        BlocListener<SettingsBloc, Preferences>(
          listenWhen: (a, b) =>
              a.autoUpdates != b.autoUpdates ||
              a.source != b.source ||
              a.prerelease != b.prerelease,
          listener: (context, p) =>
              context.read<UpdateBloc>().add(_configuration(p)),
        ),
        BlocListener<UpdateBloc, UpdateState>(
          listenWhen: (a, b) => a.step != b.step,
          listener: (context, state) {
            final history = context.read<ActivityBloc>();
            final prefs = context.read<SettingsBloc>().state;
            switch (state.step) {
              case UpdateStep.available:
                services<Notifications>().updateAvailable(
                  prefs,
                  state.release!,
                );
              case UpdateStep.failed:
                history.log('Updates', state.error.toString(), warning: true);
              case UpdateStep.verified:
                history.log('Updates', 'Installer downloaded and verified');
              case UpdateStep.launched:
                history.log('Updates', 'Installer launched');
              default:
                break;
            }
          },
        ),
      ],
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          final prefs = context.read<SettingsBloc>().state;
          final history = services<ActivityBloc>();
          if (state.account != null) {
            history.log('Account', 'Session established');
          }
          if (state.phase == AuthPhase.failed ||
              state.phase == AuthPhase.reauthenticate ||
              state.phase == AuthPhase.unauthenticated) {
            services<Desktop>().update(null, prefs);
            if (state.phase == AuthPhase.reauthenticate) {
              history.log('Account', 'Sign-in required', warning: true);
              services<Notifications>().send(
                prefs,
                Alert.session,
                'Sign in to resume monitoring',
              );
            } else if (state.phase == AuthPhase.unauthenticated) {
              history.log('Account', 'Signed out');
            }
          }
        },
        builder: (context, state) {
          if (state.account case final account?) {
            return Workspace(account, services);
          }
          return MaterialApp(
            themeMode: ThemeMode.values.byName(
              context.select((SettingsBloc b) => b.state.theme),
            ),
            title: 'CLIRelay Companion',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: companionTheme(Brightness.light),
            darkTheme: companionTheme(Brightness.dark),
            home: state.phase == AuthPhase.restoring
                ? const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  )
                : const UpdateFrame(child: LoginPage()),
          );
        },
      ),
    ),
  );
}

class Workspace extends StatefulWidget {
  const Workspace(this.account, this.services, {super.key});
  final Account account;
  final GetIt services;
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  late final db = widget.services<Database>();
  late final scope = owner(widget.account);
  late final clock = widget.services<Clock>();
  late final router = GoRouter(
    initialLocation: Destination.overview.path,
    routes: [
      for (final d in Destination.values)
        GoRoute(
          path: d.path,
          builder: (context, state) => UpdateFrame(child: _shell(context, d)),
        ),
    ],
  );
  bool collapsed = false, setup = false;
  Selection? selection;
  late final desktop = widget.services<Desktop>();
  late final settings = widget.services<SettingsBloc>();
  late final history = widget.services<ActivityBloc>();
  late final alerts = widget.services<Notifications>();
  late final quota = QuotaBloc(
    LiveQuotas(widget.services<Portal>(), db, widget.account, clock),
    time: clock,
    initial: (enabled: settings.state.monitor, minutes: settings.state.minutes),
  );
  late final lifecycle = AppLifecycleListener(
    onResume: () => quota.add(Poll.resume),
  );
  late final commands = desktop.commands.listen((action) {
    switch (action) {
      case 'refresh':
        quota.add(Poll.refresh);
      case 'pause':
        settings.add((s) => s.copyWith(monitor: !s.monitor));
      default:
        setState(() => setup = false);
        router.go(action == 'selected' ? '/overview?focus=key' : '/$action');
        router.refresh();
    }
  });
  final ticks = StreamController<DateTime>.broadcast();
  late final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    ticks.add(clock.now());
    if (quota.state.next?.isAfter(clock.now()) == false) {
      quota.add(Poll.resume);
    }
  });
  bool failed = false;
  void observed(BuildContext context, QuotaState state) {
    final prefs = settings.state;
    desktop.update(state, prefs);
    if (state.busy) {
      return;
    }
    if (state.error != null) {
      history.log('Monitoring', state.error.toString(), warning: true);
      failed = true;
    } else if (state.snapshot case final snapshot?) {
      final keys = context.read<KeysBloc>();
      keys.add(Select(snapshot, null));
      if (!state.stale) {
        if (failed) {
          history.log('Monitoring', 'Connection restored');
          failed = false;
        }
        alerts.check(
          scope,
          prefs,
          snapshot,
          keys.state.id ?? snapshot.suggest(clock.now()),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    timer;
    lifecycle;
    commands;
    if (settings.state.minimized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          desktop.minimize();
        }
      });
    }
    _load();
  }

  Future<void> _load() async {
    final s = await db.read(scope, 'selection');
    setup = await db.read(scope, 'setup') == null;
    if (mounted) {
      setState(() => selection = Selection(id: s?['id'], model: s?['model']));
      // Mount the listeners before cached or very fast network results arrive.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          quota.add(settings.state.monitor || setup ? Poll.start : Poll.cache);
        }
      });
    }
  }

  void finish() {
    db.put(scope, 'setup', {'done': true});
    setState(() => setup = false);
    router.go('/overview');
  }

  @override
  void dispose() {
    timer.cancel();
    ticks.close();
    commands.cancel();
    lifecycle.dispose();
    quota.close();
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (selection == null) {
      return const SizedBox.shrink();
    }
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => KeysBloc(
            widget.services<KeyRepository>(),
            db,
            scope,
            clock,
            selection!,
          ),
        ),
        BlocProvider.value(value: quota),
        BlocProvider(
          create: (_) =>
              CodexBloc(widget.services<Integration>())..add(const Inspect()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<QuotaBloc, QuotaState>(listener: observed),
          BlocListener<SettingsBloc, Preferences>(
            listener: (context, prefs) {
              quota.add((enabled: prefs.monitor, minutes: prefs.minutes));
              desktop.update(quota.state, prefs);
            },
          ),
          BlocListener<CodexBloc, CodexState>(
            listener: (_, state) {
              if (state.result != null) {
                history.log('Codex', state.result!);
              }
              if (state.error != null) {
                history.log('Codex', state.error.toString(), warning: true);
              }
            },
          ),
          BlocListener<KeysBloc, Selection>(
            listenWhen: (a, b) => a.id != b.id,
            listener: (_, s) => history.log('Keys', 'Active key selected'),
          ),
        ],
        child: BlocSelector<SettingsBloc, Preferences, String>(
          selector: (p) => p.theme,
          builder: (context, theme) => MaterialApp.router(
            themeMode: ThemeMode.values.byName(theme),
            title: 'CLIRelay Companion',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: companionTheme(Brightness.light),
            darkTheme: companionTheme(Brightness.dark),
            routerConfig: router,
          ),
        ),
      ),
    );
  }

  Widget _shell(BuildContext context, Destination d) {
    return StreamBuilder<DateTime>(
      stream: d == Destination.overview || d == Destination.keys
          ? ticks.stream
          : null,
      builder: (context, tick) {
        final now = tick.data ?? clock.now();
        final prefs = context.watch<SettingsBloc>().state;
        return StatefulBuilder(
          builder: (context, local) {
            final q = context.watch<QuotaBloc>().state;
            final narrow = collapsed || MediaQuery.sizeOf(context).width < 920;
            final theme = Theme.of(context);
            return Scaffold(
              body: Row(
                children: [
                  Container(
                    width: narrow ? 76 : 216,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(
                        right: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 18,
                    ),
                    child: Material(
                      color: theme.colorScheme.surface,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (!narrow) ...[
                                Image.asset('assets/app.png', width: 30),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'CLIRelay',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                              IconButton(
                                tooltip: 'Toggle sidebar',
                                onPressed: () =>
                                    local(() => collapsed = !collapsed),
                                icon: const Icon(Icons.menu),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          for (final item in Destination.values)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Tooltip(
                                message: item.label,
                                child: narrow
                                    ? IconButton(
                                        isSelected: d == item && !setup,
                                        icon: Icon(item.icon),
                                        onPressed: () {
                                          local(() => setup = false);
                                          context.go(item.path);
                                        },
                                      )
                                    : ListTile(
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: narrow ? 14 : 16,
                                        ),
                                        selected: d == item && !setup,
                                        selectedTileColor:
                                            theme.colorScheme.primaryContainer,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        leading: Icon(item.icon),
                                        title: narrow ? null : Text(item.label),
                                        onTap: () {
                                          local(() => setup = false);
                                          context.go(item.path);
                                        },
                                      ),
                              ),
                            ),
                          const Spacer(),
                          const Divider(),
                          if (!narrow)
                            ListTile(
                              contentPadding: const EdgeInsets.all(6),
                              title: Text(
                                widget.account.username,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                q.error == null
                                    ? 'Connected'
                                    : 'Check connection',
                              ),
                            ),
                          IconButton(
                            onPressed: () => signOut(context),
                            tooltip: 'Sign out',
                            icon: const Icon(Icons.logout),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1130),
                        child: SingleChildScrollView(
                          key: ValueKey((setup, d)),
                          padding: EdgeInsets.all(narrow ? 20 : 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 18,
                            children: [
                              if (!setup)
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        d.label,
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (q.busy)
                                      const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    IconButton(
                                      tooltip: 'Refresh now',
                                      onPressed: q.busy
                                          ? null
                                          : () => context.read<QuotaBloc>().add(
                                              Poll.refresh,
                                            ),
                                      icon: const Icon(Icons.refresh),
                                    ),
                                  ],
                                ),
                              if (!setup && d == Destination.overview)
                                Row(
                                  children: [
                                    Icon(
                                      q.error == null
                                          ? Icons.sync
                                          : Icons.sync_problem,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${q.status}   ${q.next == null ? '' : '·   Next refresh in ${countdown(q.next!, now)}'}',
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => settings.add(
                                        (s) => s.copyWith(monitor: !s.monitor),
                                      ),
                                      child: Text(
                                        prefs.monitor ? 'Pause' : 'Resume',
                                      ),
                                    ),
                                  ],
                                ),
                              if (setup)
                                Setup(widget.account, clock.now(), () {
                                  finish();
                                  local(() {});
                                })
                              else
                                switch (d) {
                                  Destination.overview => Dashboard(
                                    now,
                                    threshold: prefs.threshold,
                                    focusKey:
                                        GoRouterState.of(context)
                                            .uri
                                            .queryParameters['focus'] ==
                                        'key',
                                  ),
                                  Destination.keys => KeysPage(
                                    now,
                                    threshold: prefs.threshold,
                                  ),
                                  Destination.activity => const ActivityPage(),
                                  Destination.codex => CodexPage(
                                    widget.account.base,
                                  ),
                                  Destination.settings => SettingsPage(
                                    widget.account,
                                    db,
                                    desktop,
                                    alerts,
                                    widget.services<PackageInfo>().version,
                                  ),
                                },
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
