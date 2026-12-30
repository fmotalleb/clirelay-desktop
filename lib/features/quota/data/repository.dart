import 'dart:async';

import 'package:clock/clock.dart';

import '../../../core/storage/database.dart';
import '../../../core/errors/failure.dart';
import '../../authentication/data/portal.dart';
import '../../authentication/domain/auth.dart';
import '../domain/quotas.dart';
import '../domain/quota.dart';
import 'normalize.dart';

class LiveQuotas implements Quotas {
  LiveQuotas(this.portal, this.db, this.account, this.clock);
  final Account account;
  final Portal portal;
  final Database db;
  final Clock clock;
  @override
  Future<Snapshot?> cached() async {
    final data = await db.read(owner(account), 'quota');
    return data == null ? null : Snapshot.fromJson(data);
  }

  @override
  Future<Snapshot> fetch() async {
    final (
      summary,
      me,
      keys,
    ) = await (portal.summary(), portal.me(), portal.keys()).wait.catchError((
      Object error,
    ) {
      if (error is ParallelWaitError) {
        final errors = error.errors;
        throw (errors.$1 ?? errors.$2 ?? errors.$3).error as Object;
      }
      throw error;
    });
    final snapshot = normalizeQuota(summary, me, keys, clock.now());
    if (portal.current != account) {
      throw const Failure(Problem.cancelled);
    }
    await db.put(owner(account), 'quota', snapshot.toJson());
    return snapshot;
  }
}
