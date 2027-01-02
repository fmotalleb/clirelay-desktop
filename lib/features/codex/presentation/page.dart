import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';

import '../../../core/errors/failure.dart';
import '../../api_keys/presentation/keys_page.dart';
import '../../api_keys/presentation/keys_bloc.dart';
import '../../quota/presentation/quota_bloc.dart';
import '../data/integration.dart';
import '../domain/config.dart';
import 'codex_bloc.dart';

class CodexPage extends StatefulWidget {
  const CodexPage(this.base, this.now, {super.key});
  final String base;
  final DateTime now;
  @override
  State<CodexPage> createState() => _CodexPageState();
}

class _CodexPageState extends State<CodexPage> {
  bool editing = false;

  @override
  void initState() {
    super.initState();
    context.read<CodexBloc>().add(const Inspect());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<CodexBloc>(), state = bloc.state;
    final status = state.status;
    final managed = status?.managed;
    return BlocListener<CodexBloc, CodexState>(
      listener: (context, state) async {
        if (state.error?.problem == Problem.conflict && mounted) {
          setState(() => editing = false);
        }
        if (state.result != null) setState(() => editing = false);
        if (state.preview case final preview?) {
          final change = preview.change;
          final warning =
              change is Configure && change.choice.exposure != Exposure.external
              ? '\n\nPersistent keys are readable by other processes. Machine-wide keys may be read by other users.'
              : '';
          if (await confirm(
                context,
                switch (change) {
                  Configure() => 'Review Codex changes',
                  Restore.previous => 'Restore previous settings?',
                  Restore.defaults => 'Restore Codex defaults?',
                },
                '${preview.text}$warning',
                action: change is Configure ? 'Apply changes' : 'Restore',
              ) &&
              context.mounted) {
            bloc.add(Apply(preview));
          }
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Panel([
            if (status != null) ...[
              SelectableText(status.path),
              if (managed != null) ...[
                Text(
                  '${managed.provider}  ·  ${managed.model}  ·  key ${managed.id}',
                ),
                Text(
                  '${managed.mode.name}  ·  ${managed.exposure.name} environment'
                  '${managed.mode == Mode.desktop ? '' : '  ·  CLI profile ${managed.profile}'}',
                ),
                SelectableText('Backup  ·  ${status.backup}'),
              ] else if (status.canReset) ...[
                Text(
                  'Provider  ·  ${status.provider ?? 'default'}     Model  ·  ${status.model ?? 'default'}',
                ),
                Text('Root overrides  ·  ${status.overrides.join(', ')}'),
              ] else
                const Text('Codex is using its built-in defaults.'),
            ],
            if (!editing) ...[
              if (state.busy) const LinearProgressIndicator(),
              if (state.error != null) Notice(state.error.toString()),
              if (state.result != null)
                Notice(
                  '${state.result}. Restart Codex to use the changes.',
                  warning: false,
                ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (status != null)
                    FilledButton.icon(
                      onPressed: state.busy
                          ? null
                          : () => setState(() => editing = true),
                      icon: const Icon(Icons.tune),
                      label: Text(
                        state.error?.problem == Problem.conflict
                            ? 'Review setup'
                            : managed == null
                            ? 'Set up Codex'
                            : 'Set up again',
                      ),
                    ),
                  if (managed != null)
                    OutlinedButton(
                      onPressed: state.busy
                          ? null
                          : () => bloc.add(const Prepare(Restore.previous)),
                      child: const Text('Restore previous settings'),
                    ),
                  if (status != null)
                    OutlinedButton(
                      onPressed: state.busy || !status.canReset
                          ? null
                          : () => bloc.add(const Prepare(Restore.defaults)),
                      child: const Text('Restore Codex defaults'),
                    ),
                  TextButton.icon(
                    onPressed: state.busy
                        ? null
                        : () => bloc.add(const Inspect()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Inspect'),
                  ),
                ],
              ),
              if (managed != null)
                const Text(
                  'Restore previous settings to return to your pre-setup configuration. Restore Codex defaults to also clear custom model, provider, profile and endpoint overrides.',
                ),
            ],
          ], title: managed == null ? 'Codex configuration' : 'Managed by Companion'),
          if (editing && status != null)
            BlocProvider(
              create: (context) {
                final keys = context.read<KeysBloc>();
                final initial = managed == null
                    ? keys.state.copyWith(loading: false, error: null)
                    : managed.base == widget.base
                    ? Selection(id: managed.id, model: managed.model)
                    : const Selection();
                return keys.draft(initial);
              },
              child: _SetupForm(widget.base, widget.now, status, () {
                setState(() => editing = false);
                bloc.add(const Inspect());
              }),
            ),
        ],
      ),
    );
  }
}

