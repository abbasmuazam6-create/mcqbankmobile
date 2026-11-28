import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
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
    final dt = a.attemptedAt.toLocal();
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
      data: (stats) {
        final done = stats.solvedToday >= stats.dailyTarget;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.brand, AppColors.brandDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daily goal',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          size: 16,
                          color: Colors.amberAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${stats.streakDays} day streak',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${stats.solvedToday}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '/ ${stats.dailyTarget} questions today',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: stats.progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                done
                    ? 'Goal reached. Great job today!'
                    : '${stats.dailyTarget - stats.solvedToday} more to hit your goal',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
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