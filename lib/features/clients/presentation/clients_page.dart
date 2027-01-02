import 'package:material_ui/material_ui.dart';

import '../../codex/presentation/page.dart';
import '../../opencode/presentation/page.dart';

class ClientsPage extends StatelessWidget {
  const ClientsPage(this.base, this.now, {super.key});

  final String base;
  final DateTime now;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      ExpansionTile(
        leading: const Icon(Icons.terminal),
        title: const Text('Codex'),
        subtitle: const Text('CLI and Desktop'),
        initiallyExpanded: true,
        maintainState: true,
        shape: const Border(),
        children: [CodexPage(base, now)],
      ),
      ExpansionTile(
        leading: const Icon(Icons.code),
        title: const Text('OpenCode'),
        subtitle: const Text('OpenAI-compatible provider'),
        maintainState: true,
        shape: const Border(),
        children: [OpenCodePage(base, now)],
      ),
    ],
  );
}
