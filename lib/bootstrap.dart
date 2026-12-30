import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/services.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    runApp(Companion(services: await services()));
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Unable to open local storage. Check your home directory permissions and restart.',
            ),
          ),
        ),
      ),
    );
  }
}
