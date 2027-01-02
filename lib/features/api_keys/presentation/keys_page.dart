import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:flutter/services.dart';

import '../../../core/errors/failure.dart';
import '../../dashboard/presentation/dashboard.dart';
import '../../quota/presentation/quota_bloc.dart';
import 'keys_bloc.dart';

class KeysPage extends StatelessWidget {
  const KeysPage(this.now, {super.key, this.threshold = 15});
  final DateTime now;
  final int threshold;
  Future<void> secret(BuildContext context, String id, bool copy) async {
    final repo = context.read<KeysBloc>().repository;
    if (!await confirm(
      context,
      copy ? 'Copy secret?' : 'Reveal secret?',
      copy
          ? 'Clipboard history and other applications may retain this secret.'
          : 'The key will be visible on screen.',
    )) {
      return;
    }
    try {
      final value = await repo.reveal(id);
      if (!context.mounted) {
        return;
      }
      if (copy) {
        await Clipboard.setData(ClipboardData(text: value));
        if (context.mounted) {
          toast(context, 'Key copied');
        }
      } else {
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('API key secret'),
            content: SelectableText(value),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Hide'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        toast(context, Failure.from(e).toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuotaBloc>().state;
    final snap = state.snapshot;
    final id = context.select((KeysBloc b) => b.state.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (state.error != null) Notice(state.error.toString()),
        if (snap == null || snap.keys.isEmpty)
          Text(state.busy ? 'Loading keys…' : 'No API keys available'),
        if (id != null && snap?.active(id, now) == null)
          const Notice(
            'Selected key unavailable. Choose another key to continue.',
          ),
        if (snap?.active(id, now) != null) const ModelPicker(),
        if (snap != null)
          for (final key in snap.keys)
            Panel([
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${key.id}${key.isDefault ? '   ·   Default' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (key.id == id) const Icon(Icons.check_circle_outline),
                  TextButton(
                    onPressed: key.active(now) && id != key.id
                        ? () =>
                              context.read<KeysBloc>().add(Select(snap, key.id))
                        : null,
                    child: Text(id == key.id ? 'Selected' : 'Select'),
                  ),
                ],
              ),
              Text(
                '${key.status(now)}   ·   ${key.expiresAt == null ? 'No expiration' : 'Expires ${stamp(key.expiresAt)}'}',
              ),
              if (key.rules.isNotEmpty)
                Text('Model rules   ${key.rules.join(', ')}'),
              Limits(snap.limits(key.id), now, threshold),
              if (key.active(now))
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => secret(context, key.id, false),
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('Reveal'),
                    ),
                    TextButton.icon(
                      onPressed: () => secret(context, key.id, true),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy secret'),
                    ),
                  ],
                ),
            ]),
      ],
    );
  }
}

class ModelPicker extends StatelessWidget {
  const ModelPicker({super.key});
  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<KeysBloc>();
    return _ModelPicker(key: ValueKey((bloc, bloc.state.id)));
  }
}

class _ModelPicker extends StatefulWidget {
  const _ModelPicker({super.key});

  @override
  State<_ModelPicker> createState() => _ModelPickerState();
}

class _ModelPickerState extends State<_ModelPicker> {
  @override
  void initState() {
    super.initState();
    context.read<KeysBloc>().add(const Discover());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<KeysBloc>(), state = bloc.state;
    return Panel([
      Row(
        children: [
          Expanded(
            child: Text(
              'Models   /   ${state.id ?? 'Choose a key'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          OutlinedButton(
            onPressed: state.id == null || state.loading
                ? null
                : () => bloc.add(const Discover()),
            child: Text(state.loading ? 'Checking…' : 'Refresh models'),
          ),
        ],
      ),
      if (state.error != null) Notice(state.error.toString()),
      if (state.models.isNotEmpty)
        DropdownMenu<String>(
          key: ValueKey((state.id, state.model)),
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          requestFocusOnTap: true,
          initialSelection: state.model,
          label: const Text('Search models'),
          onSelected: (m) {
            if (m != null) {
              bloc.add(Choose(m));
            }
          },
          dropdownMenuEntries: [
            for (final model in state.models)
              DropdownMenuEntry(value: model, label: model),
          ],
        ),
      if (state.models.isNotEmpty)
        Text('Newest available   ${state.models.first}')
      else if (!state.loading && state.error == null)
        const Text('No models available for this key.'),
    ]);
  }
}
