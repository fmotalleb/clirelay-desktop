import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:drift/native.dart';
import 'package:clirelay_companion/core/storage/database.dart';
import 'package:clirelay_companion/features/codex/domain/config.dart';
import 'package:clirelay_companion/features/codex/data/environment.dart';
import 'package:clirelay_companion/features/codex/data/integration.dart';
import 'package:clirelay_companion/features/codex/presentation/codex_bloc.dart';
import 'package:clirelay_companion/features/api_keys/data/key_repository.dart';

import 'auth_test.dart' show MemoryVault;

class Keys extends Mock implements KeyRepository {}

class Variables implements Environment {
  String? current = 'before';
  @override
  Future<String?> read(Exposure scope) async => current;
  @override
  Future<void> write(Exposure scope, String? previous, String? next) async {
    expect(scope, Exposure.user);
    expect(previous, current);
    current = next;
  }
}

void main() {
  const choice = (
    base: 'https://test/sub',
    id: 'id',
    model: 'new',
    mode: Mode.both,
    profile: 'test',
    provider: 'clirelay',
    exposure: Exposure.user,
  );
  const old =
      '# custom\nmodel = "old" # note\n[projects.foo]\ntrusted = true\n';
  test('TOML conflict detection and restoration', () {
    final patch = Patch.plan(old, choice);
    final edited = patch.apply(old);
    expect(parseConfig(edited)['profiles']['test']['model'], 'new');
    expect(patch.undo(edited), old);
    expect(
      () => patch.undo(edited.replaceFirst('new', 'tampered')),
      throwsA(conflict),
    );
    expect(
      () => Patch.plan('[model_providers.clirelay]\n', choice),
      throwsA(conflict),
    );
  });
  test('apply only previewed changes, private backup, restore alongside unrelated edit', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final db = Database(NativeDatabase.memory());
    addTearDown(db.close);
    final keys = Keys();
    when(() => keys.verify('id', 'new')).thenAnswer((_) async => 'private');
    final env = Variables();
    final service = CodexFiles(dir, db, keys, env, MemoryVault());
    await service.config.writeAsString(old);
    final bloc = CodexBloc(service)..add(const Prepare(choice));
    final preview = (await bloc.stream.firstWhere((s) => s.preview != null))
        .preview!;
    expect(preview.text, isNot(contains('private"')));
    bloc.add(Apply(preview));
    final result = await bloc.stream.firstWhere(
      (s) => s.result != null || s.error != null,
    );
    expect(result.error, isNull);
    expect(env.current, 'private');
    expect(await service.config.readAsString(), isNot(contains('private')));
    expect(
      await (dir.listSync().singleWhere((f) => f.path.endsWith('.bak')) as File)
          .readAsString(),
      old,
    );
    final restore = await service.preview(null);
    const edit = '[extra]\nx = 1\n';
    await service.config.writeAsString(edit, mode: FileMode.append);
    await expectLater(service.apply(restore), throwsA(conflict));
    await service.apply(await service.preview(null));
    expect(await service.config.readAsString(), old + edit);
    expect(env.current, 'before');
    await bloc.close();
  });
}
