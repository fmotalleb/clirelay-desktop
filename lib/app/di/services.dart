import 'package:clock/clock.dart';
import 'package:get_it/get_it.dart';

import '../../core/storage/database.dart';
import '../../core/storage/vault.dart';
import '../../features/authentication/data/portal.dart';
import '../../features/api_keys/data/key_repository.dart';

Future<GetIt> services() async {
  final db = await Database.open();
  final portal = Portal(
    const Keyring(),
    clock,
    clearCache: (a) => db.clear(owner(a)),
  );
  return GetIt.asNewInstance()
    ..registerSingleton<Clock>(clock)
    ..registerSingleton(db)
    ..registerSingleton(portal)
    ..registerSingleton<KeyRepository>(LiveKeys(portal, clock));
}
