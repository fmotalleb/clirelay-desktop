import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:go_router/go_router.dart';

import '../../authentication/domain/auth.dart';
import '../../authentication/presentation/auth_bloc.dart';
import '../../updates/data/releases.dart';
import '../../updates/presentation/update_bloc.dart';
import '../../../core/platform/desktop.dart';
import '../../../core/storage/database.dart';
import '../../notifications/data/notifications.dart';
import 'settings_bloc.dart';

Future<void> signOut(BuildContext context) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text(
        'This removes stored session credentials and account data. To remove Codex settings and its persistent key, restore them before signing out.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Review Codex'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Sign out'),
        ),
      ],
    ),
  );
  if (!context.mounted) {
    return;
  }
  if (leave == true) {
    context.read<AuthBloc>().add(const Logout());
  }
  if (leave == false) {
    context.go('/codex');
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage(
    this.account,
    this.db,
    this.desktop,
    this.alerts,
    this.version, {
    super.key,
  });
  final Account account;
  final Database db;
  final Desktop desktop;
  final Notifications alerts;
  final String version;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>();
    final prefs = settings.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Panel([
          SelectableText('${account.username}   ·   ${account.base}'),
          Wrap(
            spacing: 12,
            children: [
              OutlinedButton(
                onPressed: () => signOut(context),
                child: const Text('Sign out'),
              ),
              TextButton(
                onPressed: () => context.read<AuthBloc>().add(const Logout()),
                child: const Text('Reauthenticate'),
              ),
            ],
          ),
        ], title: 'Account'),
        const MonitoringPanel(),
        NotificationPanel(
          test: () => alerts.send(prefs, null, 'Notifications are working.'),
        ),
        Panel([
          const StartupOptions(),
          DropdownButtonFormField(
            initialValue: prefs.theme,
            decoration: const InputDecoration(labelText: 'Theme'),
            items: [
              for (final t in ThemeMode.values)
                DropdownMenuItem(value: t.name, child: Text(t.name)),
            ],
            onChanged: (v) => settings.add((s) => s.copyWith(theme: v!)),
          ),
          if (!desktop.available)
            const Notice(
              'No tray host detected. Closing the window quits Companion.',
              warning: false,
            ),
          TextButton(
            onPressed: desktop.quit,
            child: const Text('Quit Companion'),
          ),
        ], title: 'Application'),
        Panel([
          Text(
            account.persistent
                ? 'Session stored in system keyring'
                : 'Session-only mode · credentials are held in memory',
          ),
          Wrap(
            spacing: 12,
            children: [
              OutlinedButton(
                onPressed: () async {
                  await db.clear(owner(account), 'quota');
                  if (context.mounted) {
                    toast(
                      context,
                      'Cached snapshot removed. The next successful poll saves a new one.',
                    );
                  }
                },
                child: const Text('Clear cached data'),
              ),
              TextButton(
                onPressed: () => signOut(context),
                child: const Text('Remove saved credentials'),
              ),
            ],
          ),
        ], title: 'Security'),
        Panel([
          Text('CLIRelay Companion   ·   $version'),
          const UpdateControls(),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'CLIRelay Companion',
              applicationVersion: version,
            ),
            child: const Text('Open-source licenses'),
          ),
        ], title: 'About'),
      ],
    );
  }
}

class StartupOptions extends StatelessWidget {
  const StartupOptions({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>(), p = settings.state;
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Start at login'),
          value: p.startup,
          onChanged: (v) => settings.add((s) => s.copyWith(startup: v)),
        ),
        SwitchListTile(
          title: const Text('Start minimized'),
          value: p.minimized,
          onChanged: (v) => settings.add((s) => s.copyWith(minimized: v)),
        ),
        SwitchListTile(
          title: const Text('Minimize to tray on close'),
          value: p.tray,
          onChanged: (v) => settings.add((s) => s.copyWith(tray: v)),
        ),
      ],
    );
  }
}

class MonitoringPanel extends StatelessWidget {
  const MonitoringPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>(), prefs = settings.state;
    return Panel([
      SwitchListTile(
        title: const Text('Background monitoring'),
        value: prefs.monitor,
        onChanged: (v) => settings.add((s) => s.copyWith(monitor: v)),
      ),
      TextFormField(
        initialValue: '${prefs.minutes}',
        decoration: const InputDecoration(
          labelText: 'Refresh interval in minutes',
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (v) =>
            (int.tryParse(v ?? '') ?? 0).clamp(1, 1440) != int.tryParse(v ?? '')
            ? 'Enter 1 to 1440 minutes'
            : null,
        onChanged: (v) {
          final n = int.tryParse(v);
          if (n != null) {
            settings.add((s) => s.copyWith(minutes: n));
          }
        },
      ),
    ], title: 'Monitoring');
  }
}

