import 'package:material_ui/material_ui.dart';

enum Destination {
  overview('Overview', Icons.space_dashboard_outlined),
  keys('API Keys', Icons.key_outlined),
  clients('Clients', Icons.apps_outlined),
  activity('Activity', Icons.history),
  settings('Settings', Icons.settings_outlined);

  const Destination(this.label, this.icon);
  final String label;
  final IconData icon;
  String get path => '/$name';
}
