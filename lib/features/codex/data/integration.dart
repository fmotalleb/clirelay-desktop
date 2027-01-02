import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';

import 'package:path/path.dart' as p;

import '../../../core/network/relay.dart';
import '../../../core/storage/vault.dart';
import '../../../core/storage/database.dart';
import '../domain/catalog.dart';
import '../domain/config.dart';
import '../../api_keys/data/key_repository.dart';
import 'environment.dart';

Directory codexDirectory() {
  final env = Platform.environment;
  final home = env['CODEX_HOME'];
  return Directory(
    home != null && home.isNotEmpty
        ? home
        : p.join(env[Platform.isWindows ? 'USERPROFILE' : 'HOME']!, '.codex'),
  );
}

class CodexStatus {
  const CodexStatus(
    this.path, {
    this.managed,
    this.backup,
    this.provider,
    this.model,
    this.overrides = const {},
    this.freeProvider = 'clirelay',
    this.freeProfile = 'clirelay',
    this.reusableProviderBase,
  });
  final String path;
  final Choice? managed;
  final String? backup, provider, model;
  final Set<String> overrides;
  final String freeProvider, freeProfile;
  final String? reusableProviderBase;
  String suggestedProvider(String base) =>
      managed?.provider ??
      (reusableProviderBase == base ? 'clirelay' : freeProvider);
  bool get canReset => managed != null || overrides.isNotEmpty;
}

String _freeName(Json? entries) {
  var name = 'clirelay';
  for (var n = 2; entries?.containsKey(name) == true; n++) {
    name = 'clirelay-$n';
  }
  return name;
}

typedef Preview = ({
  String text,
  String before,
  String variable,
  CodexChange change,
  String? installation,
  String stamp,
});

abstract interface class Integration {
  Future<CodexStatus> inspect();
  Future<Preview> preview(CodexChange change);
  Future<void> apply(Preview preview);
}

class CodexFiles implements Integration {
  CodexFiles(
    this.home,
    this.db,
    this.keys,
    this.env,
    this.vault, {
    this.time = const Clock(),
  });
  final Clock time;
  final Directory home;
  final Database db;
  final KeyRepository keys;
  final Environment env;
  final Vault vault;
  File get config => File(p.join(home.path, 'config.toml'));
  String get slot => 'codex.${digest(config.absolute.path)}';
  Future<Json?> get metadata => db.read('codex', slot);
  Future<Patch> _patch(Json meta) async {
    final data = await content(
      File(p.join(home.path, '.clirelay-${meta['backup']}.json')),
    );
    if (digest(data) != meta['patch']) {
      throw conflict;
    }
    return Patch.read(object(jsonDecode(data)));
  }

  @override
  Future<CodexStatus> inspect() async {
    final meta = await metadata;
    final text = await content(config);
    final parsed = parseConfig(text);
    if (meta == null) {
      if (text.contains(Patch.marker)) throw conflict;
      final providers = parsed['model_providers'] as Json?;
      return CodexStatus(
        config.path,
        provider: parsed['model_provider'] as String?,
        model: parsed['model'] as String?,
        overrides: parsed.keys.where(routingKeys.contains).toSet(),
        freeProvider: _freeName(providers),
        freeProfile: _freeName(parsed['profiles'] as Json?),
        reusableProviderBase: reusableBase(providers?['clirelay']),
      );
    }
    final patch = await _patch(meta);
    patch.undo(text);
    // Read the original identifiers from the verified sidecar, including
    // installations created before repeat setup was available.
    final tables = parseConfig('${patch.reusedProvider ?? ''}${patch.tables}');
    final providers = object(tables['model_providers']);
    final provider = providers.keys.single;
    final endpoint = providers[provider]['base_url'] as String;
    return CodexStatus(
      config.path,
      backup: 'config.toml.${meta['backup']}.bak',
      managed: (
        base: endpoint.substring(0, endpoint.length - '/v1/'.length),
        provider: provider,
        profile: tables['profiles'] == null
            ? _freeName(parsed['profiles'] as Json?)
            : object(tables['profiles']).keys.single,
        id: meta['id'] as String,
        model: meta['model'] as String,
        mode: Mode.values.byName(meta['mode']),
        exposure: Exposure.values.byName(meta['scope']),
      ),
    );
  }

