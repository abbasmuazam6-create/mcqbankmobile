import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/topper_hub_theme.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../mcq/presentation/widgets/start_session_sheet.dart';
import '../../../mentor/tutorial.dart';
import '../../../vocabulary/word_of_the_day_card.dart';
import '../widgets/daily_goal_card.dart';

class _DashboardSnapshot {
  const _DashboardSnapshot({
    required this.totalQuestions,
    required this.dueMistakes,
    required this.upcomingBlocks,
  });

  final int totalQuestions;
  final int dueMistakes;
  final List<db.StudyBlock> upcomingBlocks;
}

final todayDashboardProvider = FutureProvider<_DashboardSnapshot>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final now = DateTime.now().toUtc();

  final questions = await database.select(database.questions).get();
  final mistakes = await database.select(database.mistakeEntries).get();
  final blocks = await database.select(database.studyBlocks).get();

  final dueCount = mistakes.where((m) => !m.nextReviewAt.isAfter(now)).length;

  final upcoming = blocks.where((b) => b.endAt.isAfter(now)).toList()
    ..sort((a, b) => a.startAt.compareTo(b.startAt));

  return _DashboardSnapshot(
    totalQuestions: questions.length,
    dueMistakes: dueCount,
    upcomingBlocks: upcoming.take(3).toList(),
  );
});

final pendingSyncCountProvider = StreamProvider<int>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database
      .select(database.syncQueueItems)
      .watch()
      .map((items) => items.length);
});

final lastSyncedAtProvider = StateProvider<DateTime?>((ref) => null);

enum _NextActionKind { download, mistakes, upcomingBlock, warmUp }

class _SmartNextAction {
  const _SmartNextAction({
    required this.kind,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.icon,
    required this.accentColor,
    required this.onTrigger,
  });

  final _NextActionKind kind;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTrigger;
}

class TodayDashboardScreen extends ConsumerStatefulWidget {
  const TodayDashboardScreen({super.key});

  @override
  ConsumerState<TodayDashboardScreen> createState() =>
      _TodayDashboardScreenState();
}

