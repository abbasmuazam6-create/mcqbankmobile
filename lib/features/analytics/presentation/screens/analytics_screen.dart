import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';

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

final analyticsSummaryProvider = FutureProvider<_AnalyticsSummary>((ref) async {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(analyticsSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(analyticsSummaryProvider),
          ),
        ],
      ),
      body: summaryAsync.when(
        data: (summary) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Accuracy',
                    value: '${summary.overallAccuracy.toStringAsFixed(1)}%',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: 'Solved MCQs',
                    value: '${summary.totalAttempts}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MetricCard(
              label: 'Total Practice Time',
              value: '${(summary.totalTimeSec / 60).toStringAsFixed(1)} min',
            ),
            const SizedBox(height: 20),
            Text(
              'Weakest Topics First',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (summary.chapters.isEmpty)
              const Text('Complete practice or exam sessions to see topic breakdown.')
            else
              ...summary.chapters.map(
                    (c) => Card(
                  child: ListTile(
                    title: Text(c.label),
                    subtitle: Text('${c.correct}/${c.total} correct'),
                    trailing: Text('${c.accuracy.toStringAsFixed(0)}%'),
                  ),
                ),
              ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}