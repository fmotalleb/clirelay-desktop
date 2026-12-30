import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

String stamp(DateTime? date) =>
    date == null ? '—' : DateFormat('MMM d, HH:mm:ss').format(date.toLocal());
String countdown(DateTime end, DateTime now) {
  final d = end.difference(now);
  if (d.isNegative) {
    return 'due';
  }
  if (d.inDays > 0) {
    return '${d.inDays}d ${d.inHours % 24}h';
  }
  if (d.inHours > 0) {
    return '${d.inHours}h ${d.inMinutes % 60}m';
  }
  return '${d.inMinutes}m ${d.inSeconds % 60}s';
}

class Panel extends StatelessWidget {
  const Panel(this.children, {super.key, this.title});
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          if (title != null)
            Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ...children,
        ],
      ),
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.warning = true});
  final String message;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          warning ? Icons.warning_amber_rounded : Icons.info_outline,
          size: 20,
          color: warning
              ? (colors.brightness == Brightness.dark
                    ? Colors.amber
                    : Colors.orange.shade900)
              : colors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ],
    );
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String text, {
  String action = 'Continue',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
void toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));