class _TodayDashboardScreenState extends ConsumerState<TodayDashboardScreen>
    with TickerProviderStateMixin {
  bool _signingOut = false;
  bool _syncing = false;

  late final AnimationController _entranceController;
  late final AnimationController _syncSpinController;
  late final AnimationController _waterController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _syncSpinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _waterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _syncSpinController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  void _toggleThemeMode() {
    HapticFeedback.selectionClick();
    final notifier = ref.read(dashboardThemeModeProvider.notifier);
    final current = ref.read(dashboardThemeModeProvider);
    notifier.state =
    current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> _sync() async {
    if (_syncing) return;
    HapticFeedback.selectionClick();
    setState(() => _syncing = true);
    _syncSpinController.repeat();

    try {
      await ref.read(syncEngineProvider).syncNow();
      ref.read(lastSyncedAtProvider.notifier).state = DateTime.now();
    } catch (_) {
      if (mounted) {
        final palette = TopperHubSurfacePalette.resolve(
          context,
          ref.read(dashboardThemeModeProvider),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: palette.surfaceElevated,
            content: Text(
              'Could not sync. Check your connection.',
              style: TextStyle(color: palette.textPrimary),
            ),
          ),
        );
      }
    } finally {
      ref.invalidate(todayDashboardProvider);
      if (mounted) {
        _syncSpinController.stop();
        _syncSpinController.reset();
        setState(() => _syncing = false);
      }
    }
  }

  Future<void> _onLogout() async {
    if (_signingOut) return;
    final palette = TopperHubSurfacePalette.resolve(
      context,
      ref.read(dashboardThemeModeProvider),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.border),
        ),
        title: Text(
          'Log out?',
          style: TextStyle(color: palette.textPrimary),
        ),
        content: Text(
          'Unsynced progress stays safely on this device until you sign in again.',
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: TopperHubColors.indigo,
              foregroundColor: Colors.white,
              minimumSize: const Size(100, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _signingOut = true);
    try {
      await ref.read(signOutUseCaseProvider)();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  void _openAccountSheet(
      int pendingSync,
      DateTime? lastSynced,
      TopperHubSurfacePalette palette,
      ThemeMode themeMode,
      ) {
    final authUser = ref.read(authStateChangesProvider).valueOrNull;
    final textTheme = Theme.of(context).textTheme;
    final isDark = themeMode == ThemeMode.dark;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: palette.avatarBg,
                    child: Text(
                      _initials(authUser?.name),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: palette.avatarFg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (authUser?.name ?? '').trim().isEmpty
                              ? 'Student'
                              : authUser!.name!,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          _syncSubtitle(pendingSync, lastSynced),
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: palette.border),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: TopperHubColors.indigo,
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: isDark ? TopperHubColors.amber : TopperHubColors.indigo,
                ),
                title: Text(
                  'Dark mode',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  isDark
                      ? 'Topper Hub dark theme active'
                      : 'Topper Hub light theme active',
                  style: TextStyle(color: palette.textSecondary),
                ),
                value: isDark,
                onChanged: (_) {
                  Navigator.pop(ctx);
                  _toggleThemeMode();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.sync_rounded, color: palette.textPrimary),
                title: Text(
                  'Sync study progress',
                  style: TextStyle(color: palette.textPrimary),
                ),
                subtitle: Text(
                  pendingSync == 0
                      ? 'Everything is backed up'
                      : '$pendingSync change${pendingSync == 1 ? '' : 's'} queued offline',
                  style: TextStyle(color: palette.textSecondary),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _sync();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.logout_rounded, color: AppColors.danger),
                title: Text(
                  'Log out',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _onLogout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  _SmartNextAction _resolveNextAction(_DashboardSnapshot snap) {
    final now = DateTime.now();

    if (snap.totalQuestions == 0) {
      return _SmartNextAction(
        kind: _NextActionKind.download,
        eyebrow: 'OFFLINE READY',
        title: 'Download your question bank',
        subtitle: 'Sync once so you can practice anywhere without internet.',
        ctaLabel: _syncing ? 'Syncing...' : 'Sync now',
        icon: Icons.cloud_download_rounded,
        accentColor: TopperHubColors.sky,
        onTrigger: _sync,
      );
    }

    if (snap.dueMistakes > 0) {
      final mins = (snap.dueMistakes * 1.2).ceil().clamp(3, 45);
      return _SmartNextAction(
        kind: _NextActionKind.mistakes,
        eyebrow: 'QUICK WIN',
        title:
        'Review ${snap.dueMistakes} due mistake${snap.dueMistakes == 1 ? '' : 's'}',
        subtitle: '~$mins min revision to clear your weak spots.',
        ctaLabel: 'Review now',
        icon: Icons.psychology_alt_rounded,
        accentColor: TopperHubColors.rose,
        onTrigger: () => startSession(
          context,
          title: 'Mistake Review',
          mistakes: true,
          defaultCount: 10,
        ),
      );
    }

    if (snap.upcomingBlocks.isNotEmpty) {
      final next = snap.upcomingBlocks.first;
      final localStart = next.startAt.toLocal();
      final diffMins = localStart.difference(now).inMinutes;

      if (diffMins <= 60) {
        final timing = diffMins <= 0
            ? 'In progress now'
            : 'Starts in $diffMins min (${_formatTime(localStart)})';
        return _SmartNextAction(
          kind: _NextActionKind.upcomingBlock,
          eyebrow: 'UPCOMING SESSION',
          title: next.title,
          subtitle:
          '$timing · ${next.endAt.difference(next.startAt).inMinutes} min',
          ctaLabel: 'Jump in',
          icon: Icons.bolt_rounded,
          accentColor: TopperHubColors.amber,
          onTrigger: () => context.go(AppRoutes.studyHub),
        );
      }
    }

    return _SmartNextAction(
      kind: _NextActionKind.warmUp,
      eyebrow: 'START HERE',
      title: 'Continue topic practice',
      subtitle: '${snap.totalQuestions} MCQs available offline.',
      ctaLabel: 'Start practice',
      icon: Icons.play_arrow_rounded,
      accentColor: TopperHubColors.cyan,
      onTrigger: () => context.go(AppRoutes.studyHub),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _initials(String? name) {
    final parts = (name ?? '').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _syncSubtitle(int pending, DateTime? lastSynced) {
    if (_syncing) return 'Syncing now...';
    if (pending > 0) {
      return '$pending change${pending == 1 ? '' : 's'} waiting to sync';
    }
    if (lastSynced == null) return 'All local progress saved';
    final mins = DateTime.now().difference(lastSynced).inMinutes;
    if (mins < 1) return 'Synced just now';
    if (mins < 60) return 'Synced ${mins}m ago';
    return 'Synced ${DateTime.now().difference(lastSynced).inHours}h ago';
  }

  String _formatTime(DateTime local) {
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatBlockDayAndTime(DateTime local) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final dayDiff = target.difference(today).inDays;

    final dayLabel = switch (dayDiff) {
      0 => 'Today',
      1 => 'Tomorrow',
      _ => '${local.day}/${local.month}',
    };
    return '$dayLabel · ${_formatTime(local)}';
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(todayDashboardProvider);
    final pendingSync = ref.watch(pendingSyncCountProvider).valueOrNull ?? 0;
    final lastSynced = ref.watch(lastSyncedAtProvider);
    final authUser = ref.watch(authStateChangesProvider).valueOrNull;
    final ThemeMode themeMode = ref.watch(dashboardThemeModeProvider);
    final palette = TopperHubSurfacePalette.resolve(context, themeMode);

    final firstName = (authUser?.name ?? '').trim().split(' ').first;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = themeMode == ThemeMode.dark;

    return TopperHubBackground(
      isDark: isDark,
      child: _WaterCausticsOverlay(
        controller: _waterController,
        isDark: isDark,
        reduceMotion: reduceMotion,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 76,
            titleSpacing: 16,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      _greeting(),
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _SyncStatusPill(
                      syncing: _syncing,
                      pendingCount: pendingSync,
                      palette: palette,
                      onTap: _sync,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  firstName.isEmpty ? 'Student' : firstName,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            actions: [
              TutorialTarget(
                id: 'theme_toggle',
                child: IconButton(
                tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
                onPressed: _toggleThemeMode,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: Tween<double>(begin: 0.85, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    key: ValueKey(isDark),
                    color: isDark ? TopperHubColors.amber : TopperHubColors.indigo,
                  ),
                ),
              ),
              ),
              IconButton(
                tooltip: 'Sync now',
                onPressed: _syncing ? null : _sync,
                icon: RotationTransition(
                  turns: _syncSpinController,
                  child: Icon(
                    Icons.sync_rounded,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _openAccountSheet(
                    pendingSync,
                    lastSynced,
                    palette,
                    themeMode,
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: palette.avatarBg,
                    child: Text(
                      _initials(authUser?.name),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: palette.avatarFg,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: dashAsync.when(
            data: (snap) {
              final nextAction = _resolveNextAction(snap);

              return RefreshIndicator(
                color: TopperHubColors.cyan,
                backgroundColor: palette.surfaceElevated,
                onRefresh: _sync,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 920;

                    final leftColumn = <Widget>[
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 0,
                        reduceMotion: reduceMotion,
                        child: _WaterSpotlightHero(
                          action: nextAction,
                          controller: _waterController,
                          palette: palette,
                          reduceMotion: reduceMotion,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 1,
                        reduceMotion: reduceMotion,
                        child: const WordOfTheDayCard(),
                      ),
                      const SizedBox(height: 22),
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 2,
                        reduceMotion: reduceMotion,
                        child: _WaterStudyModesGrid(
                          palette: palette,
                          onPractice: () => context.go(AppRoutes.studyHub),
                          onGames: () => context.push(AppRoutes.games),
                          onCustomTest: () => context.push(AppRoutes.testBuilder),
                          onMistakes: () => startSession(
                            context,
                            title: 'Mistake Review',
                            mistakes: true,
                            defaultCount: 10,
                          ),
                          onLeaderboard: () => context.push(AppRoutes.leaderboard),
                          onAnalytics: () => context.push('/analytics'),
                        ),
                      ),
                    ];

                    final rightColumn = <Widget>[
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 1,
                        reduceMotion: reduceMotion,
                        child: const DailyGoalCard(),
                      ),
                      const SizedBox(height: 14),
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 1,
                        reduceMotion: reduceMotion,
                        child: Row(
                          children: [
                            Expanded(
                              child: _WaterMetricTile(
                                label: 'Due mistakes',
                                value: snap.dueMistakes,
                                icon: Icons.psychology_alt_outlined,
                                accent: snap.dueMistakes > 0
                                    ? TopperHubColors.rose
                                    : TopperHubColors.emerald,
                                palette: palette,
                                reduceMotion: reduceMotion,
                                onTap: () => startSession(
                                  context,
                                  title: 'Mistake Review',
                                  mistakes: true,
                                  defaultCount: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _WaterMetricTile(
                                label: 'Offline bank',
                                value: snap.totalQuestions,
                                icon: Icons.offline_pin_outlined,
                                accent: TopperHubColors.cyan,
                                palette: palette,
                                reduceMotion: reduceMotion,
                                onTap: () => context.go(AppRoutes.studyHub),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _StaggeredEntrance(
                        controller: _entranceController,
                        index: 3,
                        reduceMotion: reduceMotion,
                        child: _WaterScheduleSection(
                          blocks: snap.upcomingBlocks,
                          formatDayAndTime: _formatBlockDayAndTime,
                          palette: palette,
                          onOpenPlanner: () => context.go('/planner'),
                        ),
                      ),
                    ];

                    return Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            isWide ? 24 : 16,
                            6,
                            isWide ? 24 : 16,
                            36,
                          ),
                          children: isWide
                              ? [
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                    children: leftColumn,
                                  ),
                                ),
                                const SizedBox(width: 22),
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                    children: rightColumn,
                                  ),
                                ),
                              ],
                            ),
                          ]
                              : [
                            ...leftColumn,
                            const SizedBox(height: 22),
                            ...rightColumn,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => _DashboardLoadingState(palette: palette),
            error: (e, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 40,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load dashboard: $e',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: TopperHubColors.indigo,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => ref.invalidate(todayDashboardProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Transparent Water Layer & Liquid Glass Components
// ---------------------------------------------------------------------------

class _WaterCausticsOverlay extends StatelessWidget {
  const _WaterCausticsOverlay({
    required this.controller,
    required this.isDark,
    required this.reduceMotion,
    required this.child,
  });

  final AnimationController controller;
  final bool isDark;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final t = reduceMotion ? 0.0 : controller.value * math.pi * 2;
                return CustomPaint(
                  painter: _WaterRipplesPainter(
                    phase: t,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _WaterRipplesPainter extends CustomPainter {
  const _WaterRipplesPainter({
    required this.phase,
    required this.isDark,
  });

  final double phase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseAlpha = isDark ? 0.075 : 0.055;
    final cyanPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = TopperHubColors.sky.withValues(alpha: baseAlpha);

    final indigoPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = TopperHubColors.indigo.withValues(alpha: baseAlpha * 0.9);

    for (var row = 0; row < 4; row++) {
      final yBase = size.height * (0.2 + row * 0.22);
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 24) {
        final normX = x / size.width;
        final wave = math.sin(normX * math.pi * 2.5 + phase + row * 1.1) * 14 +
            math.cos(normX * math.pi * 4.0 - phase * 0.7 + row) * 6;
        final py = yBase + wave;
        if (x == 0) {
          path.moveTo(x, py);
        } else {
          path.lineTo(x, py);
        }
      }
      canvas.drawPath(path, row.isEven ? cyanPaint : indigoPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaterRipplesPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.isDark != isDark;
  }
}

class _LiquidWaterSurface extends StatefulWidget {
  const _LiquidWaterSurface({
    super.key,
    required this.child,
    required this.isDark,
    this.accent = TopperHubColors.cyan,
    this.borderRadius = 26,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.minHeight,
  });

  final Widget child;
  final bool isDark;
  final Color accent;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double? minHeight;

  @override
  State<_LiquidWaterSurface> createState() => _LiquidWaterSurfaceState();
}

class _LiquidWaterSurfaceState extends State<_LiquidWaterSurface> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(widget.borderRadius);

    final waterFillTop = widget.isDark
        ? Colors.white.withValues(alpha: 0.085)
        : Colors.white.withValues(alpha: 0.62);
    final waterFillBottom = widget.isDark
        ? widget.accent.withValues(alpha: 0.065)
        : widget.accent.withValues(alpha: 0.055);
    final rimColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.85);
    final accentBorder = widget.accent.withValues(
      alpha: widget.isDark ? 0.34 : 0.28,
    );

    final content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          constraints: widget.minHeight != null
              ? BoxConstraints(minHeight: widget.minHeight!)
              : null,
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
              color: _pressed ? rimColor : accentBorder,
              width: 1.25,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accent.withValues(
                  alpha: widget.isDark ? 0.14 : 0.08,
                ),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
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
                            alpha: widget.isDark ? 0.11 : 0.45,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: widget.padding,
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );

    final scaled = AnimatedScale(
      scale: (!reduceMotion && _pressed) ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: content,
    );

    if (widget.onTap == null) return scaled;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap!();
      },
      child: scaled,
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.controller,
    required this.index,
    required this.reduceMotion,
    required this.child,
  });

  final AnimationController controller;
  final int index;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion) return child;
    final start = (index * 0.12).clamp(0.0, 0.6);
    final end = (start + 0.45).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({
    required this.syncing,
    required this.pendingCount,
    required this.palette,
    required this.onTap,
  });

  final bool syncing;
  final int pendingCount;
  final TopperHubSurfacePalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasPending = pendingCount > 0;
    final Color dotColor = syncing
        ? TopperHubColors.cyan
        : hasPending
        ? TopperHubColors.amber
        : TopperHubColors.emerald;

    final String label = syncing
        ? 'Syncing'
        : hasPending
        ? '$pendingCount queued'
        : 'Synced';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: dotColor.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: dotColor.withValues(alpha: 0.36)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterSpotlightHero extends StatelessWidget {
  const _WaterSpotlightHero({
    required this.action,
    required this.controller,
    required this.palette,
    required this.reduceMotion,
  });

  final _SmartNextAction action;
  final AnimationController controller;
  final TopperHubSurfacePalette palette;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = reduceMotion ? 0.0 : controller.value * math.pi * 2;
        return _LiquidWaterSurface(
          isDark: palette.isDark,
          accent: action.accentColor,
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              Positioned(
                right: -24 + math.cos(t) * 10,
                top: -24 + math.sin(t) * 10,
                child: IgnorePointer(
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          action.accentColor
                              .withValues(alpha: palette.isDark ? 0.25 : 0.16),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: action.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: action.accentColor.withValues(alpha: 0.36),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(action.icon, size: 13, color: action.accentColor),
                        const SizedBox(width: 6),
                        Text(
                          action.eyebrow,
                          style: TextStyle(
                            color: action.accentColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    action.title,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.45,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    action.subtitle,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: TopperHubColors.primaryCtaGradient,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: TopperHubColors.indigo.withValues(alpha: 0.32),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        action.onTrigger();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: Text(
                        action.ctaLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaterMetricTile extends StatelessWidget {
  const _WaterMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.palette,
    required this.reduceMotion,
    required this.onTap,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color accent;
  final TopperHubSurfacePalette palette;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _LiquidWaterSurface(
      isDark: palette.isDark,
      accent: accent,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, color: accent, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: value.toDouble()),
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => Text(
                    '${v.round()}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterStudyModesGrid extends StatelessWidget {
  const _WaterStudyModesGrid({
    required this.palette,
    required this.onPractice,
    required this.onGames,
    required this.onCustomTest,
    required this.onMistakes,
    required this.onLeaderboard,
    required this.onAnalytics,
  });

  final TopperHubSurfacePalette palette;
  final VoidCallback onPractice;
  final VoidCallback onGames;
  final VoidCallback onCustomTest;
  final VoidCallback onMistakes;
  final VoidCallback onLeaderboard;
  final VoidCallback onAnalytics;

  @override
  Widget build(BuildContext context) {
    final items = [
      (
      'Practice',
      'Topic MCQs',
      Icons.play_arrow_rounded,
      TopperHubColors.indigo,
      onPractice,
      ),
      (
      'Games',
      'Play and learn',
      Icons.sports_esports_rounded,
      TopperHubColors.amber,
      onGames,
      ),
      (
      'Create a test',
      'Step by step',
      Icons.tune_rounded,
      TopperHubColors.emerald,
      onCustomTest,
      ),
      (
      'Mistakes',
      'Weak spots',
      Icons.psychology_alt_outlined,
      TopperHubColors.rose,
      onMistakes,
      ),
      (
      'Leaderboard',
      'Your rank',
      Icons.emoji_events_rounded,
      TopperHubColors.violet,
      onLeaderboard,
      ),
      (
      'Stats',
      'Accuracy',
      Icons.bar_chart_rounded,
      TopperHubColors.cyan,
      onAnalytics,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Jump into study',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.45,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 98,
          ),
          itemBuilder: (context, index) {
            final (title, subtitle, icon, color, callback) = items[index];
            return _LiquidWaterSurface(
              key: title == 'Leaderboard'
                  ? TutorialController.instance.keyFor('home_leaderboard')
                  : null,
              isDark: palette.isDark,
              accent: color,
              borderRadius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: callback,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: color.withValues(alpha: 0.34)),
                    ),
                    child: Icon(icon, color: color, size: 21),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WaterScheduleSection extends StatelessWidget {
  const _WaterScheduleSection({
    required this.blocks,
    required this.formatDayAndTime,
    required this.palette,
    required this.onOpenPlanner,
  });

  final List<db.StudyBlock> blocks;
  final String Function(DateTime local) formatDayAndTime;
  final TopperHubSurfacePalette palette;
  final VoidCallback onOpenPlanner;

  static const _accents = [
    TopperHubColors.indigo,
    TopperHubColors.cyan,
    TopperHubColors.violet,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Up next',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.45,
                color: palette.textPrimary,
              ),
            ),
            TextButton(
              onPressed: onOpenPlanner,
              child: Text(
                'Planner',
                style: TextStyle(
                  color: palette.isDark
                      ? TopperHubColors.sky
                      : TopperHubColors.indigo,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (blocks.isEmpty)
          _LiquidWaterSurface(
            isDark: palette.isDark,
            accent: TopperHubColors.cyan,
            borderRadius: 22,
            padding: const EdgeInsets.all(16),
            onTap: onOpenPlanner,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: TopperHubColors.cyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: TopperHubColors.cyan,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No upcoming blocks',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to add a study block.',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.add_rounded, color: TopperHubColors.cyan),
              ],
            ),
          )
        else
          ...blocks.asMap().entries.map((entry) {
            final idx = entry.key;
            final b = entry.value;
            final accent = _accents[idx % _accents.length];
            final localStart = b.startAt.toLocal();
            final mins = b.endAt.difference(b.startAt).inMinutes;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LiquidWaterSurface(
                isDark: palette.isDark,
                accent: accent,
                borderRadius: 20,
                padding: const EdgeInsets.all(14),
                onTap: onOpenPlanner,
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(Icons.calendar_month_rounded, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatDayAndTime(localStart)} · $mins min',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: accent),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _DashboardLoadingState extends StatelessWidget {
  const _DashboardLoadingState({required this.palette});

  final TopperHubSurfacePalette palette;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        _loadingBlock(height: 164, radius: 28),
        const SizedBox(height: 14),
        _loadingBlock(height: 70, radius: 22),
        const SizedBox(height: 22),
        _loadingBlock(height: 98, radius: 22),
        const SizedBox(height: 12),
        _loadingBlock(height: 98, radius: 22),
      ],
    );
  }

  Widget _loadingBlock({
    required double height,
    required double radius,
    double? width,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: palette.surfaceElevated.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: palette.border),
        ),
      ),
    );
  }
}