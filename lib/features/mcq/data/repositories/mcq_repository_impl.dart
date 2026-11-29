import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/offline/sync_queue.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/mcq_repository.dart';

class McqRepositoryImpl implements McqRepository {
  McqRepositoryImpl({
    required db.AppDatabase database,
    required SyncQueue syncQueue,
  })  : _db = database,
        _syncQueue = syncQueue;

  final db.AppDatabase _db;
  final SyncQueue _syncQueue;

  @override
  Future<List<Question>> getQuestions({
    String? subject,
    String? chapter,
    String? difficulty,
    bool unattemptedOnly = false,
    int? limit,
  }) async {
    final query = _db.select(_db.questions)
      ..where((q) => q.status.equals('active'));

    // The id may be a board, class, subject, unit, chapter or topic. Match the
    // node and everything below it so higher levels include all their content.
    // Several nodes may be passed as a comma separated list (custom tests).
    final targetNodeIds = (chapter ?? subject ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (targetNodeIds.isNotEmpty) {
      final ids = <String>{};
      for (final id in targetNodeIds) {
        ids.addAll(await _nodeAndDescendantIds(id));
      }
      final idList = ids.toList();
      query.where((q) {
        Expression<bool> match = q.nodeId.isIn(idList) | q.topicId.isIn(idList);
        for (final id in targetNodeIds) {
          match = match | q.pathJson.like('%"$id"%');
        }
        return match;
      });
    }
    // One or more difficulties, comma separated.
    final difficulties = (difficulty ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (difficulties.isNotEmpty) {
      query.where((q) => q.difficulty.isIn(difficulties));
    }
    if (unattemptedOnly) {
      final attemptedIds = await (_db.selectOnly(_db.attempts)
        ..addColumns([_db.attempts.questionId]))
          .map((row) => row.read(_db.attempts.questionId)!)
          .get();
      if (attemptedIds.isNotEmpty) {
        query.where((q) => q.id.isNotIn(attemptedIds));
      }
    }
    // Random order so repeated sessions on the same topic are not identical.
    query.orderBy([(q) => OrderingTerm.random()]);
    if (limit != null) {
      query.limit(limit);
    }

    final rows = await query.get();
    return rows.map(_mapRowToEntity).toList();
  }

  Future<List<String>> _nodeAndDescendantIds(String rootId) async {
    final rows = await (_db.selectOnly(_db.curriculumNodes)
          ..addColumns([_db.curriculumNodes.id, _db.curriculumNodes.parentId]))
        .get();
    final children = <String, List<String>>{};
    for (final r in rows) {
      final id = r.read(_db.curriculumNodes.id)!;
      final parent = r.read(_db.curriculumNodes.parentId);
      if (parent != null && parent.isNotEmpty) {
        children.putIfAbsent(parent, () => []).add(id);
      }
    }
    final result = <String>{rootId};
    final queue = <String>[rootId];
    while (queue.isNotEmpty) {
      final current = queue.removeLast();
      for (final child in children[current] ?? const <String>[]) {
        if (result.add(child)) queue.add(child);
      }
    }
    return result.toList();
  }

  @override
  Future<List<Question>> getDueMistakeQuestions({int limit = 20}) async {
    final now = DateTime.now().toUtc();
    final joined = _db.select(_db.questions).join([
      innerJoin(
        _db.mistakeEntries,
        _db.mistakeEntries.questionId.equalsExp(_db.questions.id),
      ),
    ])
      ..where(
        _db.mistakeEntries.resolved.equals(false) &
        _db.mistakeEntries.nextReviewAt.isSmallerOrEqualValue(now),
      )
      ..orderBy([OrderingTerm.asc(_db.mistakeEntries.nextReviewAt)])
      ..limit(limit);

    final rows = await joined.get();
    return rows.map((row) => _mapRowToEntity(row.readTable(_db.questions))).toList();
  }

  @override
  Future<void> recordAttempt({
    required String attemptId,
    required String questionId,
    required int selectedIndex,
    required bool isCorrect,
    required String mode,
    required int timeTakenSec,
  }) async {
    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      await _db.into(_db.attempts).insert(
        db.AttemptsCompanion.insert(
          id: attemptId,
          questionId: questionId,
          selectedIndex: selectedIndex,
          isCorrect: isCorrect,
          mode: mode,
          timeTakenSec: Value(timeTakenSec),
          attemptedAt: now,
        ),
      );

      final existingMistake = await (_db.select(_db.mistakeEntries)
        ..where((m) => m.questionId.equals(questionId)))
          .getSingleOrNull();

      if (!isCorrect) {
        await _db.into(_db.mistakeEntries).insertOnConflictUpdate(
          db.MistakeEntriesCompanion(
            questionId: Value(questionId),
            wrongCount: Value((existingMistake?.wrongCount ?? 0) + 1),
            consecutiveCorrect: const Value(0),
            intervalDays: const Value(1),
            nextReviewAt: Value(now.add(const Duration(days: 1))),
            resolved: const Value(false),
          ),
        );
      } else if (existingMistake != null && !existingMistake.resolved) {
        final nextStreak = existingMistake.consecutiveCorrect + 1;
        final isResolved = nextStreak >= 2;
        final nextInterval = existingMistake.intervalDays * 2;

        await (_db.update(_db.mistakeEntries)
          ..where((m) => m.questionId.equals(questionId)))
            .write(
          db.MistakeEntriesCompanion(
            consecutiveCorrect: Value(nextStreak),
            intervalDays: Value(nextInterval),
            nextReviewAt: Value(now.add(Duration(days: nextInterval))),
            resolved: Value(isResolved),
          ),
        );
      }

      await _syncQueue.enqueue(
        entityType: 'attempt',
        entityId: attemptId,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'id': attemptId,
          'question_id': questionId,
          'selected_index': selectedIndex,
          'is_correct': isCorrect,
          'mode': mode,
          'time_taken_sec': timeTakenSec,
          'attempted_at': now.toIso8601String(),
        }),
      );
    });
  }

  @override
  Future<void> toggleBookmark({
    required String questionId,
    required bool isBookmarked,
    String? folder,
  }) async {
    await _db.transaction(() async {
      await (_db.update(_db.questions)..where((q) => q.id.equals(questionId)))
          .write(
        db.QuestionsCompanion(
          isBookmarked: Value(isBookmarked),
          bookmarkFolder: Value(isBookmarked ? folder : null),
        ),
      );

      await _syncQueue.enqueue(
        entityType: 'bookmark',
        entityId: questionId,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'question_id': questionId,
          'is_bookmarked': isBookmarked,
          'folder': isBookmarked ? folder : null,
        }),
      );
    });
  }

  Question _mapRowToEntity(db.Question row) {
    final options = (jsonDecode(row.optionsJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList();
    final path = (jsonDecode(row.pathJson) as List<dynamic>)
        .map((e) => e.toString())
        .toList();

    return Question(
      id: row.id,
      nodeId: row.nodeId,
      nodeLevel: row.nodeLevel,
      topicId: row.topicId,
      path: path,
      difficulty: row.difficulty,
      prompt: row.prompt,
      options: options,
      correctIndex: row.correctIndex,
      explanation: row.explanation,
      isBookmarked: row.isBookmarked,
      bookmarkFolder: row.bookmarkFolder,
    );
  }
}