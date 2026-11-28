import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart' as db;
import '../network/connectivity_service.dart';

abstract interface class SyncRemoteGateway {
  FirebaseFirestore get firestore;
  FirebaseAuth get auth;
  User? get currentUser;

  Future<bool> pushQueueItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  });

  Future<void> pullLatestDeltas();
}

/// Thrown by [SyncEngine.syncNow] when some queued changes could not be pushed.
class SyncPartialFailure implements Exception {
  SyncPartialFailure(this.failedCount, this.firstError);

  final int failedCount;
  final Object firstError;

  @override
  String toString() =>
      'Could not upload $failedCount change(s): $firstError';
}

class SyncEngine {
  SyncEngine({
    required db.AppDatabase database,
    required SyncRemoteGateway remoteGateway,
    required ConnectivityService connectivity,
    this.maxRetries = 8,
  })  : _db = database,
        _remote = remoteGateway,
        _connectivity = connectivity;

  /// Items that failed this many times stay in the queue but are skipped, so
  /// one poisoned item can't block the rest forever. They remain visible in the
  /// sync queue sheet where the student can remove them.
  final int maxRetries;

  final db.AppDatabase _db;
  final SyncRemoteGateway _remote;
  final ConnectivityService _connectivity;

  bool _isSyncing = false;

  Future<void> syncNow() async {
    if (_isSyncing) return;
    if (_remote.currentUser == null) {
      debugPrint('SyncEngine: skipped because user is not signed in.');
      return;
    }
    if (!await _connectivity.isOnline()) {
      debugPrint('SyncEngine: skipped because the device is offline.');
      return;
    }

    _isSyncing = true;
    try {
      final pushError = await _pushPendingQueue();
      // Pull even if some pushes failed, so the catalog still refreshes.
      await _remote.pullLatestDeltas();
      if (pushError != null) throw pushError;
    } catch (e, st) {
      debugPrint('SyncEngine.syncNow failed: $e\n$st');
      rethrow;
    } finally {
      _isSyncing = false;
    }
  }

  Future<SyncPartialFailure?> _pushPendingQueue() async {
    final pending = await (_db.select(_db.syncQueueItems)
          ..orderBy([(t) => OrderingTerm.asc(t.queueId)]))
        .get();

    var failed = 0;
    Object? firstError;

    for (final item in pending) {
      if (item.retryCount >= maxRetries) continue;
      try {
        final pushed = await _remote.pushQueueItem(
          entityType: item.entityType,
          entityId: item.entityId,
          operation: item.operation,
          payloadJson: item.payloadJson,
        );
        if (pushed) {
          await (_db.delete(_db.syncQueueItems)
                ..where((t) => t.queueId.equals(item.queueId)))
              .go();
        } else {
          failed++;
          firstError ??= 'item ${item.entityType}/${item.entityId} was rejected';
          await _bumpRetry(item);
        }
      } catch (e) {
        debugPrint('SyncEngine: failed pushing queue item: $e');
        failed++;
        firstError ??= e;
        await _bumpRetry(item);
      }
    }

    if (failed == 0) return null;
    return SyncPartialFailure(failed, firstError!);
  }

  Future<void> _bumpRetry(db.SyncQueueItem item) {
    return (_db.update(_db.syncQueueItems)
          ..where((t) => t.queueId.equals(item.queueId)))
        .write(db.SyncQueueItemsCompanion(retryCount: Value(item.retryCount + 1)));
  }
}
