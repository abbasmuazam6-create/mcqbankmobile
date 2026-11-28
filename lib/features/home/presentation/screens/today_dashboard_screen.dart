import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../widgets/daily_goal_card.dart';

class _DashboardSnapshot {
  const _DashboardSnapshot({
    required this.totalQuestions,
    required this.dueMistakes,
    required this.pendingSyncCount,
    required this.upcomingBlocks,
    required this.sampleQuestions,
  });

  final int totalQuestions;
  final int dueMistakes;
  final int pendingSyncCount;
  final List<db.StudyBlock> upcomingBlocks;
  final List<db.Question> sampleQuestions;
}

final todayDashboardProvider = FutureProvider<_DashboardSnapshot>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final now = DateTime.now().toUtc();

  final questions = await database.select(database.questions).get();
  final mistakes = await database.select(database.mistakeEntries).get();
  final queueItems = await database.select(database.syncQueueItems).get();
  final blocks = await database.select(database.studyBlocks).get();

  final dueCount = mistakes.where((m) => !m.nextReviewAt.isAfter(now)).length;
  blocks.sort((a, b) => a.startAt.compareTo(b.startAt));

  return _DashboardSnapshot(
    totalQuestions: questions.length,
    dueMistakes: dueCount,
    pendingSyncCount: queueItems.length,
    upcomingBlocks: blocks.take(3).toList(),
    sampleQuestions: questions.take(5).toList(),
  );
});

class TodayDashboardScreen extends ConsumerStatefulWidget {
  const TodayDashboardScreen({super.key});

  @override
  ConsumerState<TodayDashboardScreen> createState() => _TodayDashboardScreenState();
}

class _TodayDashboardScreenState extends ConsumerState<TodayDashboardScreen> {
  bool _signingOut = false;
  bool _syncing = false;

  Future<void> _sync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      await ref.read(syncEngineProvider).syncNow();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sync. Check your connection.')),
        );
      }
    }
    ref.invalidate(todayDashboardProvider);
    if (mounted) setState(() => _syncing = false);
  }

  Future<void> _onLogout() async {
    if (_signingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Unsynced progress stays on this device until you sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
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

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(todayDashboardProvider);
    final authUser = ref.watch(authStateChangesProvider).valueOrNull;
    final firstName = (authUser?.name ?? '').trim().split(' ').first;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _greeting(),
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Text(
              firstName.isEmpty ? 'Student' : firstName,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            tooltip: 'Sync now',
            onPressed: _syncing ? null : _sync,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _signingOut ? null : _onLogout,
          ),
        ],
      ),
      body: dashAsync.when(
        data: (snap) => RefreshIndicator(
          onRefresh: _sync,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              const DailyGoalCard(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Due mistakes',
                      value: '${snap.dueMistakes}',
                      icon: Icons.psychology_alt_outlined,
                      color: snap.dueMistakes > 0
                          ? AppColors.danger
                          : AppColors.success,
                      onTap: () => context.push(
                        '${AppRoutes.mcqPractice}?mode=mistakes&title=Mistake%20Review',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Questions offline',
                      value: '${snap.totalQuestions}',
                      icon: Icons.offline_pin_outlined,
                      color: AppColors.brand,
                      onTap: () => context.push(AppRoutes.mcqPractice),
                    ),
                  ),
                ],
              ),
              if (snap.totalQuestions == 0) ...[
                const SizedBox(height: 14),
                Card(
                  color: scheme.primaryContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.cloud_download_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                    title: Text(
                      'Download your questions',
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Tap to sync so you can practice offline.',
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                    onTap: _sync,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Jump in',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.95,
                children: [
                  _ActionTile(
                    icon: Icons.play_arrow_rounded,
                    label: 'Practice',
                    color: AppColors.brand,
                    onTap: () => context.push(AppRoutes.mcqPractice),
                  ),
                  _ActionTile(
                    icon: Icons.timer_outlined,
                    label: 'Exam',
                    color: AppColors.warning,
                    onTap: () => context.push(AppRoutes.examSimulator),
                  ),
                  _ActionTile(
                    icon: Icons.tune,
                    label: 'Custom test',
                    color: AppColors.accent,
                    onTap: () => context.push(AppRoutes.testBuilder),
                  ),
                  _ActionTile(
                    icon: Icons.video_library_outlined,
                    label: 'Videos',
                    color: const Color(0xFFEC4899),
                    onTap: () => context.push('/study/videos'),
                  ),
                  _ActionTile(
                    icon: Icons.bookmarks_outlined,
                    label: 'Vault',
                    color: const Color(0xFF8B5CF6),
                    onTap: () => context.push(AppRoutes.mcqVault),
                  ),
                  _ActionTile(
                    icon: Icons.bar_chart_rounded,
                    label: 'Analytics',
                    color: const Color(0xFF0EA5E9),
                    onTap: () => context.push('/analytics'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Up next',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/planner'),
                    child: const Text('Planner'),
                  ),
                ],
              ),
              if (snap.upcomingBlocks.isEmpty)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_available_outlined),
                    title: const Text('Nothing scheduled'),
                    subtitle: const Text('Plan a study session in the Planner.'),
                    onTap: () => context.go('/planner'),
                  ),
                )
              else
                ...snap.upcomingBlocks.map(
                  (b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            Icons.schedule,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          b.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${b.startAt.toLocal().hour.toString().padLeft(2, '0')}:'
                          '${b.startAt.toLocal().minute.toString().padLeft(2, '0')}'
                          ' · ${b.endAt.difference(b.startAt).inMinutes} min',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go('/planner'),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    snap.pendingSyncCount == 0
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    snap.pendingSyncCount == 0
                        ? 'All progress synced'
                        : '${snap.pendingSyncCount} change${snap.pendingSyncCount == 1 ? '' : 's'} waiting to sync',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
