import 'package:flutter_test/flutter_test.dart';
import 'package:topperhubv1/core/database/app_database.dart' as db;
import 'package:topperhubv1/features/gamification/domain/entities/player_stats.dart';

db.Attempt attempt(String id, bool correct, DateTime at) => db.Attempt(
      id: id,
      questionId: 'q$id',
      selectedIndex: 0,
      isCorrect: correct,
      mode: 'practice',
      timeTakenSec: 5,
      attemptedAt: at,
      isSynced: false,
    );

void main() {
  final now = DateTime(2026, 11, 28, 12);

  test('no attempts gives level 1 with zero xp', () {
    final s = PlayerStats.fromAttempts(const [], now);
    expect(s.xp, 0);
    expect(s.level, 1);
    expect(s.streakDays, 0);
    expect(s.earnedBadges, 0);
  });

  test('xp: 10 per correct, 2 per wrong; level thresholds 0/100/300', () {
    final attempts = [
      for (var i = 0; i < 10; i++) attempt('c$i', true, now), // 100 xp
      attempt('w', false, now), // +2
    ];
    final s = PlayerStats.fromAttempts(attempts, now);
    expect(s.xp, 102);
    expect(s.level, 2);
    expect(s.xpIntoLevel, 2);
    expect(s.xpForNextLevel, 200);
    expect(s.solvedToday, 11);
  });

  test('streak counts consecutive days and survives a not-yet-practiced today',
      () {
    final yesterday = now.subtract(const Duration(days: 1));
    final twoAgo = now.subtract(const Duration(days: 2));
    final s = PlayerStats.fromAttempts(
      [attempt('a', true, yesterday), attempt('b', true, twoAgo)],
      now,
    );
    expect(s.streakDays, 2);
    expect(s.solvedToday, 0);
  });

  test('a gap breaks the streak', () {
    final s = PlayerStats.fromAttempts(
      [
        attempt('a', true, now),
        attempt('b', true, now.subtract(const Duration(days: 3))),
      ],
      now,
    );
    expect(s.streakDays, 1);
  });

  test('first-steps badge unlocks after one answer', () {
    final s = PlayerStats.fromAttempts([attempt('a', true, now)], now);
    expect(s.badges.firstWhere((b) => b.id == 'first_steps').earned, isTrue);
    expect(s.badges.firstWhere((b) => b.id == 'warm_up').earned, isFalse);
  });
}
