import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';

/// How much of a node's content the student has touched.
class NodeStats {
  const NodeStats({this.total = 0, this.attempted = 0, this.correct = 0});

  final int total;
  final int attempted;
  final int correct;

  double get progress => total == 0 ? 0 : (attempted / total).clamp(0.0, 1.0);
  bool get completed => total > 0 && attempted >= total;
}

/// All active curriculum nodes; updates live when a sync brings new ones.
final allNodesProvider = StreamProvider<List<CurriculumNode>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return (database.select(database.curriculumNodes)
        ..where((n) => n.status.equals('active'))
        ..orderBy([
          (n) => OrderingTerm.asc(n.orderIndex),
          (n) => OrderingTerm.asc(n.title),
        ]))
      .watch();
});

/// Per-node question totals and the student's progress, keyed by node id.
/// A question counts towards its own node, its topic and every ancestor.
final nodeStatsProvider = StreamProvider<Map<String, NodeStats>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database
      .customSelect(
        'SELECT 1',
        readsFrom: {
          database.questions,
          database.attempts,
          database.curriculumNodes,
        },
      )
      .watch()
      .asyncMap((_) => _computeNodeStats(database));
});

Future<Map<String, NodeStats>> _computeNodeStats(AppDatabase db) async {
  final nodeRows = await (db.selectOnly(db.curriculumNodes)
        ..addColumns([db.curriculumNodes.id, db.curriculumNodes.parentId]))
      .get();
  final parentOf = <String, String>{};
  for (final r in nodeRows) {
    final parent = r.read(db.curriculumNodes.parentId);
    if (parent != null && parent.isNotEmpty) {
      parentOf[r.read(db.curriculumNodes.id)!] = parent;
    }
  }

  final attemptRows = await (db.selectOnly(db.attempts)
        ..addColumns([db.attempts.questionId, db.attempts.isCorrect]))
      .get();
  final tried = <String>{};
  final right = <String>{};
  for (final r in attemptRows) {
    final id = r.read(db.attempts.questionId)!;
    tried.add(id);
    if (r.read(db.attempts.isCorrect) == true) right.add(id);
  }

  final questionRows = await (db.selectOnly(db.questions)
        ..addColumns([
          db.questions.id,
          db.questions.nodeId,
          db.questions.topicId,
          db.questions.pathJson,
        ])
        ..where(db.questions.status.equals('active')))
      .get();

  final total = <String, int>{};
  final attempted = <String, int>{};
  final correct = <String, int>{};

  void addAncestors(String? start, Set<String> into) {
    var cursor = start;
    var guard = 0; // protects against accidental parent cycles
    while (cursor != null && cursor.isNotEmpty && guard++ < 50) {
      into.add(cursor);
      cursor = parentOf[cursor];
    }
  }

  for (final r in questionRows) {
    final qid = r.read(db.questions.id)!;
    final ids = <String>{};
    addAncestors(r.read(db.questions.nodeId), ids);
    addAncestors(r.read(db.questions.topicId), ids);
    try {
      final path = jsonDecode(r.read(db.questions.pathJson) ?? '[]');
      if (path is List) {
        for (final p in path) {
          ids.add(p.toString());
        }
      }
    } catch (_) {}

    final wasTried = tried.contains(qid);
    final wasRight = right.contains(qid);
    for (final id in ids) {
      total[id] = (total[id] ?? 0) + 1;
      if (wasTried) attempted[id] = (attempted[id] ?? 0) + 1;
      if (wasRight) correct[id] = (correct[id] ?? 0) + 1;
    }
  }

  return {
    for (final id in total.keys)
      id: NodeStats(
        total: total[id]!,
        attempted: attempted[id] ?? 0,
        correct: correct[id] ?? 0,
      ),
  };
}

/// Parent/child lookups over a flat node list.
class NodeIndex {
  NodeIndex(List<CurriculumNode> nodes)
      : byId = {for (final n in nodes) n.id: n},
        _children = {} {
    for (final n in nodes) {
      final p = n.parentId;
      if (p != null && p.isNotEmpty && byId.containsKey(p)) {
        _children.putIfAbsent(p, () => []).add(n);
      }
    }
  }

  final Map<String, CurriculumNode> byId;
  final Map<String, List<CurriculumNode>> _children;

  /// Top of the ladder: nodes with no parent (or whose parent is missing
  /// locally, so nothing is ever hidden).
  List<CurriculumNode> get roots => byId.values.where((n) {
        final p = n.parentId;
        return p == null || p.isEmpty || !byId.containsKey(p);
      }).toList()
        ..sort(_byOrder);

  List<CurriculumNode> childrenOf(String id) =>
      List.of(_children[id] ?? const <CurriculumNode>[])..sort(_byOrder);

  bool hasChildren(String id) => (_children[id] ?? const []).isNotEmpty;

  /// Ancestors from the top of the ladder down to (not including) [id].
  List<CurriculumNode> ancestorsOf(String id) {
    final chain = <CurriculumNode>[];
    var cursor = byId[id]?.parentId;
    var guard = 0;
    while (cursor != null && byId.containsKey(cursor) && guard++ < 50) {
      chain.insert(0, byId[cursor]!);
      cursor = byId[cursor]!.parentId;
    }
    return chain;
  }

  /// Levels from the top down, e.g. [board, class, subject, chapter, topic],
  /// by following the first child at every step.
  List<String> ladderLevels() {
    final levels = <String>[];
    var level = roots;
    var guard = 0;
    while (level.isNotEmpty && guard++ < 12) {
      levels.add(level.first.level);
      level = childrenOf(level.first.id);
    }
    return levels;
  }

  static int _byOrder(CurriculumNode a, CurriculumNode b) {
    final c = a.orderIndex.compareTo(b.orderIndex);
    return c != 0 ? c : a.title.compareTo(b.title);
  }
}

String levelLabel(String level) {
  final l = level.trim();
  if (l.isEmpty) return 'Section';
  return l[0].toUpperCase() + l.substring(1).toLowerCase();
}
