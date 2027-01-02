import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import '../../api_keys/presentation/keys_bloc.dart';
import '../../api_keys/presentation/keys_page.dart';
import '../../quota/presentation/quota_bloc.dart';
import '../../codex/domain/config.dart';
import '../data/integration.dart';
import 'opencode_bloc.dart';

class OpenCodePage extends StatefulWidget {
  const OpenCodePage(this.base, this.now, {super.key});
  final String base;
  final DateTime now;

  @override
  State<OpenCodePage> createState() => _OpenCodePageState();
}

class _OpenCodePageState extends State<OpenCodePage> {
  bool editing = false;

  @override
  void initState() {
    super.initState();
    context.read<OpenCodeBloc>().add(const OpenCodeInspect());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<OpenCodeBloc>();
    final state = bloc.state;
    final status = state.status;
    return BlocListener<OpenCodeBloc, OpenCodeState>(
      listener: (context, state) async {
        if (state.result != null && mounted) setState(() => editing = false);
        if (state.preview case final preview?) {
          if (await confirm(
                context,
                'Review OpenCode changes',
                preview.text,
                action: 'Apply changes',
              ) &&
              context.mounted) {
            bloc.add(OpenCodeApply(preview));
          }
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Panel([
            if (status != null) SelectableText(status.path),
            if (status?.managed == true)
              Text(
                '${status!.provider}  ·  ${status.models} models'
                '${status.model == null ? '' : '  ·  ${status.model}'}',
              )
            else
              const Text('OpenCode is not configured for CLIRelay.'),
            if (!editing) ...[
              if (state.busy) const LinearProgressIndicator(),
              if (state.error != null) Notice(state.error.toString()),
              if (state.result != null) Notice(state.result!, warning: false),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: state.busy
                        ? null
                        : () => setState(() => editing = true),
                    icon: const Icon(Icons.tune),
                    label: Text(
                      status?.managed == true
                          ? 'Update OpenCode'
                          : 'Set up OpenCode',
                    ),
                  ),
                  TextButton.icon(
                    onPressed: state.busy
                        ? null
                        : () => bloc.add(const OpenCodeInspect()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Inspect'),
                  ),
                ],
              ),
            ],
          ], title: 'OpenCode configuration'),
          if (editing && status != null)
            BlocProvider(
              create: (context) {
                final keys = context.read<KeysBloc>();
                final initial = const Selection();
                return keys.draft(initial);
              },
              child: _SetupForm(widget.base, widget.now, status, () {
                setState(() => editing = false);
                bloc.add(const OpenCodeInspect());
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
  final OpenCodeStatus status;
  final VoidCallback cancel;

  @override
  State<_SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends State<_SetupForm> {
  late String provider = widget.status.provider ?? widget.status.freeProvider;
  Exposure exposure = Exposure.user;

  @override
  Widget build(BuildContext context) {
    final keys = context.watch<KeysBloc>();
    final selection = keys.state;
    final bloc = context.watch<OpenCodeBloc>();
    final snapshot = context.watch<QuotaBloc>().state.snapshot;
    final ids = {
      if (snapshot != null)
        for (final key in snapshot.keys)
          if (key.active(widget.now)) key.id,
    };
    final id = snapshot?.active(selection.id, widget.now)?.id;
    final model = selection.model;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Panel([
          if (ids.isEmpty)
            const Notice(
              'No active API keys. Refresh your account or check API Keys.',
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
                  : (value) => keys.add(Select(snapshot!, value)),
            ),
          if (id == null && selection.id != null)
            const Notice(
              'The previous key is unavailable. Choose another key to continue.',
            ),
        ], title: 'OpenCode API key'),
        if (id != null) const ModelPicker(),
        Panel([
          TextFormField(
            initialValue: provider,
            decoration: const InputDecoration(labelText: 'Provider ID'),
            onChanged: (value) => provider = value,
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
            onChanged: (value) => setState(() => exposure = value!),
          ),
          if (exposure != Exposure.external)
            Notice(
              exposure == Exposure.machine
                  ? 'All users may read this key. Requires elevation.'
                  : 'Other processes running as you can read the persistent key.',
            ),
          if (bloc.state.busy) const LinearProgressIndicator(),
          if (bloc.state.error != null) Notice(bloc.state.error.toString()),
          Wrap(
            spacing: 12,
            children: [
              FilledButton(
                onPressed:
                    id == null ||
                        model == null ||
                        selection.loading ||
                        selection.error != null
                    ? null
                    : () => bloc.add(
                        OpenCodePrepare((
                          base: widget.base,
                          id: id,
                          model: model,
                          provider: provider.trim().isEmpty
                              ? 'clirelay'
                              : provider.trim(),
                          exposure: exposure,
                        )),
                      ),
                child: const Text('Preview changes'),
              ),
              TextButton(onPressed: widget.cancel, child: const Text('Cancel')),
            ],
          ),
        ], title: 'OpenCode provider'),
      ],
    );
  }
}
