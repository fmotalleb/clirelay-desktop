import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/components.dart';
import 'update_bloc.dart';

/// Shown both before sign-in and inside the account workspace.
class UpdateFrame extends StatelessWidget {
  const UpdateFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _UpdateBanner(),
      Expanded(child: child),
    ],
  );
}

class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<UpdateBloc>();
    final state = bloc.state;
    final release = state.release;
    if (release == null) {
      return const SizedBox.shrink();
    }
    final version = release.version;
    final verified = state.step == UpdateStep.verified;
    final title = switch (state.step) {
      UpdateStep.verified => 'Companion $version verified and ready to install',
      UpdateStep.launched => 'Installer opened. Quit Companion to finish.',
      UpdateStep.downloading => 'Downloading Companion $version…',
      UpdateStep.checking => 'Checking for updates…',
      UpdateStep.failed => state.error.toString(),
      _ => 'Companion $version is ready to download',
    };
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                const Icon(Icons.system_update_alt),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (release.notes.isNotEmpty)
                  IconButton(
                    tooltip: 'Release notes',
                    icon: const Icon(Icons.article_outlined),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text('Companion $version'),
                        content: SingleChildScrollView(
                          child: SelectableText(release.notes),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (state.step == UpdateStep.available ||
                    state.step == UpdateStep.failed)
                  FilledButton(
                    onPressed: () => bloc.add(Download(release)),
                    child: Text(
                      state.step == UpdateStep.failed
                          ? 'Retry download'
                          : 'Download',
                    ),
                  ),
                if (verified)
                  FilledButton(
                    onPressed: () async {
                      if (await confirm(
                            context,
                            'Install Companion $version?',
                            'The SHA-256 checksum matches. Launch ${release.name} from ${release.url.host}?',
                            action: 'Install',
                          ) &&
                          context.mounted) {
                        bloc.add(Install(release));
                      }
                    },
                    child: const Text('Install update'),
                  ),
              ],
            ),
            if (state.step == UpdateStep.downloading)
              LinearProgressIndicator(value: state.progress),
          ],
        ),
      ),
    );
  }
}
