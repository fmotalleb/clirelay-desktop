import 'package:clock/clock.dart';

import '../../../core/errors/failure.dart';
import '../../../core/network/relay.dart';
import '../../authentication/data/portal.dart';
import '../../quota/data/normalize.dart';

List<String> sortModels(List<Json> data) {
  final models = data
      .map(
        (m) => (
          id: identifier(m['id']),
          created: (m['created'] as num?)?.toInt() ?? 0,
        ),
      )
      .toList();
  List<BigInt> parts(String s) =>
      RegExp(r'\d+').allMatches(s).map((m) => BigInt.parse(m[0]!)).toList();
  models.sort((a, b) {
    if (a.created != b.created) {
      return b.created.compareTo(a.created);
    }
    final x = parts(a.id), y = parts(b.id);
    for (int i = 0; i < x.length && i < y.length; i++) {
      final result = y[i].compareTo(x[i]);
      if (result != 0) {
        return result;
      }
    }
    return x.length == y.length
        ? a.id.compareTo(b.id)
        : y.length.compareTo(x.length);
  });
  return models.map((m) => m.id).toSet().toList();
}

abstract interface class KeyRepository {
  Future<String> reveal(String id);
  Future<List<String>> models(String id);
  Future<({String secret, List<String> models})> verify(
    String id,
    String model,
  );
}

class LiveKeys implements KeyRepository {
  LiveKeys(this.api, this.clock);
  final Portal api;
  final Clock clock;
  @override
  Future<String> reveal(String id) async {
    if (!(await api.keys())
        .map(parseKey)
        .any((key) => key.id == id && key.active(clock.now()))) {
      throw const Failure(Problem.key);
    }
    return api.secret(id);
  }

  @override
  Future<List<String>> models(String id) async =>
      sortModels(await api.models(await reveal(id)));
  @override
  Future<({String secret, List<String> models})> verify(
    String id,
    String model,
  ) async {
    final secret = await reveal(id);
    final models = sortModels(await api.models(secret));
    if (!models.contains(model)) {
      throw const Failure(Problem.key);
    }
    return (secret: secret, models: models);
  }
}
