import 'quota.dart';

abstract interface class Quotas {
  Future<Snapshot?> cached();
  Future<Snapshot> fetch();
}
