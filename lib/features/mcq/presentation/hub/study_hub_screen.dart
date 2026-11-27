import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers/core_providers.dart';
import '../providers/mcq_providers.dart';

final curriculumNodesProvider = FutureProvider<List<CurriculumNode>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.curriculumNodes)
    ..where((n) => n.status.equals('active')))
      .get();
});

class StudyHubScreen extends ConsumerWidget {
  const StudyHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueMistakesAsync = ref.watch(dueMistakesProvider);
    final nodesAsync = ref.watch(curriculumNodesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MCQ & Study Hubs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync Content',
            onPressed: () async {
              await ref.read(syncEngineProvider).syncNow();
              ref.invalidate(dueMistakesProvider);
              ref.invalidate(curriculumNodesProvider);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _HubActionCard(
                  icon: Icons.play_circle_outline,
                  title: 'Practice Mode',
                  subtitle: 'Instant feedback & notes',
                  onTap: () => context.push(AppRoutes.mcqPractice),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HubActionCard(
                  icon: Icons.bolt,
                  title: '5-Min Sprint',
                  subtitle: '10 rapid questions',
                  onTap: () => context.push('${AppRoutes.mcqPractice}?limit=10'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          dueMistakesAsync.when(
            data: (mistakes) => Card(
              child: ListTile(
                leading: const Icon(Icons.auto_fix_high),
                title: const Text('Automatic Mistake Bank'),
                subtitle: Text(
                  mistakes.isEmpty
                      ? 'All caught up! No due retries.'
                      : '${mistakes.length} question(s) due for spaced-repetition retry',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('${AppRoutes.mcqPractice}?mode=mistakes'),
              ),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 20),
          Text(
            'Curriculum Subjects & Chapters',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          nodesAsync.when(
            data: (nodes) {
              if (nodes.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No subjects synced yet. Tap the sync icon above.'),
                  ),
                );
              }
              return Column(
                children: nodes.map((node) {
                  return Card(
                    child: ListTile(
                      title: Text(node.title.isEmpty ? node.id : node.title),
                      subtitle: Text(node.level.toUpperCase()),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        '${AppRoutes.mcqPractice}?nodeId=${Uri.encodeComponent(node.id)}',
                      ),
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Text('Error loading nodes: $err'),
          ),
        ],
      ),
    );
  }
}

class _HubActionCard extends StatelessWidget {
  const _HubActionCard({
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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}