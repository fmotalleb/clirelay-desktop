import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'theme/theme.dart';
import 'router/routes.dart';

class Companion extends StatefulWidget {
  const Companion({super.key, required this.services});
  final GetIt services;
  @override
  State<Companion> createState() => _CompanionState();
}

class _CompanionState extends State<Companion> {
  late final router = GoRouter(
    initialLocation: Destination.overview.path,
    routes: [
      for (final d in Destination.values)
        GoRoute(
          path: d.path,
          builder: (context, state) =>
              Scaffold(body: Center(child: Text(d.label))),
        ),
    ],
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'CLIRelay Companion',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: companionTheme(Brightness.light),
    darkTheme: companionTheme(Brightness.dark),
    routerConfig: router,
  );
}
