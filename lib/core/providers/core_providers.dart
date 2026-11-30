import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/database_connection.dart';
import '../network/connectivity_service.dart';
import '../offline/firestore_sync_gateway.dart';
import '../web/web_progress_service.dart';
import '../offline/sync_engine.dart';
import '../offline/sync_queue.dart';
import 'package:flutter/material.dart';

/// Defaults to light mode and supports toggling between light and dark mode.
final dashboardThemeModeProvider = StateProvider<ThemeMode>(
      (ref) => ThemeMode.light,
);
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

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Uid of the signed-in Firebase user, or '' when signed out.
/// Always read live from FirebaseAuth so sync never runs against a stale user.
final currentUserIdProvider = Provider<String>((ref) {
  return ref.watch(firebaseAuthProvider).currentUser?.uid ?? '';
});

final syncRemoteGatewayProvider = Provider<SyncRemoteGateway>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return FirestoreSyncGateway(
    firestore: ref.watch(firebaseFirestoreProvider),
    database: ref.watch(appDatabaseProvider),
    auth: auth,
    // Read at call time (not provider-build time) so it follows sign-in/out.
    currentUserId: () => auth.currentUser?.uid ?? '',
  );
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    database: ref.watch(appDatabaseProvider),
    remoteGateway: ref.watch(syncRemoteGatewayProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

final webProgressServiceProvider = Provider<WebProgressService>((ref) {
  return WebProgressService(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
  );
});
