import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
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

  Future<void> _onLogout() async {
    if (_signingOut) return;
    setState(() => _signingOut = true);

    try {
      await ref.read(signOutUseCaseProvider)();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _signingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(todayDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TopperHub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync now',
            onPressed: () async {
              await ref.read(syncEngineProvider).syncNow();
              ref.invalidate(todayDashboardProvider);
            },
          ),
          IconButton(
            icon: _signingOut
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: _signingOut ? null : _onLogout,
          ),
        ],
      ),
      body: dashAsync.when(
        data: (snap) => RefreshIndicator(
          onRefresh: () async {
            await ref.read(syncEngineProvider).syncNow();
            ref.invalidate(todayDashboardProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DailyGoalCard(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Due Mistakes',
                      value: '${snap.dueMistakes}',
                      icon: Icons.psychology_alt_outlined,
                      onTap: () => context.push('/study/mistakes'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Offline Bank',
                      value: '${snap.totalQuestions} Qs',
                      icon: Icons.offline_pin_outlined,
                      onTap: () => context.push(AppRoutes.mcqPractice),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Questions (${snap.totalQuestions})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.mcqPractice),
                    child: const Text('Practice All'),
                  ),
                ],
              ),
              if (snap.sampleQuestions.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.quiz_outlined),
                    title: Text('No questions loaded yet'),
                    subtitle: Text('Tap Sync above or pull down to fetch questions.'),
                  ),
                )
              else
                ...snap.sampleQuestions.map(
                      (q) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: Text(
                        q.prompt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('Tap to practice'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.mcqPractice),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.play_arrow, size: 18),
                    label: const Text('Practice MCQs'),
                    onPressed: () => context.push(AppRoutes.mcqPractice),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: const Text('Exam Simulator'),
                    onPressed: () => context.push(AppRoutes.examSimulator),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 18),
                    label: const Text('Custom Test'),
                    onPressed: () => context.push(AppRoutes.testBuilder),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.video_library_outlined, size: 18),
                    label: const Text('Video Lectures'),
                    onPressed: () => context.push('/study/videos'),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.bookmarks_outlined, size: 18),
                    label: const Text('Offline Vault'),
                    onPressed: () => context.push(AppRoutes.mcqVault),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.bar_chart_outlined, size: 18),
                    label: const Text('Analytics'),
                    onPressed: () => context.push('/analytics'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today\'s Study Blocks',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () => context.go('/planner'),
                    child: const Text('Open Planner'),
                  ),
                ],
              ),
              if (snap.upcomingBlocks.isEmpty)
                const Card(
                  child: ListTile(
                    title: Text('No blocks scheduled for today'),
                    subtitle: Text('Open Planner to schedule a focused session.'),
                  ),
                )
              else
                ...snap.upcomingBlocks.map(
                      (b) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.schedule),
                      title: Text(b.title),
                      subtitle: Text(b.actionTargetId),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.mcqPractice),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(
                    snap.pendingSyncCount == 0
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined,
                  ),
                  title: Text(
                    snap.pendingSyncCount == 0
                        ? 'All offline progress synced'
                        : '${snap.pendingSyncCount} items waiting to sync',
                  ),
                  subtitle: const Text('Pull down anytime to sync deltas'),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}