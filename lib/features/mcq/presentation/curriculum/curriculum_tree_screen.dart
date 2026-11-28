import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';

final curriculumNodesStreamProvider = StreamProvider<List<db.CurriculumNode>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return database.select(database.curriculumNodes).watch();
});

class CurriculumTreeScreen extends ConsumerStatefulWidget {
  const CurriculumTreeScreen({super.key, this.initialSubjectId});

  final String? initialSubjectId;

  @override
  ConsumerState<CurriculumTreeScreen> createState() => _CurriculumTreeScreenState();
}

class _CurriculumTreeScreenState extends ConsumerState<CurriculumTreeScreen> {
  String? _selectedSubjectId;

  @override
  void initState() {
    super.initState();
    _selectedSubjectId = widget.initialSubjectId;
  }

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(curriculumNodesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chapters & Topics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync curriculum',
            onPressed: () => ref.read(syncEngineProvider).syncNow(),
          ),
        ],
      ),
      body: nodesAsync.when(
        data: (nodes) {
          final activeNodes = nodes
              .where((n) => n.status.toLowerCase() != 'archived')
              .toList()
            ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

          if (activeNodes.isEmpty) {
            return const Center(
              child: Text('No curriculum nodes synced yet. Tap sync above.'),
            );
          }

          final subjects = activeNodes
              .where((n) =>
          n.level.toLowerCase() == 'subject' ||
              n.parentId == null ||
              n.parentId!.isEmpty)
              .toList();

          final currentSubjectId = _selectedSubjectId ??
              (subjects.isNotEmpty ? subjects.first.id : null);

          final chapters = activeNodes
              .where((n) =>
          n.parentId == currentSubjectId &&
              n.level.toLowerCase() != 'topic')
              .toList();

          final topicsByParent = <String, List<db.CurriculumNode>>{};
          for (final n in activeNodes) {
            if (n.level.toLowerCase() == 'topic' && n.parentId != null) {
              topicsByParent.putIfAbsent(n.parentId!, () => []).add(n);
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (subjects.isNotEmpty) ...[
                Text(
                  'Subjects',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: subjects.map((subj) {
                      final selected = subj.id == currentSubjectId;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: selected,
                          label: Text(subj.title.isEmpty ? subj.id : subj.title),
                          onSelected: (_) =>
                              setState(() => _selectedSubjectId = subj.id),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (currentSubjectId != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: FilledButton.icon(
                    onPressed: () {
                      final subject = subjects
                          .where((n) => n.id == currentSubjectId)
                          .firstOrNull;
                      final name = subject?.title ?? '';
                      context.push(
                        '${AppRoutes.mcqPractice}?nodeId=${Uri.encodeComponent(currentSubjectId)}&title=${Uri.encodeComponent(name)}',
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Practice entire subject'),
                  ),
                ),
              if (chapters.isEmpty)
                const Card(
                  child: ListTile(
                    title: Text('No chapters under this subject'),
                    subtitle: Text('Start practice directly for the selected subject.'),
                  ),
                )
              else
                ...chapters.map((chapter) {
                  final topics = topicsByParent[chapter.id] ?? const [];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ExpansionTile(
                      title: Text(
                        chapter.title.isEmpty ? chapter.id : chapter.title,
                      ),
                      subtitle: Text(
                        '${topics.length} topic${topics.length == 1 ? '' : 's'}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_circle_outline),
                        tooltip: 'Practice Chapter',
                        onPressed: () => context.push(
                          '${AppRoutes.mcqPractice}?nodeId=${Uri.encodeComponent(chapter.id)}&title=${Uri.encodeComponent(chapter.title)}',
                        ),
                      ),
                      children: [
                        ListTile(
                          leading: const Icon(Icons.quiz_outlined),
                          title: const Text('Practice All Chapter MCQs'),
                          onTap: () => context.push(
                            '${AppRoutes.mcqPractice}?nodeId=${Uri.encodeComponent(chapter.id)}&title=${Uri.encodeComponent(chapter.title)}',
                          ),
                        ),
                        ...topics.map(
                              (topic) => ListTile(
                            leading: const Icon(Icons.topic_outlined),
                            title: Text(
                              topic.title.isEmpty ? topic.id : topic.title,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(
                              '${AppRoutes.mcqPractice}?nodeId=${Uri.encodeComponent(topic.id)}&title=${Uri.encodeComponent(topic.title)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}