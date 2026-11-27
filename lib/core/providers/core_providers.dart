import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/database_connection.dart';
import '../network/connectivity_service.dart';
import '../offline/firestore_sync_gateway.dart';
import '../offline/sync_engine.dart';
import '../offline/sync_queue.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SyncRemoteGateway {
  SyncRemoteGateway({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirebaseFirestore get firestore => _firestore;
  FirebaseAuth get auth => _auth;
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = openAppDatabase();
  ref.onDispose(db.close);
  return db;
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final syncQueueProvider = Provider<SyncQueue>((ref) {
  return SyncQueue(ref.watch(appDatabaseProvider));
});

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Replace with your authenticated user ID provider once auth is wired.
final currentUserIdProvider = Provider<String>((ref) => '');

final syncRemoteGatewayProvider = Provider<SyncRemoteGateway>((ref) {
  return FirestoreSyncGateway(
    firestore: ref.watch(firebaseFirestoreProvider),
    database: ref.watch(appDatabaseProvider),
    currentUserId: () => ref.read(currentUserIdProvider),
  );
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    database: ref.watch(appDatabaseProvider),
    firestore: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
    connectivity: ref.watch(connectivityServiceProvider),
  );
});