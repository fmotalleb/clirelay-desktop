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
      width: narrow ? 68 : 200,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Material(
        color: theme.colorScheme.surface,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!narrow) ...[
                  Image.asset('assets/app.png', width: 26),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'CLIRelay',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
                IconButton(
                  tooltip: 'Toggle sidebar',
                  onPressed: () => setState(() => collapsed = !collapsed),
                  icon: const Icon(Icons.menu, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final item in Destination.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Tooltip(
                  message: item.label,
                  child: narrow
                      ? IconButton(
                          isSelected: widget.selected == item,
                          icon: Icon(item.icon, size: 20),
                          onPressed: () => select(item),
                        )
                      : ListTile(
                          dense: true,
                          minLeadingWidth: 20,
                          horizontalTitleGap: 12,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          selected: widget.selected == item,
                          selectedTileColor: theme.colorScheme.primaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          leading: Icon(item.icon, size: 20),
                          title: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => select(item),
                        ),
                ),
              ),
            const Spacer(),
            const Divider(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!narrow) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: connected ? 'Connected' : 'Check connection',
                    child: Icon(
                      connected
                          ? Icons.check_circle_rounded
                          : Icons.cloud_off_outlined,
                      size: 16,
                      color: connected
                          ? (theme.brightness == Brightness.dark
                                ? Colors.tealAccent.shade100
                                : Colors.teal.shade700)
                          : theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Tooltip(
                      message: widget.username,
                      child: Text(
                        widget.username,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                IconButton(
                  onPressed: () => signOut(context),
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
