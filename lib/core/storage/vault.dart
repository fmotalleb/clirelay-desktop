import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../errors/failure.dart';

abstract interface class Vault {
  Future<String?> read(String key);
  Future<void> save(String key, String? value);
}

class Keyring implements Vault {
  const Keyring();
  static const _storage = FlutterSecureStorage();
  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      throw const Failure(Problem.storage);
    }
  }

  @override
  Future<void> save(String key, String? value) async {
    try {
      await _storage.write(key: key, value: value);
      if (await read(key) != value) {
        throw const Failure(Problem.storage);
      }
    } catch (_) {
      throw const Failure(Problem.storage);
    }
  }
}
