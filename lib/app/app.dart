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
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AuthBloc(services<Portal>())..add(const Restore()),
    child: BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.account case final account?) {
          return Workspace(account, services);
        }
        return MaterialApp(
          title: 'CLIRelay Companion',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: companionTheme(Brightness.light),
          darkTheme: companionTheme(Brightness.dark),
          home: state.phase == AuthPhase.restoring
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : const LoginPage(),
        );
      },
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
        GoRoute(path: d.path, builder: (context, state) => _shell(context, d)),
    ],
  );
  bool collapsed = false, setup = false;
  Selection? selection;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await db.read(scope, 'selection');
    setup = await db.read(scope, 'setup') == null;
    if (mounted) {
      setState(() => selection = Selection(id: s?['id'], model: s?['model']));
    }
  }

  void finish() {
    db.put(scope, 'setup', {'done': true});
    setState(() => setup = false);
    router.go('/overview');
  }

  @override
  void dispose() {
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
        BlocProvider(
          create: (_) => QuotaBloc(
            LiveQuotas(widget.services<Portal>(), db, widget.account, clock),
          )..add(Poll.start),
        ),
      ],
      child: BlocListener<QuotaBloc, QuotaState>(
        listener: (context, state) {
          if (state.snapshot != null && !state.busy) {
            context.read<KeysBloc>().add(Select(state.snapshot!, null));
          }
        },
        child: MaterialApp.router(
          title: 'CLIRelay Companion',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: companionTheme(Brightness.light),
          darkTheme: companionTheme(Brightness.dark),
          routerConfig: router,
        ),
      ),
    );
  }

  Widget _shell(BuildContext context, Destination d) {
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
                    right: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!narrow) ...[
                          Image.asset('assets/app.png', width: 30),
                          const SizedBox(width: 10),
                          Text(
                            'CLIRelay',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                        ],
                        IconButton(
                          tooltip: 'Toggle sidebar',
                          onPressed: () => local(() => collapsed = !collapsed),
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
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: narrow ? 14 : 16,
                            ),
                            selected: d == item && !setup,
                            selectedTileColor:
                                theme.colorScheme.primaryContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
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
                          q.error == null ? 'Connected' : 'Check connection',
                        ),
                      ),
                    IconButton(
                      onPressed: () =>
                          context.read<AuthBloc>().add(const Logout()),
                      tooltip: 'Sign out',
                      icon: const Icon(Icons.logout),
                    ),
                  ],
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
                                        ?.copyWith(fontWeight: FontWeight.w700),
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
                          if (setup)
                            Setup(widget.account, clock.now(), () {
                              finish();
                              local(() {});
                            })
                          else
                            switch (d) {
                              Destination.overview => Dashboard(clock.now()),
                              Destination.keys => KeysPage(clock.now()),
                              _ => Panel([Text(widget.account.base)]),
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
  }
}
