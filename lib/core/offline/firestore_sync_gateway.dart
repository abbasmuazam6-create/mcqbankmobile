import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart' as db;
import 'sync_engine.dart';

class FirestoreSyncGateway implements SyncRemoteGateway {
  FirestoreSyncGateway({
    required FirebaseFirestore firestore,
    required db.AppDatabase database,
    required String Function() currentUserId,
    FirebaseAuth? auth,
  })  : _firestore = firestore,
        _db = database,
        _currentUserId = currentUserId,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final db.AppDatabase _db;
  final String Function() _currentUserId;
  final FirebaseAuth _auth;

  @override
  FirebaseFirestore get firestore => _firestore;

  @override
  FirebaseAuth get auth => _auth;

  @override
  User? get currentUser => _auth.currentUser;

  int _parseEpochMs(dynamic raw, {int fallback = 0}) {
    if (raw == null) return fallback;
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is Timestamp) return raw.millisecondsSinceEpoch;
    if (raw is DateTime) return raw.toUtc().millisecondsSinceEpoch;
    if (raw is String) {
      final asInt = int.tryParse(raw);
      if (asInt != null) return asInt;
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed.toUtc().millisecondsSinceEpoch;
    }
    return fallback;
  }

  Future<QuerySnapshot>> _querySince(
      String collectionName, {
        required int sinceMs,
        required bool useTimestampCursor,
      }) async {
    final col = _firestore.collection(collectionName);
    if (sinceMs <= 0) {
      return col.get();
    }
    try {
      final Object cursor = useTimestampCursor
          ? Timestamp.fromMillisecondsSinceEpoch(sinceMs)
          : sinceMs;
      return await col.where('updatedAt', isGreaterThan: cursor).get();
    } catch (e) {
      debugPrint(
        'FirestoreSyncGateway: delta query on $collectionName fell back to full fetch:$e',
      );
      return col.get();
    }
  }

  @override
  Future<bool> pushQueueItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  }) async {
    final uid = _currentUserId();
    if (uid.isEmpty) return false;

    final map = jsonDecode(payloadJson) as Map<String, dynamic>;
    final userDoc = _firestore.collection('users').doc(uid);

    switch (entityType) {
      case 'attempt':
        await _firestore
            .collection('attempts')
            .doc(entityId)
            .set({...map, 'uid': uid}, SetOptions(merge: true));
        await (_db.update(_db.attempts)..where((t) => t.id.equals(entityId)))
            .write(const db.AttemptsCompanion(isSynced: Value(true)));
        return true;

      case 'custom_mcq':
        if (operation == 'delete') {
          await userDoc.collection('custom_mcqs').doc(entityId).delete();
        } else {
          await userDoc
              .collection('custom_mcqs')
              .doc(entityId)
              .set(map, SetOptions(merge: true));
          await (_db.update(_db.customMcqs)..where((t) => t.id.equals(entityId)))
              .write(const db.CustomMcqsCompanion(isSynced: Value(true)));
        }
        return true;

      case 'study_block':
        if (operation == 'delete') {
          await userDoc.collection('study_blocks').doc(entityId).delete();
        } else {
          await userDoc
              .collection('study_blocks')
              .doc(entityId)
              .set(map, SetOptions(merge: true));
          await (_db.update(_db.studyBlocks)..where((t) => t.id.equals(entityId)))
              .write(const db.StudyBlocksCompanion(isSynced: Value(true)));
        }
        return true;

      case 'bookmark':
        await userDoc
            .collection('bookmarks')
            .doc(entityId)
            .set(map, SetOptions(merge: true));
        return true;

      default:
        return false;
    }
  }

  @override
  Future<void> pullLatestDeltas() async {
    if (_currentUserId().isEmpty) return;
    await _pullNodesDelta();
    await _pullQuestionsDelta();
    await _pullVideosDelta();
  }

  Future<void> _pullNodesDelta() async {
    final meta = await (_db.select(_db.syncMetadataEntries)
      ..where((t) => t.channel.equals('nodes_tree')))
        .getSingleOrNull();

    final sinceMs = meta?.lastSyncedAt?.toUtc().millisecondsSinceEpoch ?? 0;
    final snapshot = await _querySince(
      'nodes',
      sinceMs: sinceMs,
      useTimestampCursor: true,
    );

    if (snapshot.docs.isEmpty) return;

    int latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final updatedAtMs = _parseEpochMs(data['updatedAt'], fallback: 0);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        await _db.into(_db.curriculumNodes).insertOnConflictUpdate(
          db.CurriculumNodesCompanion(
            id: Value(doc.id),
            title: Value((data['title'] ?? data['name'] ?? '').toString()),
            parentId: Value(data['parentId']?.toString()),
            level: Value(
              (data['level'] ?? data['nodeLevel'] ?? 'subject').toString(),
            ),
            orderIndex: Value((data['order'] as num?)?.toInt() ?? 0),
            status: Value((data['status'] ?? 'active').toString()),
            updatedAtMs: Value(updatedAtMs),
          ),
        );
      }

      if (latestMs > 0) {
        await _db.into(_db.syncMetadataEntries).insertOnConflictUpdate(
          db.SyncMetadataEntriesCompanion(
            channel: const Value('nodes_tree'),
            lastSyncedAt: Value(
              DateTime.fromMillisecondsSinceEpoch(latestMs, isUtc: true),
            ),
          ),
        );
      }
    });
  }

  Future<void> _pullQuestionsDelta() async {
    final meta = await (_db.select(_db.syncMetadataEntries)
      ..where((t) => t.channel.equals('questions_pack')))
        .getSingleOrNull();

    final sinceMs = meta?.lastSyncedAt?.toUtc().millisecondsSinceEpoch ?? 0;
    final snapshot = await _querySince(
      'questions',
      sinceMs: sinceMs,
      useTimestampCursor: true,
    );

    if (snapshot.docs.isEmpty) return;

    int latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = (data['status'] ?? 'active').toString();
        final updatedAtMs = _parseEpochMs(data['updatedAt'], fallback: 0);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        if (status != 'active') continue;

        final optionsList = (data['options'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        final pathList = (data['path'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();

        final createdAtMs = _parseEpochMs(
          data['createdAt'],
          fallback: updatedAtMs,
        );
        final promptText =
        (data['text'] ?? data['prompt'] ?? data['question'] ?? '')
            .toString();

        await _db.into(_db.questions).insertOnConflictUpdate(
          db.QuestionsCompanion(
            id: Value(doc.id),
            nodeId: Value((data['nodeId'] ?? '').toString()),
            nodeLevel: Value((data['nodeLevel'] ?? '').toString()),
            topicId: Value((data['topicId'] ?? '').toString()),
            pathJson: Value(jsonEncode(pathList)),
            difficulty: Value((data['difficulty'] ?? 'medium').toString()),
            status: Value(status),
            prompt: Value(promptText),
            optionsJson: Value(jsonEncode(optionsList)),
            correctIndex: Value((data['correct'] as num?)?.toInt() ?? 0),
            explanation: Value((data['explanation'] ?? '').toString()),
            version: Value((data['version'] as num?)?.toInt() ?? 1),
            createdAtMs: Value(createdAtMs),
            updatedAtMs: Value(updatedAtMs),
          ),
        );
      }

      if (latestMs > 0) {
        await _db.into(_db.syncMetadataEntries).insertOnConflictUpdate(
          db.SyncMetadataEntriesCompanion(
            channel: const Value('questions_pack'),
            lastSyncedAt: Value(
              DateTime.fromMillisecondsSinceEpoch(latestMs, isUtc: true),
            ),
          ),
        );
      }
    });
  }

  Future<void> _pullVideosDelta() async {
    final meta = await (_db.select(_db.syncMetadataEntries)
      ..where((t) => t.channel.equals('videos_hub')))
        .getSingleOrNull();

    final sinceMs = meta?.lastSyncedAt?.toUtc().millisecondsSinceEpoch ?? 0;
    final snapshot = await _querySince(
      'videos',
      sinceMs: sinceMs,
      useTimestampCursor: true,
    );

    if (snapshot.docs.isEmpty) return;

    int latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final updatedAtMs = _parseEpochMs(data['updatedAt'], fallback: 0);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        final url = (data['videoUrl'] ?? data['url'] ?? '').toString();
        if (url.isEmpty) continue;

        final duration =
            ((data['durationSec'] ?? data['durationSeconds']) as num?)?.toInt() ??
                0;

        await _db.into(_db.videos).insertOnConflictUpdate(
          db.VideosCompanion(
            id: Value(doc.id),
            title: Value((data['title'] ?? 'Lecture').toString()),
            nodeId: Value((data['nodeId'] ?? '').toString()),
            videoUrl: Value(url),
            durationSec: Value(duration),
            updatedAtMs: Value(updatedAtMs),
          ),
        );
      }

      if (latestMs > 0) {
        await _db.into(_db.syncMetadataEntries).insertOnConflictUpdate(
          db.SyncMetadataEntriesCompanion(
            channel: const Value('videos_hub'),
            lastSyncedAt: Value(
              DateTime.fromMillisecondsSinceEpoch(latestMs, isUtc: true),
            ),
          ),
        );
      }
    });
  }
}