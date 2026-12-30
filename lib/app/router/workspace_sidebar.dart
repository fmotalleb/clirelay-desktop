import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/quota/presentation/quota_bloc.dart';
import '../../features/settings/presentation/settings.dart';
import 'routes.dart';

class WorkspaceSidebar extends StatefulWidget {
  const WorkspaceSidebar({
    super.key,
    required this.username,
    required this.selected,
  });

  final String username;
  final Destination? selected;

  @override
  State<WorkspaceSidebar> createState() => _WorkspaceSidebarState();
}

class _WorkspaceSidebarState extends State<WorkspaceSidebar> {
  bool collapsed = false;

  void select(Destination item) {
    if (item != widget.selected) {
      context.go(item.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final connected = context.select((QuotaBloc b) => b.state.error == null);
    final narrow = collapsed || MediaQuery.sizeOf(context).width < 920;
    final theme = Theme.of(context);
    return Container(
      width: narrow ? 76 : 216,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      child: Material(
        color: theme.colorScheme.surface,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!narrow) ...[
                  Image.asset('assets/app.png', width: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'CLIRelay',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
                IconButton(
                  tooltip: 'Toggle sidebar',
                  onPressed: () => setState(() => collapsed = !collapsed),
                  icon: const Icon(Icons.menu),
                ),
              ],
            ),
            const SizedBox(height: 28),
            for (final item in Destination.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Tooltip(
                  message: item.label,
                  child: narrow
                      ? IconButton(
                          isSelected: widget.selected == item,
                          icon: Icon(item.icon),
                          onPressed: () => select(item),
                        )
                      : ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          selected: widget.selected == item,
                          selectedTileColor: theme.colorScheme.primaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          leading: Icon(item.icon),
                          title: Text(item.label),
                          onTap: () => select(item),
                        ),
                ),
              ),
            const Spacer(),
            const Divider(),
            if (!narrow)
              ListTile(
                contentPadding: const EdgeInsets.all(6),
                title: Text(widget.username, overflow: TextOverflow.ellipsis),
                subtitle: Text(connected ? 'Connected' : 'Check connection'),
              ),
            IconButton(
              onPressed: () => signOut(context),
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
      ),
    );
  }
}
