import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/services.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(Companion(services: services()));
}
