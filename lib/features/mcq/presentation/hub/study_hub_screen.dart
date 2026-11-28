import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../providers/mcq_providers.dart';

final curriculumNodesProvider = FutureProvider<List<CurriculumNode>>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await (db.select(db.curriculumNodes)
        ..where((n) => n.status.equals('active')))
      .get();
  rows.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  return rows;
});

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
    ref.invalidate(curriculumNodesProvider);
    if (mounted) setState(() => _syncing = false);
  }

  @override
  Widget build(BuildContext context) {
    final dueMistakesAsync = ref.watch(dueMistakesProvider);
    final nodesAsync = ref.watch(curriculumNodesProvider);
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
            Text(
              'What would you like to practice?',
              style: textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),

            // --- Quick start -------------------------------------------------
            Row(
              children: [
                Expanded(
                  child: _QuickStartCard(
                    icon: Icons.play_arrow_rounded,
                    title: 'Practice',
                    subtitle: 'Mixed questions',
                    color: AppColors.brand,
                    onTap: () => context.push(AppRoutes.mcqPractice),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickStartCard(
                    icon: Icons.bolt_rounded,
                    title: 'Quick sprint',
                    subtitle: '10 questions',
                    color: AppColors.warning,
                    onTap: () => context.push(
                      '${AppRoutes.mcqPractice}?limit=10&title=Quick%20sprint',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            dueMistakesAsync.when(
              data: (mistakes) => _MistakeBankCard(
                dueCount: mistakes.length,
                onTap: () => context.push(
                  '${AppRoutes.mcqPractice}?mode=mistakes&title=Mistake%20Review',
                ),
              ),
              loading: () => const SizedBox(height: 72),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // --- Subjects ----------------------------------------------------
            const SizedBox(height: 24),
            Text(
              'Subjects',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            nodesAsync.when(
              data: (nodes) => _SubjectGrid(nodes: nodes, onSync: _sync),
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text('Could not load subjects: $err'),
            ),

            // --- More tools --------------------------------------------------
            const SizedBox(height: 24),
            Text(
              'More ways to study',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            _ToolTile(
              icon: Icons.timer_outlined,
              title: 'Exam simulator',
              subtitle: 'Timed test under real exam conditions',
              onTap: () => context.push(AppRoutes.examSimulator),
            ),
            _ToolTile(
              icon: Icons.tune,
              title: 'Custom test builder',
              subtitle: 'Choose topics, difficulty and length',
              onTap: () => context.push(AppRoutes.testBuilder),
            ),
            _ToolTile(
              icon: Icons.video_library_outlined,
              title: 'Video lectures',
              subtitle: 'Watch and take timestamp notes',
              onTap: () => context.push('/study/videos'),
            ),
            _ToolTile(
              icon: Icons.menu_book_outlined,
              title: 'Formula & revision notes',
              subtitle: 'Your quick-reference notes',
              onTap: () => context.push('/study/notes'),
            ),
            _ToolTile(
              icon: Icons.bookmarks_outlined,
              title: 'Offline vault',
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

class _SubjectGrid extends StatelessWidget {
  const _SubjectGrid({required this.nodes, required this.onSync});

  final List<CurriculumNode> nodes;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final subjects = nodes
        .where((n) =>
            n.level.toLowerCase() == 'subject' ||
            n.parentId == null ||
            n.parentId!.isEmpty)
        .toList();

    if (subjects.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.cloud_download_outlined, size: 36),
              const SizedBox(height: 10),
              const Text(
                'No subjects downloaded yet',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sync to download your curriculum.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: onSync,
                icon: const Icon(Icons.sync),
                label: const Text('Sync now'),
              ),
            ],
          ),
        ),
      );
    }

    int chapterCount(String subjectId) =>
        nodes.where((n) => n.parentId == subjectId).length;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: subjects.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, i) {
        final subject = subjects[i];
        final color = AppColors.forIndex(i);
        final title = subject.title.isEmpty ? subject.id : subject.title;
        final chapters = chapterCount(subject.id);

        return Material(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => context.push(
              '/study/curriculum?subjectId=${Uri.encodeComponent(subject.id)}',
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      title.isEmpty ? '?' : title[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chapters == 0
                        ? 'Tap to practice'
                        : '$chapters chapter${chapters == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
