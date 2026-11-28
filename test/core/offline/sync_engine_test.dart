import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:topperhubv1/core/database/app_database.dart';
import 'package:topperhubv1/core/network/connectivity_service.dart';
import 'package:topperhubv1/core/offline/sync_engine.dart';
import 'package:topperhubv1/core/offline/sync_queue.dart';

class _FakeUser implements User {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConnectivity implements ConnectivityService {
  _FakeConnectivity(this.online);
  final bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onConnectivityChanged => Stream.value(online);
}

class _FakeGateway implements SyncRemoteGateway {
  _FakeGateway({this.signedIn = true, this.failIds = const {}});

  final bool signedIn;
  final Set<String> failIds;
  final pushed = <String>[];
  var pulls = 0;

  @override
  User? get currentUser => signedIn ? _FakeUser() : null;

  @override
  FirebaseFirestore get firestore => throw UnimplementedError();

  @override
  FirebaseAuth get auth => throw UnimplementedError();

  @override
  Future<bool> pushQueueItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  }) async {
    if (failIds.contains(entityId)) throw StateError('boom $entityId');
    pushed.add('$entityType:$entityId');
    return true;
  }

  @override
  Future<void> pullLatestDeltas() async => pulls++;
}

void main() {
  late AppDatabase database;
  late SyncQueue queue;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    queue = SyncQueue(database);
  });

  tearDown(() => database.close());

  Future<void> enqueue(String id) => queue.enqueue(
        entityType: 'attempt',
        entityId: id,
        operation: 'upsert',
        payloadJson: '{}',
      );

  SyncEngine engine(_FakeGateway g, {bool online = true}) => SyncEngine(
        database: database,
        remoteGateway: g,
        connectivity: _FakeConnectivity(online),
        maxRetries: 2,
      );

  test('pushes queued items in order, clears them, then pulls', () async {
    await enqueue('a');
    await enqueue('b');
    final gateway = _FakeGateway();

    await engine(gateway).syncNow();

    expect(gateway.pushed, ['attempt:a', 'attempt:b']);
    expect(gateway.pulls, 1);
    expect(await database.select(database.syncQueueItems).get(), isEmpty);
  });

  test('does nothing when signed out', () async {
    await enqueue('a');
    final gateway = _FakeGateway(signedIn: false);

    await engine(gateway).syncNow();

    expect(gateway.pushed, isEmpty);
    expect(gateway.pulls, 0);
    expect(await database.select(database.syncQueueItems).get(), hasLength(1));
  });

  test('does nothing when offline', () async {
    await enqueue('a');
    final gateway = _FakeGateway();

    await engine(gateway, online: false).syncNow();

    expect(gateway.pulls, 0);
    expect(await database.select(database.syncQueueItems).get(), hasLength(1));
  });

  test('a failing item is kept, retried, reported, and does not block others',
      () async {
    await enqueue('bad');
    await enqueue('good');
    final gateway = _FakeGateway(failIds: {'bad'});

    await expectLater(
      engine(gateway).syncNow(),
      throwsA(isA<SyncPartialFailure>()),
    );

    expect(gateway.pushed, ['attempt:good']);
    expect(gateway.pulls, 1);
    final left = await database.select(database.syncQueueItems).get();
    expect(left.single.entityId, 'bad');
    expect(left.single.retryCount, 1);
  });

  test('items past maxRetries are skipped', () async {
    await enqueue('bad');
    final gateway = _FakeGateway(failIds: {'bad'});
    final e = engine(gateway);

    await expectLater(e.syncNow(), throwsA(isA<SyncPartialFailure>()));
    await expectLater(e.syncNow(), throwsA(isA<SyncPartialFailure>()));
    await e.syncNow(); // retryCount == maxRetries -> skipped, no throw

    final left = await database.select(database.syncQueueItems).get();
    expect(left.single.retryCount, 2);
  });
}
