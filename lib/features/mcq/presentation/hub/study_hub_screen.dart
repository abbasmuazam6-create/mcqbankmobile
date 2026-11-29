import '../../../mentor/tutorial.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/section_header.dart';
import '../curriculum/widgets/node_card.dart';
import '../providers/curriculum_providers.dart';
import '../providers/mcq_providers.dart';
import '../widgets/start_session_sheet.dart';

class StudyHubScreen extends ConsumerStatefulWidget {
  const StudyHubScreen({super.key});

  @override
  ConsumerState<StudyHubScreen> createState() => _StudyHubScreenState();
}

class _StudyHubScreenState extends ConsumerState<StudyHubScreen> {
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
    ref.invalidate(dueMistakesProvider);
    if (mounted) setState(() => _syncing = false);
  }

  @override
  Widget build(BuildContext context) {
    final dueMistakesAsync = ref.watch(dueMistakesProvider);
    final nodesAsync = ref.watch(allNodesProvider);
    final statsAsync = ref.watch(nodeStatsProvider);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study'),
        actions: [
          IconButton(
            icon: _syncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            tooltip: 'Sync content',
            onPressed: _syncing ? null : _sync,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _sync,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            // --- 1. Start right now -------------------------------------------
            const SectionHeader(title: 'Start now'),
            Row(
              children: [
                Expanded(
                  child: _QuickStartCard(
                    icon: Icons.play_circle_fill_rounded,
                    title: 'Practice',
                    subtitle: 'Mixed questions',
                    color: AppColors.brand,
                    onTap: () =>
                        startSession(context, title: 'Mixed practice'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TutorialTarget(
                    id: 'study_create_test',
                    child: _QuickStartCard(
                      icon: Icons.tune_rounded,
                      title: 'Custom test',
                      subtitle: 'Pick topics & time',
                      color: AppColors.warning,
                      onTap: () => context.push(AppRoutes.testBuilder),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            dueMistakesAsync.when(
              data: (mistakes) => _MistakeBankCard(
                dueCount: mistakes.length,
                onTap: () => startSession(
                  context,
                  title: 'Mistake Review',
                  mistakes: true,
                  defaultCount: 10,
                ),
              ),
              loading: () => const SizedBox(height: 72),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // --- 2. Pick a subject: Board -> ... -> Topic ---------------------
            const SizedBox(height: 24),
            nodesAsync.when(
              data: (nodes) => _LadderSection(
                index: NodeIndex(nodes),
                stats: statsAsync.valueOrNull ?? const {},
                onSync: _sync,
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => const Text('Could not load your path.'),
            ),

            // --- 3. Extras ------------------------------------------------------
            const SizedBox(height: 24),
            const SectionHeader(title: 'More'),
            _ToolTile(
              icon: Icons.emoji_events_rounded,
              title: 'Leaderboard',
              subtitle: 'See how you rank against other students',
              onTap: () => context.push(AppRoutes.leaderboard),
            ),
            _ToolTile(
              icon: Icons.sports_esports_rounded,
              title: 'Games',
              subtitle: 'Fun brain games to warm up',
              onTap: () => context.push(AppRoutes.games),
            ),
            _ToolTile(
              icon: Icons.video_library_outlined,
              title: 'Video lectures',
              subtitle: 'Watch and take notes',
              onTap: () => context.push('/study/videos'),
            ),
            _ToolTile(
              icon: Icons.menu_book_outlined,
              title: 'Revision notes',
              subtitle: 'Your quick-reference notes',
              onTap: () => context.push('/study/notes'),
            ),
            _ToolTile(
              icon: Icons.bookmarks_outlined,
              title: 'Saved questions',
              subtitle: 'Bookmarks and your own MCQs',
              onTap: () => context.push(AppRoutes.mcqVault),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _LadderSection extends StatelessWidget {
  const _LadderSection({
    required this.index,
    required this.stats,
    required this.onSync,
  });

  final NodeIndex index;
  final Map<String, NodeStats> stats;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final roots = index.roots;
    final scheme = Theme.of(context).colorScheme;

    if (roots.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.cloud_download_outlined, size: 36),
              const SizedBox(height: 10),
              const Text(
                'Your learning path is empty',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sync to download your boards, subjects and topics.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(160, 46)),
                onPressed: onSync,
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Choose your ${levelLabel(roots.first.level).toLowerCase()}',
        ),
        for (var i = 0; i < roots.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NodeCard(
              title: roots[i].title.isEmpty ? roots[i].id : roots[i].title,
              level: roots[i].level,
              colorIndex: i,
              stats: stats[roots[i].id] ?? const NodeStats(),
              childCount: index.childrenOf(roots[i].id).length,
              childLevel: index.childrenOf(roots[i].id).isEmpty
                  ? null
                  : index.childrenOf(roots[i].id).first.level,
              onTap: () {
                if (index.hasChildren(roots[i].id)) {
                  context.push(
                    '${AppRoutes.browse}?parent=${Uri.encodeComponent(roots[i].id)}',
                  );
                } else {
                  startSession(
                    context,
                    nodeId: roots[i].id,
                    title: roots[i].title,
                  );
                }
              },
            ),
          ),
      ],
    );
  }
}

class _QuickStartCard extends StatelessWidget {
  const _QuickStartCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MistakeBankCard extends StatelessWidget {
  const _MistakeBankCard({required this.dueCount, required this.onTap});

  final int dueCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasDue = dueCount > 0;

    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: hasDue
              ? AppColors.danger.withValues(alpha: 0.12)
              : AppColors.success.withValues(alpha: 0.12),
          child: Icon(
            hasDue ? Icons.psychology_alt_outlined : Icons.verified_outlined,
            color: hasDue ? AppColors.danger : AppColors.success,
          ),
        ),
        title: const Text(
          'Mistake bank',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          hasDue
              ? '$dueCount question${dueCount == 1 ? '' : 's'} due for review'
              : 'All caught up, nothing due',
        ),
        trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        onTap: onTap,
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(icon, color: scheme.onPrimaryContainer),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(subtitle),
          trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          onTap: onTap,
        ),
      ),
    );
  }
}
