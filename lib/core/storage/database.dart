import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/authentication/domain/auth.dart';
import '../network/relay.dart';
import '../errors/failure.dart';
part 'database.g.dart';

String owner(Account account) => sha256
    .convert(utf8.encode(jsonEncode([account.base, account.id])))
    .toString();

class Documents extends Table {
  TextColumn get scope => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {scope, name};
}

@DriftDatabase(tables: [Documents])
class Database extends _$Database {
  Database(super.executor);
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) async {
      await customStatement('PRAGMA secure_delete = ON');
    },
  );
  static Future<Database> open() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    if (Platform.isLinux &&
        (await Process.run('/usr/bin/chmod', ['700', dir.path])).exitCode !=
            0) {
      throw const Failure(Problem.permission);
    }
    return Database(
      NativeDatabase.createInBackground(
        File(p.join(dir.path, 'companion.sqlite')),
      ),
    );
  }

  Future<Json?> read(String scope, String name) async {
    final row =
        await (select(documents)
              ..where((t) => t.scope.equals(scope) & t.name.equals(name)))
            .getSingleOrNull();
    return row == null ? null : object(jsonDecode(row.payload));
  }

  Future<void> put(String scope, String name, Json value) async {
    await into(documents).insertOnConflictUpdate(
      Document(scope: scope, name: name, payload: jsonEncode(value)),
    );
  }

  Future<void> clear(String scope, [String? name]) async {
    await (delete(documents)..where(
          (t) =>
              t.scope.equals(scope) &
              (name == null ? const Constant(true) : t.name.equals(name)),
        ))
        .go();
  }
}
