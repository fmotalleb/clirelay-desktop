import 'package:clock/clock.dart';
import 'package:get_it/get_it.dart';

GetIt services() => GetIt.asNewInstance()..registerSingleton<Clock>(clock);
