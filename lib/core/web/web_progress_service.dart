import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../features/mcq/domain/entities/question.dart';

/// Monday of the current week as yyyy-MM-dd. Must match the web app's weekKey.
String weekKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  final day = DateTime(d.year, d.month, d.day);
  final monday = day.subtract(Duration(days: day.weekday - 1));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${monday.year}-${two(monday.month)}-${two(monday.day)}';
}

/// One question the student answered. [chosen] is -1 when skipped.
class AnsweredQuestion {
  const AnsweredQuestion(this.question, this.chosen);
  final Question question;
  final int chosen;
}

/// Writes finished sessions in the same shape the web app uses, so the
/// student's history, mistakes bank, topic stats and leaderboard rank are
/// identical on web and mobile. Best effort: never throws.
class WebProgressService {
  WebProgressService(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const int pointsPerCorrect = 10;

  Future<void> recordSession({
    required String mode,
    required String title,
    required List<AnsweredQuestion> answers,
    required int durationSec,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final uid = user.uid;
    final answered = answers.where((a) => a.chosen >= 0).toList();
    if (answered.isEmpty) return;

    final correct =
        answered.where((a) => a.chosen == a.question.correctIndex).length;
    final wrong = answered.length - correct;
    final skipped = answers.length - answered.length;
    final total = answers.length;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    // 1. Attempt history (shows up under "My results" on the web).
    try {
      final ref = _firestore.collection('attempts').doc();
      final batch = _firestore.batch();
      batch.set(ref, {
        'uid': uid,
        'mode': mode,
        'title': title,
        'total': total,
        'correct': correct,
        'wrong': wrong,
        'skipped': skipped,
        'pct': total == 0 ? 0 : (correct * 100 / total).round(),
        'durationSec': durationSec,
        'createdAt': nowMs,
        'source': 'mobile',
      });
      batch.set(_firestore.collection('attemptDetails').doc(ref.id), {
        'uid': uid,
        'qs': [
          for (final a in answers)
            {
              'id': a.question.id,
              'text': a.question.prompt,
              'options': a.question.options,
              'correct': a.question.correctIndex,
              'explanation': a.question.explanation,
              'topicId': a.question.topicId,
              'nodeId': a.question.nodeId,
              'chosen': a.chosen,
            },
        ],
      });
      await batch.commit();
    } catch (e) {
      debugPrint('WebProgress: attempt history failed: $e');
    }

    // 2. Mistakes bank: wrong answers are added, corrected ones removed.
    try {
      final wrongCol =
          _firestore.collection('users').doc(uid).collection('wrong');
      for (var i = 0; i < answered.length; i += 400) {
        final chunk = answered.skip(i).take(400);
        final batch = _firestore.batch();
        for (final a in chunk) {
          final q = a.question;
          final ref = wrongCol.doc(q.id);
          if (a.chosen == q.correctIndex) {
            batch.delete(ref);
          } else {
            batch.set(ref, {
              'text': q.prompt,
              'options': q.options,
              'correct': q.correctIndex,
              'explanation': q.explanation,
              'topicId': q.topicId,
              'at': nowMs,
            });
          }
        }
        await batch.commit();
      }
    } catch (e) {
      debugPrint('WebProgress: mistakes failed: $e');
    }

    // 3. Per-topic stats (weak topics on the web).
    try {
      final right = <String, int>{};
      final seen = <String, int>{};
      for (final a in answered) {
        final id = a.question.nodeId;
        if (id.isEmpty) continue;
        seen[id] = (seen[id] ?? 0) + 1;
        if (a.chosen == a.question.correctIndex) {
          right[id] = (right[id] ?? 0) + 1;
        }
      }
      final topics = seen;
      if (topics.isNotEmpty) {
        final payload = <String, dynamic>{
          for (final e in topics.entries)
            e.key: {
              'c': FieldValue.increment(right[e.key] ?? 0),
              't': FieldValue.increment(e.value),
            },
        };
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('stats')
            .doc('summary')
            .set(
          {'topics': payload, 'updatedAt': nowMs},
          SetOptions(merge: true),
        );
      }
    } catch (e) {
      debugPrint('WebProgress: stats failed: $e');
    }

    // 4. Leaderboard (same document the web app updates).
    try {
      var name = (user.displayName ?? '').trim();
      try {
        final profile = await _firestore.collection('users').doc(uid).get();
        final n = (profile.data()?['name'] ?? '').toString().trim();
        if (n.isNotEmpty) name = n;
      } catch (_) {}
      if (name.isEmpty) name = (user.email ?? 'Student').split('@').first;

      final ref = _firestore.collection('leaderboard').doc(uid);
      final wk = weekKey();
      final pts = correct * pointsPerCorrect;
      await _firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final d = snap.data() ?? const <String, dynamic>{};
        num n(String k) => (d[k] as num?) ?? 0;
        tx.set(ref, {
          'name': name,
          'points': n('points') + pts,
          'correct': n('correct') + correct,
          'answered': n('answered') + answered.length,
          'tests': n('tests') + 1,
          'weekKey': wk,
          'weekPoints': (d['weekKey'] == wk ? n('weekPoints') : 0) + pts,
          'updatedAt': nowMs,
        });
      });
    } catch (e) {
      debugPrint('WebProgress: leaderboard failed: $e');
    }
  }
}