class NotificationPanel extends StatelessWidget {
  const NotificationPanel({super.key, this.test});
  final VoidCallback? test;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>(), p = settings.state;
    return Panel([
      Text('Alert below ${p.threshold}% remaining'),
      Slider(
        value: p.threshold.toDouble(),
        min: 1,
        max: 100,
        divisions: 99,
        onChanged: (v) => settings.add((s) => s.copyWith(threshold: v.round())),
      ),
      SwitchListTile(
        title: const Text('Desktop notifications'),
        value: p.notify,
        onChanged: (v) => settings.add((s) => s.copyWith(notify: v)),
      ),
      if (p.notify)
        Wrap(
          children: [
            for (final type in Alert.values)
              FilterChip(
                label: Text(
                  const [
                    'Low quota',
                    'Exhausted',
                    'Key unavailable',
                    'Session expired',
                    'Updates',
                  ][type.index],
                ),
                selected: !p.muted.contains(type),
                onSelected: (on) => settings.add(
                  (s) => s.copyWith(
                    muted: on
                        ? s.muted.where((v) => v != type).toList()
                        : [...s.muted, type],
                  ),
                ),
              ),
          ],
        ),
      if (test != null)
        TextButton(
          onPressed: test,
          child: const Text('Send test notification'),
        ),
    ], title: 'Notifications');
  }
}

class UpdateControls extends StatefulWidget {
  const UpdateControls({super.key});
  @override
  State<UpdateControls> createState() => _UpdateControlsState();
}

class _UpdateControlsState extends State<UpdateControls> {
  final form = GlobalKey<FormState>();
  late String source = context.read<SettingsBloc>().state.source;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsBloc>(), p = settings.state;
    final bloc = context.watch<UpdateBloc>(), state = bloc.state;
    final busy =
        state.step == UpdateStep.checking ||
        state.step == UpdateStep.downloading;
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          TextFormField(
            initialValue: source,
            onChanged: (v) => source = v.trim(),
            validator: (_) {
              try {
                secureUri(source);
                return null;
              } catch (_) {
                return 'Enter a trusted HTTPS releases URL';
              }
            },
            decoration: const InputDecoration(
              labelText: 'Trusted GitHub-compatible releases feed',
            ),
          ),
          SwitchListTile(
            title: const Text('Include prereleases'),
            value: p.prerelease,
            onChanged: (v) => settings.add((s) => s.copyWith(prerelease: v)),
          ),
          if (busy) LinearProgressIndicator(value: state.progress),
          if (state.error != null) Notice(state.error.toString()),
          if (state.step == UpdateStep.current)
            const Text('You are up to date.'),
          if (state.step == UpdateStep.launched)
            const Text(
              'Installer opened. Quit Companion to complete installation.',
            ),
          if (state.release case final r?)
            SelectableText('Version ${r.version}   ·   ${r.name}\n${r.notes}'),
          Wrap(
            spacing: 12,
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (!form.currentState!.validate()) {
                          return;
                        }
                        if (source != p.source &&
                            !await confirm(
                              context,
                              'Trust this provider?',
                              'The provider supplies both the installer and checksum. Use only a trusted source.',
                            )) {
                          return;
                        }
                        if (!mounted) {
                          return;
                        }
                        final target = source;
                        settings.add((s) => s.copyWith(source: target));
                        bloc.add(Check(target, p.prerelease));
                      },
                child: const Text('Check for updates'),
              ),
              if (state.step == UpdateStep.available)
                FilledButton(
                  onPressed: () => bloc.add(const Download()),
                  child: const Text('Download and verify'),
                ),
              if (state.step == UpdateStep.verified)
                FilledButton(
                  onPressed: () async {
                    if (await confirm(
                          context,
                          'Launch verified installer?',
                          state.release!.url.toString(),
                          action: 'Install',
                        ) &&
                        mounted) {
                      bloc.add(const Install());
                    }
                  },
                  child: const Text('Install update'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
