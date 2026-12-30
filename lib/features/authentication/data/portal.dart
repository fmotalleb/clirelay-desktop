import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';

import '../../../core/network/relay.dart';
import '../../../core/storage/vault.dart';
import '../../../core/errors/failure.dart';
import '../domain/auth.dart';
import 'session.dart';

class Portal implements Auth {
  Portal(this.vault, this.clock, {this.clearCache});
  final Vault vault;
  final Clock clock;
  final Future<void> Function(Account)? clearCache;
  final _failures = StreamController<Failure>.broadcast();
  @override
  Stream<Failure> get failures => _failures.stream;
  Relay? _client;
  Session? _session;
  Future<Session>? _rotation;
  Timer? _advance;
  void _schedule(Relay client, Session s) {
    _advance?.cancel();
    final delay =
        s.expiresAt.difference(clock.now()) - const Duration(seconds: 30);
    if (delay <= Duration.zero) {
      return;
    }
    _advance = Timer(delay, () async {
      try {
        await _refresh(client, s);
      } on Failure catch (e) {
        if (_client == client &&
            (e.signedOut || e.problem == Problem.credentials)) {
          _failures.add(e);
        }
        // Transient failures are retried on the next portal request.
      }
    });
  }

  Future<void> _writes = Future.value();
  Account? current;
  static const _slot = 'clirelay.session';
  Future<void> _write(String? value) {
    final operation = _writes.then((_) => vault.save(_slot, value));
    _writes = operation.catchError((Object _) {});
    return operation;
  }

  void _check(Relay client) {
    if (client != _client) {
      throw const Failure(Problem.cancelled);
    }
  }

  Future<Account> _activate(
    Relay client,
    String base,
    Session s,
    bool remember, {
    bool save = true,
  }) async {
    _check(client);
    if (!s.refreshExpiresAt.isAfter(clock.now())) {
      throw const Failure(Problem.expired);
    }
    if (remember && save) {
      await _write(jsonEncode({'base': base, 'session': s}));
    }
    _check(client);
    _session = s;
    _schedule(client, s);
    return current = (
      base: base,
      id: s.user['id'] as String,
      username: s.user['username'] as String,
      persistent: remember,
    );
  }

  @override
  Future<Account?> restore() async {
    final raw = await vault.read(_slot);
    if (raw == null) {
      return null;
    }
    try {
      final data = object(jsonDecode(raw));
      return await _activate(
        _client = Relay(clock),
        normalize(data['base']),
        Session.fromJson(object(data['session'])),
        true,
        save: false,
      );
    } catch (e) {
      await _write(null);
      throw Failure.from(e);
    }
  }

  @override
  Future<Account> login(
    String base,
    String user,
    String password,
    bool remember,
  ) async {
    base = normalize(base);
    _advance?.cancel();
    _client?.close();
    _session = null;
    current = null;
    _rotation = null;
    final client = _client = Relay(clock);
    final s = Session.fromJson(
      await client.request(
        '$base/v0/portal/auth/login',
        body: {'username': user, 'password': password},
      ),
    );
    return _activate(client, base, s, remember);
  }

  @override
  Future<void> logout() async {
    final old = current;
    _advance?.cancel();
    _client?.close();
    _client = null;
    current = null;
    _session = null;
    _rotation = null;
    await Future.wait([
      if (old?.persistent != false) _write(null),
      if (old != null && clearCache != null) clearCache!(old),
    ]);
  }

  Future<Session> _refresh(Relay client, Session previous) async {
    _check(client);
    if (_session != previous) {
      return _session!;
    }
    return _rotation ??= _rotate(client, previous).whenComplete(() {
      if (_client == client) {
        _rotation = null;
      }
    });
  }

  Future<Session> _rotate(Relay client, Session previous) async {
    final account = current!;
    if (!previous.refreshExpiresAt.isAfter(clock.now())) {
      throw const Failure(Problem.expired);
    }
    final data = await client.request(
      '${account.base}/v0/portal/auth/refresh',
      body: {'refresh_token': previous.refreshToken},
    );
    final s = Session.fromJson(data);
    if (s.user['id'] != account.id) {
      throw const Failure(Problem.revoked);
    }
    await _activate(client, account.base, s, account.persistent);
    return s;
  }

  Future<Json> _request(String path, {Json? body}) async {
    final client = _client;
    var session = _session;
    if (client == null || session == null) {
      throw const Failure(Problem.expired);
    }
    final url = '${current!.base}$path';
    Future<Json> send(Session s) =>
        client.request(url, bearer: s.accessToken, body: body);
    try {
      if (!session.expiresAt.isAfter(
        clock.now().add(const Duration(seconds: 30)),
      )) {
        session = await _refresh(client, session);
      }
      Json result;
      try {
        result = await send(session);
      } on Failure catch (e) {
        if (e.problem != Problem.expired) {
          rethrow;
        }
        result = await send(await _refresh(client, session));
      }
      _check(client);
      if (path.endsWith('/me')) {
        final user = object(result['user']);
        if (identifier(user['id']) != current!.id) {
          throw const Failure(Problem.revoked);
        }
        if (user['must_change_password'] == true) {
          throw const Failure(Problem.password);
        }
      }
      return result;
    } on Failure catch (e) {
      if (client == _client &&
          (e.signedOut || e.problem == Problem.credentials)) {
        _failures.add(e);
      }
      rethrow;
    }
  }

  Future<Json> me() async =>
      object((await _request('/v0/portal/auth/me'))['user']);
  Future<List<Json>> keys() async =>
      records((await _request('/v0/portal/api-keys'))['items']);
  Future<Json> summary() =>
      _request('/v0/management/public/usage/summary', body: {});
  Future<String> secret(String id) async {
    final data = await _request(
      '/v0/portal/api-keys/${Uri.encodeComponent(identifier(id))}/secret',
    );
    if (data['id'] != id) {
      throw const Failure(Problem.key);
    }
    return token(data['key']);
  }

  Future<List<Json>> models(String key) async {
    final client = _client;
    if (client == null) {
      throw const Failure(Problem.expired);
    }
    final data = await client.request(
      '${current!.base}/v1/models',
      bearer: token(key),
      gateway: true,
    );
    _check(client);
    return records(data['data']);
  }
}
