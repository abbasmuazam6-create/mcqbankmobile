import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';

class _MistakeItem {
  const _MistakeItem({
    required this.entry,
    required this.question,
    required this.options,
  });

  final db.MistakeEntry entry;
  final db.Question question;
  final List<String> options;
}

final mistakeBankItemsProvider = FutureProvider<List<_MistakeItem>>((ref) async {
  final database = ref.watch(appDatabaseProvider);
  final entries = await (database.select(database.mistakeEntries)
    ..orderBy([(t) => OrderingTerm.asc(t.nextReviewAt)]))
      .get();

  if (entries.isEmpty) return const [];

  final questions = await database.select(database.questions).get();
  final questionMap = {for (final q in questions) q.id: q};

  final items = <_MistakeItem>[];
  for (final entry in entries) {
    final q = questionMap[entry.questionId];
    if (q == null) continue;

    final rawOptions = jsonDecode(q.optionsJson) as List<dynamic>;
    final options = rawOptions.map((e) => e.toString()).toList();
    items.add(_MistakeItem(entry: entry, question: q, options: options));
  }
  return items;
});

class MistakeBankScreen extends ConsumerStatefulWidget {
  const MistakeBankScreen({super.key});

  @override
  ConsumerState<MistakeBankScreen> createState() => _MistakeBankScreenState();
}

class _MistakeBankScreenState extends ConsumerState<MistakeBankScreen> {
  bool _dueOnly = false;
  final Map<String, int> _selectedChoice = {};
  final Set<String> _revealedIds = {};

  Future<void> _markResolved(String questionId) async {
    final database = ref.read(appDatabaseProvider);
    await (database.delete(database.mistakeEntries)
      ..where((t) => t.questionId.equals(questionId)))
        .go();
    _selectedChoice.remove(questionId);
    _revealedIds.remove(questionId);
    ref.invalidate(mistakeBankItemsProvider);
  }

  Future<void> _pushBackReview(db.MistakeEntry entry) async {
    final database = ref.read(appDatabaseProvider);
    final nextDate = DateTime.now().toUtc().add(const Duration(days: 2));
    await (database.update(database.mistakeEntries)
      ..where((t) => t.questionId.equals(entry.questionId)))
        .write(
      db.MistakeEntriesCompanion(
        wrongCount: Value(entry.wrongCount + 1),
        nextReviewAt: Value(nextDate),
      ),
    );
    _revealedIds.remove(entry.questionId);
    ref.invalidate(mistakeBankItemsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(mistakeBankItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mistake Bank'),
        actions: [
          FilterChip(
            label: const Text('Due Only'),
            selected: _dueOnly,
            onSelected: (v) => setState(() => _dueOnly = v),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: itemsAsync.when(
        data: (allItems) {
          final now = DateTime.now().toUtc();
          final items = _dueOnly
              ? allItems.where((i) => !i.entry.nextReviewAt.isAfter(now)).toList()
              : allItems;

          if (items.isEmpty) {
            return const Center(
              child: Text('No mistake entries in this view.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final q = item.question;
              final picked = _selectedChoice[q.id];
              final revealed = _revealedIds.contains(q.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Missed ${item.entry.wrongCount}x',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            q.difficulty.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.prompt,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 10),
                      RadioGroup<int>(
                        groupValue: picked,
                        onChanged: (val) {
                          if (val == null) return;
                          setState(() {
                            _selectedChoice[q.id] = val;
                            _revealedIds.add(q.id);
                          });
                        },
                        child: Column(
                          children: [
                            for (var i = 0; i < item.options.length; i++)
                              RadioListTile<int>(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                value: i,
                                title: Text(item.options[i]),
                              ),
                          ],
                        ),
                      ),
                      if (revealed) ...[
                        const Divider(),
                        Text(
                          'Correct: ${item.options.isNotEmpty && q.correctIndex < item.options.length ? item.options[q.correctIndex] : 'Option ${q.correctIndex + 1}'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (q.explanation.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(q.explanation),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pushBackReview(item.entry),
                                child: const Text('Review in 2d'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => _markResolved(q.id),
                                child: const Text('Mastered'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}