  Future<
    ({
      String next,
      Patch? patch,
      String? prior,
      Exposure scope,
      Json? meta,
      String summary,
    })
  >
  _plan(String current, CodexChange change, {String? catalog}) async {
    final meta = await metadata;
    final choice = change is Configure ? change.choice : null;
    if (change == Restore.previous && meta == null) throw conflict;
    final scope = meta == null
        ? choice?.exposure ?? Exposure.external
        : Exposure.values.byName(meta['scope']);
    if (choice != null && scope != choice.exposure) throw conflict;
    final original = meta == null
        ? current
        : (await _patch(meta)).undo(current);
    final prior = scope == Exposure.external ? null : await env.read(scope);
    if (meta != null && digest(prior) != meta['variable']) throw conflict;

    Patch? patch;
    final String next, summary;
    switch (change) {
      case Configure(:final choice):
        patch = Patch.plan(original, choice, catalog: catalog);
        next = patch.apply(original);
        summary = [
          'API key ID · ${choice.id}',
          if (patch.reusedProvider != null)
            'Reuse existing provider ${choice.provider} at ${choice.base}/v1/ without changing its settings.',
          if (patch.lines.isNotEmpty)
            'Replace existing root settings: ${patch.lines.keys.join(', ')}',
          '${patch.root}${patch.tables}',
        ].join('\n');
      case Restore.previous:
        next = original;
        summary = 'Remove the Companion integration and restore the settings from before setup.';
      case Restore.defaults:
        next = restoreDefaults(original);
        final removed = parseConfig(original).keys.where(routingKeys.contains);
        summary =
            '${meta == null ? '' : 'Remove the Companion integration.\n'}'
            '${removed.isEmpty ? '' : 'Clear root overrides: ${removed.join(', ')}.\n'}'
            'Use Codex built-in defaults. Keep other providers, named profiles, projects and sign-in data.';
    }
    return (
      next: next,
      patch: patch,
      prior: prior,
      scope: scope,
      meta: meta,
      summary: summary,
    );
  }

  @override
  Future<Preview> preview(CodexChange change) async {
    final stamp = time.now().microsecondsSinceEpoch.toString();
    File? catalog;
    String models = '';
    if (change case Configure(:final choice)) {
      final verified = await keys.verify(choice.id, choice.model);
      models =
          '\nCodex model list · ${verified.models.length} models from this API key.';
      catalog = _catalog(stamp);
    }
    final current = await content(config);
    final info = await _plan(current, change, catalog: catalog?.path);
    final variable = switch (change) {
      Configure() when info.scope == Exposure.external =>
        'Set CLIRELAY_API_KEY yourself before starting Codex.',
      Configure() =>
        '${info.scope.name} environment · ${info.prior == null ? 'set' : 'replace existing'} CLIRELAY_API_KEY (masked). '
            'This affects every provider using that variable.',
      Restore() when info.scope == Exposure.external =>
        'Leave environment variables unchanged.',
      Restore() =>
        'Restore CLIRELAY_API_KEY in the ${info.scope.name} environment to its state before setup.',
    };
    return (
      text:
          '${info.summary}$models\n$variable\nA private backup will be saved in ${home.path}.',
      before: digest(current),
      variable: digest(info.prior),
      change: change,
      installation: info.meta?['backup'] as String?,
      stamp: stamp,
    );
  }

  // Keep generation-specific catalogs so config backups remain usable.
  File _catalog(String stamp) =>
      File(p.join(home.absolute.path, '.clirelay-$stamp.models.json'));

  @override
  Future<void> apply(Preview preview) async {
    final change = preview.change;
    final c = change is Configure ? change.choice : null;
    final verified = c == null ? null : await keys.verify(c.id, c.model);
    final stamp = c == null
        ? time.now().microsecondsSinceEpoch.toString()
        : preview.stamp;
    final catalog = c == null ? null : _catalog(stamp);
    final current = await content(config);
    if (digest(current) != preview.before) throw conflict;
    final info = await _plan(current, change, catalog: catalog?.path);
    if (digest(info.prior) != preview.variable ||
        info.meta?['backup'] != preview.installation) {
      throw conflict;
    }
    final next = info.next;
    if (change == Restore.defaults && info.meta == null && current == next) {
      return;
    }
    await atomic(File('${config.path}.$stamp.bak'), current);
    final patchText = jsonEncode(info.patch);
    if (c != null) {
      await atomic(File(p.join(home.path, '.clirelay-$stamp.json')), patchText);
      await atomic(catalog!, modelCatalog(verified!.models), expected: '');
    }
    final external = info.scope == Exposure.external;
    String? value = external ? null : verified?.secret;
    if (!external) {
      if (c == null) {
        final saved = await vault.read(slot);
        if (saved == null) {
          throw conflict;
        }
        value = object(jsonDecode(saved))['previous'];
      } else if (info.meta == null) {
        await vault.save(slot, jsonEncode({'previous': info.prior}));
      }
    }
    if (!external) await env.write(info.scope, info.prior, value);
    var written = false;
    try {
      await atomic(config, next, expected: current);
      written = true;
      if (c == null) {
        if (info.meta != null) await db.clear('codex', slot);
      } else {
        await db.put('codex', slot, {
          'scope': c.exposure.name,
          'mode': c.mode.name,
          'id': c.id,
          'model': c.model,
          'patch': digest(patchText),
          'backup': stamp,
          'variable': digest(value),
        });
      }
    } catch (_) {
      if (written) {
        await atomic(config, current, expected: next);
      }
      if (!external) await env.write(info.scope, value, info.prior);
      rethrow;
    }
    if (c == null && !external) {
      await vault.save(slot, null);
    }
  }
}
