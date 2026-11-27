import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';

class _DailyGoalStats {
  const _DailyGoalStats({
    required this.solvedToday,
    required this.dailyTarget,
    required this.streakDays,
  });

  final int solvedToday;
  final int dailyTarget;
  final int streakDays;

  double get progress =>
      dailyTarget <= 0 ? 0 : (solvedToday / dailyTarget).clamp(0.0, 1.0);
}

final dailyGoalStatsProvider = FutureProvider<_DailyGoalStats>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final attempts = await database.select(database.attempts).get();

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);

  var solvedToday = 0;
  final activeDays = <DateTime>{};

  for (final a in attempts) {
    final dynamic rawAttempt = a;
    DateTime? parsedDate;
    try {
      final dynamic candidate = rawAttempt.createdAt ?? rawAttempt.answeredAt ?? rawAttempt.updatedAt;
      if (candidate is DateTime) {
        parsedDate = candidate.toLocal();
      } else if (candidate is int) {
        parsedDate = DateTime.fromMillisecondsSinceEpoch(candidate).toLocal();
      }
    } catch (_) {
      parsedDate = now;
    }

    final dt = parsedDate ?? now;
    final localDay = DateTime(dt.year, dt.month, dt.day);
    activeDays.add(localDay);
    if (!localDay.isBefore(todayStart)) {
      solvedToday += 1;
    }
  }

  var streak = 0;
  var cursor = activeDays.contains(todayStart)
      ? todayStart
      : todayStart.subtract(const Duration(days: 1));

  while (activeDays.contains(cursor)) {
    streak += 1;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return _DailyGoalStats(
    solvedToday: solvedToday,
    dailyTarget: 30,
    streakDays: streak,
  );
});

class DailyGoalCard extends ConsumerWidget {
  const DailyGoalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dailyGoalStatsProvider);

    return statsAsync.when(
      data: (stats) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daily MCQ Target',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_fire_department, size: 18),
                    label: Text('${stats.streakDays}d streak'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: stats.progress),
              const SizedBox(height: 8),
              Text(
                '${stats.solvedToday} / ${stats.dailyTarget} questions solved today',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: LinearProgressIndicator(),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}