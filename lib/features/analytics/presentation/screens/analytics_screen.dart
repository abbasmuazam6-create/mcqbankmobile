import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';

class _ChapterStat {
  _ChapterStat({required this.label});
  final String label;
  int total = 0;
  int correct = 0;
  double get accuracy => total == 0 ? 0 : (correct / total) * 100;
}

class _AnalyticsSummary {
  const _AnalyticsSummary({
    required this.totalAttempts,
    required this.correctAttempts,
    required this.totalTimeSec,
    required this.chapters,
  });

  final int totalAttempts;
  final int correctAttempts;
  final int totalTimeSec;
  final List<_ChapterStat> chapters;

  double get overallAccuracy =>
      totalAttempts == 0 ? 0 : (correctAttempts / totalAttempts) * 100;
}

final analyticsSummaryProvider = FutureProvider.autoDispose<_AnalyticsSummary>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final attempts = await database.select(database.attempts).get();
  final questions = await database.select(database.questions).get();
  final nodes = await database.select(database.curriculumNodes).get();

  final questionsById = {for (final q in questions) q.id: q};
  final nodeTitles = {for (final n in nodes) n.id: n.title};
  final byTopic = <String, _ChapterStat>{};

  var correctCount = 0;
  var totalTime = 0;

  for (final a in attempts) {
    if (a.isCorrect) correctCount += 1;
    totalTime += (a.timeTakenSec as num).toInt();

    final q = questionsById[a.questionId];
    final key = (q?.nodeId.isNotEmpty ?? false)
        ? q!.nodeId
        : ((q?.topicId.isNotEmpty ?? false) ? q!.topicId : 'General');
    final label = nodeTitles[key] ?? (key.isEmpty ? 'General' : key);

    final stat = byTopic.putIfAbsent(key, () => _ChapterStat(label: label));
    stat.total += 1;
    if (a.isCorrect) stat.correct += 1;
  }

  final sortedChapters = byTopic.values.toList()
    ..sort((a, b) => a.accuracy.compareTo(b.accuracy));

  return _AnalyticsSummary(
    totalAttempts: attempts.length,
    correctAttempts: correctCount,
    totalTimeSec: totalTime,
    chapters: sortedChapters,
  );
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  Color _accuracyColor(double pct) {
    if (pct >= 70) return AppColors.success;
    if (pct >= 40) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(analyticsSummaryProvider);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My progress'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(analyticsSummaryProvider),
          ),
        ],
      ),
      body: summaryAsync.when(
        data: (summary) {
          if (summary.totalAttempts == 0) {
            return const EmptyState(
              icon: Icons.insights_outlined,
              title: 'Your progress will appear here',
              message:
                  'Answer a few questions and you will see your accuracy and weak topics.',
            );
          }

          final acc = summary.overallAccuracy;
          final accColor = _accuracyColor(acc);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 104,
                        height: 104,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 104,
                              height: 104,
                              child: CircularProgressIndicator(
                                value: (acc / 100).clamp(0.0, 1.0),
                                strokeWidth: 9,
                                strokeCap: StrokeCap.round,
                                color: accColor,
                                backgroundColor: scheme.surfaceContainerHighest,
                              ),
                            ),
                            Text(
                              '${acc.toStringAsFixed(0)}%',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overall accuracy',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${summary.correctAttempts} correct out of ${summary.totalAttempts}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.task_alt,
                      label: 'Questions solved',
                      value: '${summary.totalAttempts}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.timer_outlined,
                      label: 'Practice time',
                      value: '${(summary.totalTimeSec / 60).round()} min',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Focus on these first'),
              for (final c in summary.chapters)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text(
                                '${c.accuracy.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _accuracyColor(c.accuracy),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: (c.accuracy / 100).clamp(0.0, 1.0),
                              minHeight: 7,
                              color: _accuracyColor(c.accuracy),
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${c.correct} of ${c.total} correct',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
