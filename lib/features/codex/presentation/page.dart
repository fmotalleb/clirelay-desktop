import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';

import '../../api_keys/presentation/keys_page.dart';
import '../../api_keys/presentation/keys_bloc.dart';
import '../domain/config.dart';
import 'codex_bloc.dart';

class CodexPage extends StatefulWidget {
  const CodexPage(this.base, {super.key});
  final String base;
  @override
  State<CodexPage> createState() => _CodexPageState();
}

class _CodexPageState extends State<CodexPage> {
  Mode mode = Mode.both;
  Exposure exposure = Exposure.user;
  String profile = 'clirelay', provider = 'clirelay';
  @override
  Widget build(BuildContext context) {
    final selection = context.watch<KeysBloc>().state;
    final bloc = context.watch<CodexBloc>(), state = bloc.state;
    final model = selection.model, id = selection.id;
    return BlocListener<CodexBloc, CodexState>(
      listener: (context, state) async {
        if (state.preview case final preview?) {
          if (await confirm(
                context,
                'Review Codex changes',
                '${preview.text}\n\nPersistent keys are readable by other processes. Machine-wide keys may be read by other users.',
                action: 'Apply changes',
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
          const ModelPicker(),
          Panel([
            SelectableText(state.status),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SegmentedButton<Mode>(
                  segments: const [
                    ButtonSegment(value: Mode.cli, label: Text('CLI')),
                    ButtonSegment(value: Mode.desktop, label: Text('Desktop')),
                    ButtonSegment(value: Mode.both, label: Text('Both')),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => setState(() => mode = s.single),
                ),
                OutlinedButton(
                  onPressed: state.busy
                      ? null
                      : () => bloc.add(const Inspect()),
                  child: const Text('Inspect'),
                ),
              ],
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
              onChanged: (v) => setState(() => exposure = v!),
            ),
            if (exposure != Exposure.external)
              Notice(
                exposure == Exposure.machine
                    ? 'All users may read this key. Requires elevation.'
                    : 'Other processes running as you can read the persistent key.',
              ),
            const Text(
              'Restart Codex after changes. Sign out and back in to reload the environment. On Linux, shells may need to import the systemd user environment. Restore before changing environment scope.',
            ),
            if (state.busy) const LinearProgressIndicator(),
            if (state.error != null) Notice(state.error.toString()),
            if (state.result != null) Notice(state.result!, warning: false),
            Wrap(
              spacing: 12,
              children: [
                FilledButton(
                  onPressed: state.busy || id == null || model == null
                      ? null
                      : () => bloc.add(
                          Prepare((
                            base: widget.base,
                            id: id,
                            model: model,
                            profile: profile,
                            provider: provider,
                            mode: mode,
                            exposure: exposure,
                          )),
                        ),
                  child: const Text('Preview changes'),
                ),
                OutlinedButton(
                  onPressed: state.busy
                      ? null
                      : () => bloc.add(const Prepare(null)),
                  child: const Text('Restore previous settings'),
                ),
              ],
            ),
          ], title: 'Codex integration'),
        ],
      ),
    );
  }
}
