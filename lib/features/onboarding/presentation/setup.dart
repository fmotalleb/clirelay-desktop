import '../../settings/presentation/settings.dart';
import '../../settings/presentation/settings_bloc.dart';
import '../../clients/presentation/clients_page.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';

import '../../api_keys/presentation/keys_page.dart';
import '../../authentication/domain/auth.dart';
import '../../quota/presentation/quota_bloc.dart';
import '../../api_keys/presentation/keys_bloc.dart';

class Setup extends StatefulWidget {
  const Setup(this.account, this.now, this.finish, {super.key});
  final Account account;
  final DateTime now;
  final VoidCallback finish;
  @override
  State<Setup> createState() => _SetupState();
}

class _SetupState extends State<Setup> {
  int step = 0;
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<SettingsBloc>().state;
    final q = context.watch<QuotaBloc>().state;
    final key = context.watch<KeysBloc>().state.id;
    const labels = [
      'Verify account',
      'Select an API key',
      'Optional client setup',
      'Monitoring',
      'Notification threshold',
      'Startup preferences',
      'Setup summary',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          'Set up Companion',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        LinearProgressIndicator(value: (step + 1) / labels.length),
        Text('${step + 1} of ${labels.length}    /    ${labels[step]}'),
        if (step == 0)
          Panel([
            Text('${widget.account.username}   ·   ${widget.account.base}'),
            if (q.error != null)
              Notice(q.error.toString())
            else
              Text(
                q.snapshot != null
                    ? 'Connected to CLIRelay'
                    : 'Checking account…',
              ),
          ]),
        if (step == 1) KeysPage(widget.now),
        if (step == 2) ClientsPage(widget.account.base, widget.now),
        if (step == 3) const MonitoringPanel(),
        if (step == 4) const NotificationPanel(),
        if (step == 5) const Panel([StartupOptions()]),
        if (step == labels.length - 1)
          Panel([
            Text(
              'Monitoring   ${prefs.monitor ? '${prefs.minutes} min' : 'Off'}   ·   Threshold ${prefs.threshold}%   ·   Start at login ${prefs.startup ? 'on' : 'off'}',
            ),
            Text('Account   ${widget.account.username}'),
            Text('Key   ${key ?? 'None selected'}'),
          ]),
        Row(
          children: [
            if (step > 0)
              TextButton(
                onPressed: () => setState(() => step--),
                child: const Text('Back'),
              ),
            const Spacer(),
            TextButton(
              onPressed: widget.finish,
              child: const Text('Skip setup'),
            ),
            FilledButton(
              onPressed: step == labels.length - 1
                  ? widget.finish
                  : () => setState(() => step++),
              child: Text(step == labels.length - 1 ? 'Finish' : 'Next'),
            ),
          ],
        ),
      ],
    );
  }
}
