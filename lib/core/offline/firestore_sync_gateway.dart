import '../web/youtube_utils.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' hide Query;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart' as db;
import 'sync_engine.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

/// Firestore layout used by the app
/// ---------------------------------
/// Shared catalog (read-only for students, written by an admin):
///   nodes/{id}, questions/{id}, videos/{id}      -> need an `updatedAt` Timestamp
///
/// Per-student data (written by this gateway, readable only by the owner):
///   users/{uid}                                  -> profile (written at sign-up)
///   users/{uid}/attempts/{attemptId}
///   users/{uid}/custom_mcqs/{id}
///   users/{uid}/study_blocks/{id}
///   users/{uid}/bookmarks/{questionId}
///
/// Every per-student document carries a `syncedAt` server timestamp which is
/// used as the cursor for delta pulls (single-field range query, so no
/// composite index is needed).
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

  /// The signed-in user's uid, or '' when nobody is signed in.
  String get _uid {
    final fromProvider = _currentUserId();
    if (fromProvider.isNotEmpty) return fromProvider;
    return _auth.currentUser?.uid ?? '';
  }

  // ---------------------------------------------------------------------------
  // Parsing helpers
  // ---------------------------------------------------------------------------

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

  DateTime _parseDate(dynamic raw, {DateTime? fallback}) {
    final ms = _parseEpochMs(raw);
    if (ms <= 0) return (fallback ?? DateTime.now()).toUtc();
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  /// Web catalogs use varied status words ('published', 'live', ...). Only
  /// explicitly retired content is hidden; everything else counts as active.
  String _normalizeStatus(dynamic raw) {
    final v = (raw ?? 'active').toString().trim().toLowerCase();
    const retired = {'archived', 'deleted', 'inactive', 'draft', 'disabled', 'hidden'};
    return retired.contains(v) ? v : 'active';
  }

  List<String> _stringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).toList();
  }

  // ---------------------------------------------------------------------------
  // Sync cursors (stored in sync_metadata_entries)
  // ---------------------------------------------------------------------------

  Future<int> _loadCursorMs(String channel) async {
    final meta = await (_db.select(_db.syncMetadataEntries)
          ..where((t) => t.channel.equals(channel)))
        .getSingleOrNull();
    if (meta == null) return 0;
    final fromCursor = int.tryParse(meta.cursor ?? '');
    if (fromCursor != null) return fromCursor;
    return meta.lastSyncedAt?.toUtc().millisecondsSinceEpoch ?? 0;
  }

  Future<void> _saveCursorMs(String channel, int ms) {
    return _db.into(_db.syncMetadataEntries).insertOnConflictUpdate(
          db.SyncMetadataEntriesCompanion(
            channel: Value(channel),
            lastSyncedAt: Value(DateTime.now().toUtc()),
            cursor: Value(ms.toString()),
          ),
        );
  }

  // ---------------------------------------------------------------------------
  // Push (local queue -> Firestore)
  // ---------------------------------------------------------------------------

  @override
  Future<bool> pushQueueItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
  }) async {
    final uid = _uid;
    if (uid.isEmpty) return false;

    final map = jsonDecode(payloadJson) as Map<String, dynamic>;
    final userDoc = _firestore.collection('users').doc(uid);
    final stamped = <String, dynamic>{
      ...map,
      'uid': uid,
      'syncedAt': FieldValue.serverTimestamp(),
    };

    switch (entityType) {
      case 'attempt':
        await userDoc
            .collection('attempts')
            .doc(entityId)
            .set(stamped, SetOptions(merge: true));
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
              .set(stamped, SetOptions(merge: true));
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
              .set(stamped, SetOptions(merge: true));
          await (_db.update(_db.studyBlocks)..where((t) => t.id.equals(entityId)))
              .write(const db.StudyBlocksCompanion(isSynced: Value(true)));
        }
        return true;

      case 'bookmark':
        await userDoc
            .collection('bookmarks')
            .doc(entityId)
            .set(stamped, SetOptions(merge: true));
        return true;

      default:
        debugPrint('FirestoreSyncGateway: unknown queue entity "$entityType"');
        return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Pull (Firestore -> local database)
  // ---------------------------------------------------------------------------

  @override
  Future<void> pullLatestDeltas() async {
    final uid = _uid;
    if (uid.isEmpty) return;

    // Run every channel even if one fails (e.g. a missing collection or a rules
    // problem on a single path), then surface the first error to the caller.
    Object? firstError;
    StackTrace? firstStack;

    Future<void> guarded(String label, Future<void> Function() job) async {
      try {
        await job();
      } catch (e, st) {
        debugPrint('FirestoreSyncGateway: pulling $label failed: $e');
        firstError ??= e;
        firstStack ??= st;
      }
    }

    await guarded('nodes', _pullNodesDelta);
    await guarded('questions', _pullQuestionsDelta);
    await guarded('videos', _pullVideosDelta);
    await guarded('user data', () => _pullUserData(uid));

    if (firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStack ?? StackTrace.current);
    }
  }

  /// Fetches catalog documents changed since [sinceMs].
  ///
  /// `updatedAt` may be stored either as a Firestore Timestamp or as epoch
  /// milliseconds. A range query only matches values of the same type, so both
  /// forms are queried and merged.
  Future<List<_Doc>> _querySince(String collectionName, int sinceMs,
      {bool forceFull = false}) async {
    final col = _firestore.collection(collectionName);
    if (sinceMs <= 0 || forceFull) {
      return (await col.get()).docs;
    }

    final byId = <String, _Doc>{};
    try {
      final asTimestamp = await col
          .where(
            'updatedAt',
            isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(sinceMs),
          )
          .get();
      for (final d in asTimestamp.docs) {
        byId[d.id] = d;
      }
      final asNumber =
          await col.where('updatedAt', isGreaterThan: sinceMs).get();
      for (final d in asNumber.docs) {
        byId[d.id] = d;
      }
      return byId.values.toList();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied' || e.code == 'unauthenticated') {
        rethrow;
      }
      debugPrint(
        'FirestoreSyncGateway: delta query on $collectionName fell back '
        'to a full fetch: ${e.code}',
      );
      return (await col.get()).docs;
    }
  }

  Future<void> _pullNodesDelta() async {
    const channel = 'nodes_tree';
    final sinceMs = await _loadCursorMs(channel);
    final localEmpty = (await _db.select(_db.curriculumNodes).get()).isEmpty;
    final docs = await _querySince('nodes', sinceMs, forceFull: localEmpty);
    if (docs.isEmpty) return;

    var latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final updatedAtMs = _parseEpochMs(data['updatedAt']);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        await _db.into(_db.curriculumNodes).insertOnConflictUpdate(
              db.CurriculumNodesCompanion(
                id: Value(doc.id),
                title: Value((data['title'] ?? data['name'] ?? '').toString()),
                parentId: Value(data['parentId']?.toString()),
                level: Value(
                  (data['level'] ?? data['nodeLevel'] ?? 'subject').toString(),
                ),
                orderIndex: Value(
                  ((data['order'] ?? data['orderIndex']) as num?)?.toInt() ?? 0,
                ),
                status: Value(
                  data['active'] == false ? 'hidden' : _normalizeStatus(data['status']),
                ),
                updatedAtMs: Value(updatedAtMs),
              ),
            );
      }
    });

    if (latestMs > 0) await _saveCursorMs(channel, latestMs);
  }

  Future<void> _pullQuestionsDelta() async {
    const channel = 'questions_pack';
    final sinceMs = await _loadCursorMs(channel);
    final localEmpty = (await _db.select(_db.questions).get()).isEmpty;
    final docs = await _querySince('questions', sinceMs, forceFull: localEmpty);
    debugPrint('FirestoreSyncGateway: questions fetched=${docs.length} since=$sinceMs');
    if (docs.isEmpty) return;

    var latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final updatedAtMs = _parseEpochMs(data['updatedAt']);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        // Non-active questions are still written (with their status) so that an
        // archived question stops being served locally; reads filter on status.
        final status = _normalizeStatus(data['status']);
        final createdAtMs = _parseEpochMs(
          data['createdAt'],
          fallback: updatedAtMs,
        );
        final promptText =
            (data['text'] ?? data['prompt'] ?? data['question'] ?? '')
                .toString();
        final correct =
            (data['correct'] ?? data['correctIndex'] ?? data['answer']);

        await _db.into(_db.questions).insertOnConflictUpdate(
              db.QuestionsCompanion(
                id: Value(doc.id),
                nodeId: Value((data['nodeId'] ?? '').toString()),
                nodeLevel: Value((data['nodeLevel'] ?? '').toString()),
                topicId: Value((data['topicId'] ?? '').toString()),
                pathJson: Value(jsonEncode(_stringList(data['path']))),
                difficulty: Value((data['difficulty'] ?? 'medium').toString()),
                status: Value(status),
                prompt: Value(promptText),
                optionsJson: Value(jsonEncode(_stringList(data['options']))),
                correctIndex: Value(correct is num ? correct.toInt() : 0),
                explanation: Value((data['explanation'] ?? '').toString()),
                version: Value((data['version'] as num?)?.toInt() ?? 1),
                createdAtMs: Value(createdAtMs),
                updatedAtMs: Value(updatedAtMs),
              ),
            );
      }
    });

    if (latestMs > 0) await _saveCursorMs(channel, latestMs);
  }

  Future<void> _pullVideosDelta() async {
    const channel = 'videos_hub';
    final sinceMs = await _loadCursorMs(channel);
    final localEmpty = (await _db.select(_db.videos).get()).isEmpty;
    final docs = await _querySince('videos', sinceMs, forceFull: localEmpty);
    if (docs.isEmpty) return;

    var latestMs = sinceMs;

    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final updatedAtMs = _parseEpochMs(data['updatedAt']);
        if (updatedAtMs > latestMs) latestMs = updatedAtMs;

        final url = videoUrlFromDoc(data);
        if (url.isEmpty) continue;

        final duration =
            ((data['durationSec'] ?? data['durationSeconds']) as num?)
                    ?.toInt() ??
                0;

        // lastPositionSec / notesJson are deliberately left out so a re-sync
        // never wipes the student's playback progress or timestamp notes.
        await _db.into(_db.videos).insertOnConflictUpdate(
              db.VideosCompanion(
                id: Value(doc.id),
                title: Value((data['title'] ?? 'Lecture').toString()),
                nodeId: Value(
                  (data['nodeId'] ?? data['chapterId'] ?? '').toString(),
                ),
                videoUrl: Value(url),
                durationSec: Value(duration),
                updatedAtMs: Value(updatedAtMs),
              ),
            );
      }
    });

    if (latestMs > 0) await _saveCursorMs(channel, latestMs);
  }

  // ---------------------------------------------------------------------------
  // Per-student data
  // ---------------------------------------------------------------------------

  Future<void> _pullUserData(String uid) async {
    final userDoc = _firestore.collection('users').doc(uid);

    // Bookmarks are applied last so they land on already-pulled questions.
    await _pullUserCollection(
      channel: 'user:$uid:attempts',
      collection: userDoc.collection('attempts'),
      apply: _applyAttempts,
    );
    await _pullUserCollection(
      channel: 'user:$uid:custom_mcqs',
      collection: userDoc.collection('custom_mcqs'),
      apply: _applyCustomMcqs,
    );
    await _pullUserCollection(
      channel: 'user:$uid:study_blocks',
      collection: userDoc.collection('study_blocks'),
      apply: _applyStudyBlocks,
    );
    await _pullUserCollection(
      channel: 'user:$uid:bookmarks',
      collection: userDoc.collection('bookmarks'),
      apply: _applyBookmarks,
    );
    // The same account is used on the web app: bring its mistakes across so
    // the mistake bank matches. Failure here must not break the rest of sync.
    try {
      await _pullWebMistakes(userDoc);
    } catch (e) {
      debugPrint('FirestoreSyncGateway: web mistakes pull skipped: $e');
    }
    try {
      await _pullWebAttempts(uid);
    } catch (e) {
      debugPrint('FirestoreSyncGateway: web attempts pull skipped: $e');
    }
  }

  /// Imports the student's test history from the web app (`attempts` +
  /// `attemptDetails`) as per-question attempts, so progress, accuracy and
  /// streaks match on both. Results the mobile app itself wrote
  /// (`source: mobile`) are skipped to avoid double counting.
  Future<void> _pullWebAttempts(String uid) async {
    final snap = await _firestore
        .collection('attempts')
        .where('uid', isEqualTo: uid)
        .get();
    final docs = snap.docs
        .where((d) => d.data()['source'] != 'mobile')
        .toList()
      ..sort((a, b) => _parseEpochMs(b.data()['createdAt'])
          .compareTo(_parseEpochMs(a.data()['createdAt'])));

    var imported = 0;
    for (final doc in docs.take(80)) {
      final firstId = 'web_${doc.id}_0';
      final already = await (_db.select(_db.attempts)
            ..where((t) => t.id.equals(firstId)))
          .getSingleOrNull();
      if (already != null) continue;

      final details =
          await _firestore.collection('attemptDetails').doc(doc.id).get();
      final qs = details.data()?['qs'];
      if (qs is! List) continue;
      final at = _parseDate(doc.data()['createdAt']);

      await _db.transaction(() async {
        for (var i = 0; i < qs.length; i++) {
          final q = qs[i];
          if (q is! Map) continue;
          final chosen = (q['chosen'] as num?)?.toInt() ?? -1;
          final questionId = (q['id'] ?? '').toString();
          if (chosen < 0 || questionId.isEmpty) continue;
          final correct = (q['correct'] as num?)?.toInt() ?? -2;
          await _db.into(_db.attempts).insert(
                db.AttemptsCompanion.insert(
                  id: 'web_${doc.id}_$i',
                  questionId: questionId,
                  selectedIndex: chosen,
                  isCorrect: chosen == correct,
                  mode: 'web',
                  timeTakenSec: const Value(0),
                  attemptedAt: at,
                  isSynced: const Value(true),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      });
      imported++;
    }
    debugPrint('FirestoreSyncGateway: imported $imported web tests');
  }

  /// Imports `users/{uid}/wrong/*` written by the web app. The document id (or
  /// a `questionId` / `qid` field) identifies the question. Existing local
  /// mistake entries are never overwritten.
  Future<void> _pullWebMistakes(
    DocumentReference<Map<String, dynamic>> userDoc,
  ) async {
    final docs = (await userDoc.collection('wrong').get()).docs;
    debugPrint('FirestoreSyncGateway: web wrong docs=${docs.length}');
    if (docs.isEmpty) return;

    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final questionId =
            (data['questionId'] ?? data['qid'] ?? data['question_id'] ?? doc.id)
                .toString();
        if (questionId.isEmpty) continue;

        final exists = await (_db.select(_db.questions)
              ..where((q) => q.id.equals(questionId)))
            .getSingleOrNull();
        if (exists == null) continue;

        final local = await (_db.select(_db.mistakeEntries)
              ..where((m) => m.questionId.equals(questionId)))
            .getSingleOrNull();
        if (local != null) continue;

        final at = _parseDate(
          data['updatedAt'] ?? data['at'] ?? data['createdAt'],
        );
        final count = ((data['count'] ?? data['wrongCount']) as num?)?.toInt();
        await _db.into(_db.mistakeEntries).insert(
              db.MistakeEntriesCompanion(
                questionId: Value(questionId),
                wrongCount: Value((count == null || count < 1) ? 1 : count),
                consecutiveCorrect: const Value(0),
                intervalDays: const Value(1),
                nextReviewAt: Value(at.add(const Duration(days: 1))),
                resolved: const Value(false),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  Future<void> _pullUserCollection({
    required String channel,
    required CollectionReference<Map<String, dynamic>> collection,
    required Future<void> Function(List<_Doc> docs) apply,
  }) async {
    final sinceMs = await _loadCursorMs(channel);
    Query<Map<String, dynamic>> query = collection;
    if (sinceMs > 0) {
      query = collection.where(
        'syncedAt',
        isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(sinceMs),
      );
    }

    final docs = (await query.get()).docs;
    if (docs.isEmpty) return;

    var latestMs = sinceMs;
    for (final doc in docs) {
      final ms = _parseEpochMs(doc.data()['syncedAt']);
      if (ms > latestMs) latestMs = ms;
    }

    await apply(docs);
    if (latestMs > 0) await _saveCursorMs(channel, latestMs);
  }

  Future<void> _applyAttempts(List<_Doc> docs) async {
    final ids = docs.map((d) => d.id).toList();
    final existingIds = <String>{};
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      final rows = await (_db.select(_db.attempts)
            ..where((t) => t.id.isIn(chunk)))
          .get();
      existingIds.addAll(rows.map((r) => r.id));
    }

    final fresh = docs.where((d) => !existingIds.contains(d.id)).toList()
      ..sort((a, b) {
        final am = _parseEpochMs(a.data()['attempted_at']);
        final bm = _parseEpochMs(b.data()['attempted_at']);
        return am.compareTo(bm);
      });
    if (fresh.isEmpty) return;

    await _db.transaction(() async {
      for (final doc in fresh) {
        final data = doc.data();
        final questionId = (data['question_id'] ?? '').toString();
        if (questionId.isEmpty) continue;

        final attemptedAt = _parseDate(data['attempted_at']);
        final isCorrect = data['is_correct'] == true;

        await _db.into(_db.attempts).insert(
              db.AttemptsCompanion.insert(
                id: doc.id,
                questionId: questionId,
                selectedIndex: (data['selected_index'] as num?)?.toInt() ?? 0,
                isCorrect: isCorrect,
                mode: (data['mode'] ?? 'practice').toString(),
                timeTakenSec: Value((data['time_taken_sec'] as num?)?.toInt() ?? 0),
                attemptedAt: attemptedAt,
                isSynced: const Value(true),
              ),
              mode: InsertMode.insertOrIgnore,
            );

        await _replayMistake(questionId, isCorrect, attemptedAt);
      }
    });
  }

  /// Rebuilds the spaced-repetition state for an attempt restored from the
  /// cloud. Mirrors the rules in McqRepositoryImpl.recordAttempt.
  Future<void> _replayMistake(
    String questionId,
    bool isCorrect,
    DateTime at,
  ) async {
    final existing = await (_db.select(_db.mistakeEntries)
          ..where((m) => m.questionId.equals(questionId)))
        .getSingleOrNull();

    if (!isCorrect) {
      await _db.into(_db.mistakeEntries).insertOnConflictUpdate(
            db.MistakeEntriesCompanion(
              questionId: Value(questionId),
              wrongCount: Value((existing?.wrongCount ?? 0) + 1),
              consecutiveCorrect: const Value(0),
              intervalDays: const Value(1),
              nextReviewAt: Value(at.add(const Duration(days: 1))),
              resolved: const Value(false),
            ),
          );
    } else if (existing != null && !existing.resolved) {
      final nextStreak = existing.consecutiveCorrect + 1;
      final nextInterval = existing.intervalDays * 2;
      await (_db.update(_db.mistakeEntries)
            ..where((m) => m.questionId.equals(questionId)))
          .write(
        db.MistakeEntriesCompanion(
          consecutiveCorrect: Value(nextStreak),
          intervalDays: Value(nextInterval),
          nextReviewAt: Value(at.add(Duration(days: nextInterval))),
          resolved: Value(nextStreak >= 2),
        ),
      );
    }
  }

  Future<void> _applyCustomMcqs(List<_Doc> docs) async {
    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final remoteUpdated = _parseDate(data['updated_at']);

        final local = await (_db.select(_db.customMcqs)
              ..where((t) => t.id.equals(doc.id)))
            .getSingleOrNull();
        // Never overwrite a local edit that has not been pushed yet.
        if (local != null &&
            (!local.isSynced || local.updatedAt.isAfter(remoteUpdated))) {
          continue;
        }

        var options = _stringList(data['options']);
        if (options.isEmpty) options = const ['Note'];
        final trick =
            (data['memory_trick'] ?? data['detail'] ?? '').toString().trim();

        await _db.into(_db.customMcqs).insertOnConflictUpdate(
              db.CustomMcqsCompanion(
                id: Value(doc.id),
                deckName: Value((data['deck_name'] ?? 'My Deck').toString()),
                subject: Value((data['subject'] ?? 'General').toString()),
                prompt: Value((data['prompt'] ?? '').toString()),
                optionsJson: Value(jsonEncode(options)),
                correctIndex: Value((data['correct_index'] as num?)?.toInt() ?? 0),
                memoryTrick: Value(trick.isEmpty ? null : trick),
                updatedAt: Value(remoteUpdated),
                isSynced: const Value(true),
              ),
            );
      }
    });
  }

  Future<void> _applyStudyBlocks(List<_Doc> docs) async {
    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        if (data['start_at'] == null || data['end_at'] == null) continue;

        final remoteUpdated = _parseDate(data['updated_at']);
        final local = await (_db.select(_db.studyBlocks)
              ..where((t) => t.id.equals(doc.id)))
            .getSingleOrNull();
        if (local != null &&
            (!local.isSynced || local.updatedAt.isAfter(remoteUpdated))) {
          continue;
        }

        // isCompleted is intentionally not written, so local completion state
        // survives a re-sync.
        await _db.into(_db.studyBlocks).insertOnConflictUpdate(
              db.StudyBlocksCompanion(
                id: Value(doc.id),
                title: Value((data['title'] ?? 'Study block').toString()),
                actionType: Value((data['action_type'] ?? 'practice').toString()),
                actionTargetId:
                    Value((data['action_target_id'] ?? 'general').toString()),
                startAt: Value(_parseDate(data['start_at'])),
                endAt: Value(_parseDate(data['end_at'])),
                updatedAt: Value(remoteUpdated),
                isSynced: const Value(true),
              ),
            );
      }
    });
  }

  Future<void> _applyBookmarks(List<_Doc> docs) async {
    await _db.transaction(() async {
      for (final doc in docs) {
        final data = doc.data();
        final questionId = (data['question_id'] ?? doc.id).toString();
        final bookmarked = data['is_bookmarked'] == true;
        final folder = data['folder']?.toString();

        await (_db.update(_db.questions)
              ..where((q) => q.id.equals(questionId)))
            .write(
          db.QuestionsCompanion(
            isBookmarked: Value(bookmarked),
            bookmarkFolder: Value(bookmarked ? folder : null),
          ),
        );
      }
    });
  }
}
