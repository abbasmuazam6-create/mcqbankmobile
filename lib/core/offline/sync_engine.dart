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

class SyncEngine {
  SyncEngine({
    required db.AppDatabase database,
    required SyncRemoteGateway remoteGateway,
    required ConnectivityService connectivity,
  })  : _db = database,
        _remote = remoteGateway,
        _connectivity = connectivity;

  final db.AppDatabase _db;
  final SyncRemoteGateway _remote;
  // Kept for future connectivity gating; check ConnectivityService's exact API.
  // ignore: unused_field
  final ConnectivityService _connectivity;

  bool _isSyncing = false;

  Future<void> syncNow() async {
    if (_isSyncing) return;
    if (_remote.currentUser == null) {
      debugPrint('SyncEngine: skipped because user is not signed in.');
      return;
    }

    _isSyncing = true;
    try {
      await _pushPendingQueue();
      await _remote.pullLatestDeltas();
    } catch (e, st) {
      debugPrint('SyncEngine.syncNow failed: $e\n$st');
      rethrow;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _pushPendingQueue() async {
    final pending = await _db.select(_db.syncQueueItems).get();
    for (final item in pending) {
      try {
        final pushed = await _remote.pushQueueItem(
          entityType: item.entityType,
          entityId: item.entityId,
          operation: item.operation,
          payloadJson: item.payloadJson,
        );
        if (pushed) {
          await _db.delete(_db.syncQueueItems).delete(item);
        }
      } catch (e) {
        debugPrint('SyncEngine: failed pushing queue item: $e');
      }
    }
  }
}