import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:intl/intl.dart';

import '../../quota/presentation/quota_bloc.dart';
import '../../quota/domain/quota.dart';
import '../../api_keys/presentation/keys_bloc.dart';

class Dashboard extends StatelessWidget {
  const Dashboard(
    this.now, {
    super.key,
    this.threshold = 15,
    this.focusKey = false,
  });
  final DateTime now;
  final int threshold;
  final bool focusKey;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuotaBloc>().state;
    final selected = context.select((KeysBloc b) => b.state.id);
    final snapshot = state.snapshot;
    final primary = snapshot?.primary;
    final keyPanel = Panel([
      if (selected == null)
        const Notice('Choose an active key in API Keys.', warning: false)
      else if (snapshot?.active(selected, now) == null)
        const Notice('Selected key unavailable')
      else
        Limits(snapshot!.limits(selected), now, threshold),
    ], title: 'Selected API key${selected == null ? '' : '  ·  $selected'}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (state.stale)
          const Notice('Stale data · showing the last saved snapshot'),
        if (state.error != null) Notice(state.error.toString()),
        if (focusKey) keyPanel,
        Panel([
          if (primary != null)
            QuotaLine(primary, now, threshold, hero: true)
          else
            Text(
              snapshot == null
                  ? (state.busy ? 'Checking limits…' : 'Quota unavailable')
                  : 'No account limits reported',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          Text(
            'Last successful update   ${stamp(snapshot?.at)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ], title: 'Account quota remaining'),
        if (snapshot != null)
          Panel([
            Limits(snapshot.limits(), now, threshold),
          ], title: 'Account limits'),
        if (!focusKey) keyPanel,
      ],
    );
  }
}

class Limits extends StatelessWidget {
  const Limits(this.values, this.now, this.threshold, {super.key});
  final Iterable<QuotaBucket> values;
  final DateTime now;
  final int threshold;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      if (values.isEmpty) const Text('No limits reported'),
      for (final bucket in values) QuotaLine(bucket, now, threshold),
    ],
  );
}

class QuotaLine extends StatelessWidget {
  const QuotaLine(
    this.bucket,
    this.now,
    this.threshold, {
    super.key,
    this.hero = false,
  });
  final QuotaBucket bucket;
  final DateTime now;
  final int threshold;
  final bool hero;
  @override
  Widget build(BuildContext context) {
    final b = bucket, p = b.remainingPercent;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final color = p < threshold
        ? (dark ? Colors.red.shade300 : Colors.red.shade800)
        : p < threshold + 10
        ? (dark ? Colors.amber : Colors.orange.shade900)
        : (dark ? Colors.tealAccent : Colors.teal.shade700);
    final fmt = NumberFormat('#,##0.####');
    return Row(
      children: [
        if (hero)
          SizedBox(
            width: 124,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                b.percent,
                style: theme.textTheme.displayMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text(
                '${b.label}${b.ruleId == null ? '' : '  /  Rule ${b.ruleId}'}',
                style: theme.textTheme.titleSmall,
              ),
              LinearProgressIndicator(
                value: p / 100,
                minHeight: hero ? 10 : 6,
                borderRadius: BorderRadius.circular(8),
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                semanticsLabel: 'Remaining quota',
                semanticsValue: b.percent,
              ),
              Text(
                '${fmt.format(b.used)} / ${fmt.format(b.limit)} used${b.resetsAt == null ? '' : '    ·    Resets in ${countdown(b.resetsAt!, now)}'}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (!hero)
          SizedBox(
            width: 70,
            child: Text(
              b.percent,
              textAlign: TextAlign.right,
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (p < threshold) Icon(Icons.warning_amber, color: color),
      ],
    );
  }
}
