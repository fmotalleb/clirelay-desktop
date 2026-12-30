import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clirelay_companion/core/widgets/components.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';

import '../../../core/storage/database.dart';
import '../../../core/network/relay.dart';

typedef Entry = ({String category, String message, bool warning});

class ActivityBloc extends Bloc<Entry, List<Json>> {
  ActivityBloc(Database db, Clock clock) : super(const []) {
    on<Entry>((event, emit) async {
      final previous = state.isEmpty
          ? records((await db.read('app', 'activity'))?['events'] ?? [])
          : state;
      final items = event.category.isEmpty
          ? <Json>[]
          : <Json>[
              {
                'at': clock.now().toIso8601String(),
                'category': event.category,
                'message': event.message,
                'severity': event.warning ? 'Warning' : 'Info',
              },
              ...previous,
            ].take(300).toList();
      await db.put('app', 'activity', {'events': items});
      emit(List.unmodifiable(items));
    }, transformer: sequential());
  }
  void log(String category, String message, {bool warning = false}) =>
      add((category: category, message: message, warning: warning));
}

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  String category = 'All categories', severity = 'All levels';
  DateTime? date;
  @override
  Widget build(BuildContext context) {
    final activity = context.watch<ActivityBloc>();
    final visible = activity.state.where(
      (item) =>
          (category == 'All categories' || category == item['category']) &&
          (severity == 'All levels' || severity == item['severity']) &&
          (date == null ||
              DateUtils.isSameDay(date, DateTime.parse(item['at']).toLocal())),
    );
    Widget menu(String value, List<String> choices, ValueChanged<String> set) =>
        DropdownButton<String>(
          value: value,
          items: choices
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (s) => setState(() => set(s!)),
        );
    return Panel([
      Wrap(
        spacing: 16,
        children: [
          menu(category, [
            'All categories',
            'Account',
            'Quota',
            'Monitoring',
            'Keys',
            'Notifications',
            'Codex',
            'Updates',
          ], (s) => category = s),
          menu(severity, [
            'All levels',
            'Info',
            'Warning',
          ], (s) => severity = s),
          TextButton(
            onPressed: () async {
              final day = await showDatePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (mounted) {
                setState(() => date = day);
              }
            },
            child: Text(
              date == null ? 'Filter by date' : stamp(date).split(',').first,
            ),
          ),
          if (date != null)
            IconButton(
              onPressed: () => setState(() => date = null),
              icon: const Icon(Icons.clear),
            ),
          TextButton(
            onPressed: () async {
              if (await confirm(
                context,
                'Clear activity?',
                'Remove all activity on this device?',
              )) {
                activity.log('', '');
              }
            },
            child: const Text('Clear history'),
          ),
        ],
      ),
      if (visible.isEmpty) const Text('No matching activity'),
      for (final item in visible)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            item['severity'] == 'Warning'
                ? Icons.warning_amber
                : Icons.check_circle_outline,
          ),
          title: Text(item['message']),
          subtitle: Text(
            '${item['category']}   ·   ${stamp(DateTime.parse(item['at']))}',
          ),
        ),
    ]);
  }
}
