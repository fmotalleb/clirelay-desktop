import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../api_keys/presentation/keys_page.dart';
import '../../api_keys/presentation/keys_bloc.dart';
import '../../authentication/domain/auth.dart';
import '../../clients/presentation/clients_page.dart';
import '../../quota/presentation/quota_bloc.dart';
import '../../settings/presentation/settings.dart';
import '../../settings/presentation/settings_bloc.dart';

class Setup extends StatelessWidget {
  const Setup(this.account, this.now, this.finish, {super.key});

  final Account account;
  final DateTime now;
  final VoidCallback finish;

  @override
  Widget build(BuildContext context) {
    final quota = context.watch<QuotaBloc>().state;
    final settings = context.watch<SettingsBloc>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          'Set up Companion',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text(
          'Choose an API key and your preferred defaults. You can change everything later.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Panel([
          SelectableText('${account.username}   ·   ${account.base}'),
          if (quota.error != null)
            Notice(quota.error.toString())
          else
            Text(
              quota.snapshot == null
                  ? 'Checking account…'
                  : 'Connected to CLIRelay',
            ),
        ], title: 'Account'),
        _KeySelection(now),
        ExpansionTile(
          leading: const Icon(Icons.apps_outlined),
          title: const Text('Client integrations'),
          subtitle: const Text('Optional · configure Codex or OpenCode now'),
          shape: const Border(),
          children: [ClientsPage(account.base, now)],
        ),
        const MonitoringPanel(),
        const NotificationPanel(),
        const Panel([StartupOptions()], title: 'Startup preferences'),
        Panel([
          Text(
            'Monitoring   ${settings.monitor ? '${settings.minutes} min' : 'Off'}   ·   Threshold ${settings.threshold}%',
          ),
          Text(
            'API key   ${context.watch<KeysBloc>().state.id ?? 'None selected'}',
          ),
        ], title: 'Ready to go'),
        Row(
          children: [
            const Spacer(),
            TextButton(onPressed: finish, child: const Text('Skip setup')),
            FilledButton(onPressed: finish, child: const Text('Finish setup')),
          ],
        ),
      ],
    );
  }
}

class _KeySelection extends StatelessWidget {
  const _KeySelection(this.now);

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final quota = context.watch<QuotaBloc>().state;
    final keys = context.watch<KeysBloc>();
    final snapshot = quota.snapshot;
    final id = snapshot?.active(keys.state.id, now)?.id;
    final active = [
      if (snapshot != null)
        for (final key in snapshot.keys)
          if (key.active(now)) key.id,
    ];
    return Panel([
      if (active.isEmpty)
        Notice(
          quota.busy
              ? 'Loading API keys…'
              : 'No active API keys are available for this account.',
        )
      else
        DropdownButton<String>(
          isExpanded: true,
          value: id,
          hint: const Text('Choose an active API key'),
          items: [
            for (final key in active)
              DropdownMenuItem(value: key, child: Text(key)),
          ],
          onChanged: (value) => keys.add(Select(snapshot!, value)),
        ),
      if (id != null) const ModelPicker(),
    ], title: 'API key and models');
  }
}
