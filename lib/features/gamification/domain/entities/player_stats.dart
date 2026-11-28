import '../../../../core/database/app_database.dart' as db;

class PlayerBadge {
  const PlayerBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final int progress;
  final int target;

  bool get earned => progress >= target;
  double get fraction => target == 0 ? 1 : (progress / target).clamp(0.0, 1.0);
}

/// Everything the motivation UI needs, derived only from local attempts so it
/// works offline and needs no extra Firestore data.
class PlayerStats {
  const PlayerStats({
    required this.totalAttempts,
    required this.correctAttempts,
    required this.xp,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.streakDays,
    required this.solvedToday,
    required this.badges,
  });

  static const int xpPerCorrect = 10;
  static const int xpPerWrong = 2;
  static const int dailyTarget = 30;

  final int totalAttempts;
  final int correctAttempts;
  final int xp;
  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final int streakDays;
  final int solvedToday;
  final List<PlayerBadge> badges;

  double get levelProgress =>
      xpForNextLevel == 0 ? 0 : (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);

  double get accuracy =>
      totalAttempts == 0 ? 0 : correctAttempts * 100 / totalAttempts;

  int get earnedBadges => badges.where((b) => b.earned).length;

  String get title => titleForLevel(level);

  /// Total XP needed to *reach* [level] (level 1 starts at 0 XP).
  static int xpToReach(int level) => 50 * level * (level - 1);

  static String titleForLevel(int level) {
    if (level >= 12) return 'Topper';
    if (level >= 8) return 'Expert';
    if (level >= 5) return 'Scholar';
    if (level >= 3) return 'Achiever';
    if (level >= 2) return 'Learner';
    return 'Beginner';
  }

  static PlayerStats fromAttempts(List<db.Attempt> attempts, DateTime now) {
    var correct = 0;
    final days = <DateTime>{};
    final today = DateTime(now.year, now.month, now.day);
    var solvedToday = 0;

    for (final a in attempts) {
      if (a.isCorrect) correct += 1;
      final t = a.attemptedAt.toLocal();
      final day = DateTime(t.year, t.month, t.day);
      days.add(day);
      if (day == today) solvedToday += 1;
    }

    final wrong = attempts.length - correct;
    final xp = correct * xpPerCorrect + wrong * xpPerWrong;

    var level = 1;
    while (xpToReach(level + 1) <= xp) {
      level += 1;
    }
    final floor = xpToReach(level);
    final next = xpToReach(level + 1);

    // Streak: consecutive active days ending today (or yesterday, so a streak
    // is not shown as lost before the student has had a chance to practice).
    var streak = 0;
    var cursor = days.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (days.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    final accuracyPct = attempts.isEmpty ? 0 : correct * 100 ~/ attempts.length;

    final badges = <PlayerBadge>[
      PlayerBadge(
        id: 'first_steps',
        title: 'First steps',
        description: 'Answer your first question',
        progress: attempts.length,
        target: 1,
      ),
      PlayerBadge(
        id: 'warm_up',
        title: 'Warm-up',
        description: 'Answer 25 questions',
        progress: attempts.length,
        target: 25,
      ),
      PlayerBadge(
        id: 'century',
        title: 'Century',
        description: 'Get 100 answers right',
        progress: correct,
        target: 100,
      ),
      PlayerBadge(
        id: 'on_fire',
        title: 'On fire',
        description: 'Practice 3 days in a row',
        progress: streak,
        target: 3,
      ),
      PlayerBadge(
        id: 'week_warrior',
        title: 'Week warrior',
        description: 'Practice 7 days in a row',
        progress: streak,
        target: 7,
      ),
      PlayerBadge(
        id: 'sharpshooter',
        title: 'Sharpshooter',
        description: '80% accuracy over 50+ answers',
        progress: attempts.length >= 50 ? accuracyPct : 0,
        target: 80,
      ),
    ];

    return PlayerStats(
      totalAttempts: attempts.length,
      correctAttempts: correct,
      xp: xp,
      level: level,
      xpIntoLevel: xp - floor,
      xpForNextLevel: next - floor,
      streakDays: streak,
      solvedToday: solvedToday,
      badges: badges,
    );
  }
}
