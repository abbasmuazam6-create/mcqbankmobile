import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/topper_hub_theme.dart';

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

class DailyGoalCard extends ConsumerStatefulWidget {
  const DailyGoalCard({super.key});

  @override
  ConsumerState<DailyGoalCard> createState() => _DailyGoalCardState();
}

class _DailyGoalCardState extends ConsumerState<DailyGoalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(dailyGoalStatsProvider);
    final ThemeMode themeMode = ref.watch(dashboardThemeModeProvider);
    final palette = TopperHubSurfacePalette.resolve(context, themeMode);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = palette.isDark;

    return statsAsync.when(
      data: (stats) {
        final done = stats.solvedToday >= stats.dailyTarget;
        final accent = done ? TopperHubColors.emerald : TopperHubColors.cyan;
        const secondaryAccent = TopperHubColors.indigo;
        const fireColor = TopperHubColors.amber;
        final radius = BorderRadius.circular(26);

        final waterFillTop = isDark
            ? Colors.white.withValues(alpha: 0.085)
            : Colors.white.withValues(alpha: 0.62);
        final waterFillBottom = isDark
            ? accent.withValues(alpha: 0.065)
            : accent.withValues(alpha: 0.055);
        final rimColor = isDark
            ? Colors.white.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.85);

        return AnimatedBuilder(
          animation: _glowController,
          builder: (context, _) {
            final t = reduceMotion ? 0.0 : _glowController.value * math.pi * 2;
            final orbX = 0.78 + math.cos(t) * 0.14;
            final orbY = -0.45 + math.sin(t) * 0.14;

            return ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        waterFillTop,
                        waterFillBottom,
                      ],
                    ),
                    border: Border.all(
                      color: done
                          ? TopperHubColors.emerald.withValues(alpha: 0.55)
                          : rimColor,
                      width: 1.25,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(
                          alpha: isDark ? 0.16 : 0.08,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Liquid top specular sheen
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: 36,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(
                                    alpha: isDark ? 0.11 : 0.45,
                                  ),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Drifting liquid glow
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(orbX, orbY),
                                radius: 0.9,
                                colors: [
                                  accent.withValues(
                                    alpha: isDark ? 0.22 : 0.12,
                                  ),
                                  secondaryAccent.withValues(
                                    alpha: isDark ? 0.10 : 0.05,
                                  ),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Daily goal',
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: fireColor.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: fireColor.withValues(alpha: 0.38),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.local_fire_department_rounded,
                                        size: 16,
                                        color: fireColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${stats.streakDays} day streak',
                                        style: TextStyle(
                                          color: isDark
                                              ? const Color(0xFFFDE68A)
                                              : const Color(0xFF92400E),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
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
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    end: stats.solvedToday.toDouble(),
                                  ),
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 500),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, _) => Text(
                                    '${value.round()}',
                                    style: TextStyle(
                                      color: palette.textPrimary,
                                      fontSize: 40,
                                      fontWeight: FontWeight.w800,
                                      height: 1,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    '/ ${stats.dailyTarget} questions today',
                                    style: TextStyle(
                                      color: palette.textSecondary,
                                      fontSize: 14,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(end: stats.progress),
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 550),
                              curve: Curves.easeOutCubic,
                              builder: (context, animatedProgress, _) =>
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: animatedProgress,
                                      minHeight: 8,
                                      backgroundColor: isDark
                                          ? Colors.white.withValues(alpha: 0.10)
                                          : const Color(0xFFE2E8F0),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        done
                                            ? TopperHubColors.emerald
                                            : TopperHubColors.sky,
                                      ),
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              done
                                  ? 'Goal reached. Great job today!'
                                  : '${stats.dailyTarget - stats.solvedToday} more to hit your goal',
                              style: TextStyle(
                                color: done
                                    ? (isDark
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF059669))
                                    : palette.textSecondary,
                                fontSize: 13,
                                fontWeight:
                                done ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.glassSurface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: palette.border),
            ),
            child: LinearProgressIndicator(
              color: TopperHubColors.cyan,
              backgroundColor: palette.surfaceElevated,
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}