class _SetupForm extends StatefulWidget {
  const _SetupForm(this.base, this.now, this.status, this.cancel);
  final String base;
  final DateTime now;
  final CodexStatus status;
  Choice? get managed => status.managed;
  final VoidCallback cancel;
  @override
  State<_SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends State<_SetupForm> {
  late Mode mode = widget.managed?.mode ?? Mode.both;
  late Exposure exposure = widget.managed?.exposure ?? Exposure.user;
  late String profile = widget.managed?.profile ?? widget.status.freeProfile;
  late String provider = widget.status.suggestedProvider(widget.base);

  @override
  Widget build(BuildContext context) {
    final keys = context.watch<KeysBloc>(), selection = keys.state;
    final bloc = context.watch<CodexBloc>(), state = bloc.state;
    final quota = context.watch<QuotaBloc>().state;
    final snapshot = quota.snapshot;
    final ids = {
      if (snapshot != null)
        for (final key in snapshot.keys)
          if (key.active(widget.now)) key.id,
    };
    final model = selection.model,
        id = snapshot?.active(selection.id, widget.now)?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Panel([
          if (ids.isEmpty)
            Notice(
              quota.busy ? 'Loading keys…' : 'No active API keys. Refresh your account or check API Keys.',
            )
          else
            DropdownButton<String>(
              isExpanded: true,
              value: id,
              hint: const Text('Choose an active API key'),
              items: [
                for (final key in ids)
                  DropdownMenuItem(value: key, child: Text(key)),
              ],
              onChanged: selection.loading
                  ? null
                  : (v) => keys.add(Select(snapshot!, v)),
            ),
          if (id == null && selection.id != null)
            const Notice(
              'The previous key is unavailable. Choose another key to continue.',
            ),
        ], title: 'Codex API key'),
        if (id != null) const ModelPicker(),
        Panel([
          Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<Mode>(
              segments: const [
                ButtonSegment(value: Mode.cli, label: Text('CLI')),
                ButtonSegment(value: Mode.desktop, label: Text('Desktop')),
                ButtonSegment(value: Mode.both, label: Text('Both')),
              ],
              selected: {mode},
              onSelectionChanged: (s) => setState(() => mode = s.single),
            ),
          ),
          TextFormField(
            initialValue: provider,
            decoration: const InputDecoration(labelText: 'Provider ID'),
            onChanged: (v) => provider = v,
          ),
          if (mode != Mode.desktop)
            TextFormField(
              initialValue: profile,
              decoration: const InputDecoration(labelText: 'CLI profile'),
              onChanged: (v) => profile = v,
            ),
          DropdownButton<Exposure>(
            isExpanded: true,
            value: exposure,
            items: const [
              DropdownMenuItem(
                value: Exposure.user,
                child: Text('User environment'),
              ),
              DropdownMenuItem(
                value: Exposure.external,
                child: Text('Manage environment myself'),
              ),
              DropdownMenuItem(
                value: Exposure.machine,
                child: Text('Machine-wide · administrator required'),
              ),
            ],
            onChanged: widget.managed != null
                ? null
                : (v) => setState(() => exposure = v!),
          ),
          if (widget.managed != null)
            const Text(
              'Restore previous settings before changing the environment scope.',
            ),
          if (exposure != Exposure.external)
            Notice(
              exposure == Exposure.machine
                  ? 'All users may read this key. Requires elevation.'
                  : 'Other processes running as you can read the persistent key.',
            ),
          const Text(
            'Restart Codex after changes. Sign out and back in to reload the environment. On Linux, shells may need to import the systemd user environment.',
          ),
          if (state.busy) const LinearProgressIndicator(),
          if (state.error != null) Notice(state.error.toString()),
          Wrap(
            spacing: 12,
            children: [
              FilledButton(
                onPressed:
                    state.busy ||
                        selection.loading ||
                        selection.error != null ||
                        id == null ||
                        model == null ||
                        !selection.models.contains(model)
                    ? null
                    : () => bloc.add(
                        Prepare(
                          Configure((
                            base: widget.base,
                            id: id,
                            model: model,
                            profile: profile,
                            provider: provider,
                            mode: mode,
                            exposure: exposure,
                          )),
                        ),
                      ),
                child: const Text('Preview changes'),
              ),
              TextButton(
                onPressed: state.busy ? null : widget.cancel,
                child: const Text('Cancel setup'),
              ),
            ],
          ),
        ], title: 'Integration settings'),
      ],
    );
  }
}
