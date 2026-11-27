import 'package:drift/drift.dart';
import '../database/app_database.dart';

class SyncQueue {
  SyncQueue(this._db);

  final AppDatabase _db;

  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  }) {
    return _db.into(_db.syncQueueItems).insert(
      SyncQueueItemsCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payloadJson: payloadJson,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<SyncQueueItem>> pendingBatch({int limit = 25}) {
    return (_db.select(_db.syncQueueItems)
      ..orderBy([(t) => OrderingTerm.asc(t.queueId)])
      ..limit(limit))
        .get();
  }

  Future<void> remove(int queueId) {
    return (_db.delete(_db.syncQueueItems)..where((t) => t.queueId.equals(queueId))).go();
  }

  Future<void> incrementRetry(int queueId) async {
    final row = await (_db.select(_db.syncQueueItems)
      ..where((t) => t.queueId.equals(queueId)))
        .getSingleOrNull();
    if (row == null) return;

    await (_db.update(_db.syncQueueItems)..where((t) => t.queueId.equals(queueId))).write(
      SyncQueueItemsCompanion(retryCount: Value(row.retryCount + 1)),
    );
  }
}