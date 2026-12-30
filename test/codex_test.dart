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

class UntouchedEnvironment extends Mock implements Environment {}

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
    final bloc = CodexBloc(service)..add(const Prepare(Configure(choice)));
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
    final restore = await service.preview(Restore.previous);
    const edit = '[extra]\nx = 1\n';
    await service.config.writeAsString(edit, mode: FileMode.append);
    await expectLater(service.apply(restore), throwsA(conflict));
    await service.apply(await service.preview(Restore.previous));
    expect(await service.config.readAsString(), old + edit);
    expect(env.current, 'before');
    await bloc.close();
  });

  test('reset edits only root assignments and retains inline comments', () {
    const preamble =
        '# example\r\nnotes = """'
        '\r\nmodel = "inside a string"\r\n"""\r\n';
    const profiles =
        '[profiles.work]\r\nmodel = "team"\r\n'
        '[model_providers.work]\r\nname = "Work"\r\n';
    expect(
      restoreDefaults(
        '$preamble  "model" = "x#y" # keep this\r\n'
        'model_provider = "work"\r\nprofile = "work"\r\n'
        'openai_base_url = "https://other"\r\n$profiles',
      ),
      '$preamble# keep this\r\n$profiles',
    );
    expect(restoreDefaults('model = "x"'), '');
    expect(() => restoreDefaults('model = 42'), throwsA(conflict));
    expect(
      () => restoreDefaults('# CLIRelay Companion begin\n'),
      throwsA(conflict),
    );
  });

  test('unmanaged reset requires no credentials, backs up and rejects stale previews', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final db = Database(NativeDatabase.memory());
    addTearDown(db.close);
    final keys = Keys();
    final env = UntouchedEnvironment();
    final vault = MemoryVault()..value = 'unrelated';
    final service = CodexFiles(dir, db, keys, env, vault);
    expect((await service.inspect()).canReset, isFalse);
    await service.apply(await service.preview(Restore.defaults));
    expect(dir.listSync(), isEmpty);
    await service.config.writeAsString(old);
    expect((await service.inspect()).overrides, {'model'});
    await expectLater(service.preview(Restore.previous), throwsA(conflict));
    final preview = await service.preview(Restore.defaults);
    expect(preview.text, contains('Clear root overrides: model'));
    expect(await service.config.readAsString(), old);
    const changed = '$old# edit\n';
    await service.config.writeAsString(changed);
    await expectLater(service.apply(preview), throwsA(conflict));
    await service.apply(await service.preview(Restore.defaults));
    expect(
      await service.config.readAsString(),
      '# custom\n# note\n[projects.foo]\ntrusted = true\n# edit\n',
    );
    final backup =
        dir.listSync().singleWhere((f) => f.path.endsWith('.bak')) as File;
    expect(await backup.readAsString(), changed);
    expect((await service.inspect()).canReset, isFalse);
    verifyZeroInteractions(keys);
    verifyZeroInteractions(env);
    expect(vault.value, 'unrelated');
  });

  for (final restore in Restore.values) {
    test(
      'repeat setup preserves original config and environment for ${restore.name}',
      () async {
        final dir = await Directory.systemTemp.createTemp();
        addTearDown(() => dir.delete(recursive: true));
        final db = Database(NativeDatabase.memory());
        addTearDown(db.close);
        final keys = Keys();
        when(() => keys.verify('id', 'new')).thenAnswer((_) async => 'private');
        when(() => keys.verify('other', 'fast'))
            .thenAnswer((_) async => 'replacement');
        final env = Variables();
        final vault = MemoryVault();
        final service = CodexFiles(dir, db, keys, env, vault);
        await service.config.writeAsString(old);
        await service.apply(await service.preview(const Configure(choice)));
        expect((await service.inspect()).managed, choice);
        const edit = '[extra]\nx = 1\n';
        await service.config.writeAsString(edit, mode: FileMode.append);
        const second = (
          base: 'https://test/sub',
          id: 'other',
          model: 'fast',
          mode: Mode.cli,
          profile: 'work',
          provider: 'custom',
          exposure: Exposure.user,
        );
        final update = await service.preview(const Configure(second));
        expect(update.text, contains('API key ID · other'));
        expect(update.text, isNot(contains('replacement')));
        await service.apply(update);
        expect((await service.inspect()).managed, second);
        expect(env.current, 'replacement');
        final current = await service.config.readAsString();
        expect(current, contains('[profiles.work]'));
        expect(current, isNot(contains('[profiles.test]')));
        clearInteractions(keys);
        final reset = await service.preview(restore);
        env.current = 'changed';
        await expectLater(service.apply(reset), throwsA(conflict));
        expect(await service.config.readAsString(), current);
        env.current = 'replacement';
        await service.apply(reset);
        expect(
          await service.config.readAsString(),
          restore == Restore.previous
              ? old + edit
              : '# custom\n# note\n[projects.foo]\ntrusted = true\n$edit',
        );
        expect(env.current, 'before');
        expect(vault.value, isNull);
        expect(await service.metadata, isNull);
        verifyZeroInteractions(keys);
      },
    );
  }
}
