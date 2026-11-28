import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/option_tile.dart';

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
        title: const Text('Mistake bank'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: const Text('Due now'),
              selected: _dueOnly,
              onSelected: (v) => setState(() => _dueOnly = v),
            ),
          ),
        ],
      ),
      body: itemsAsync.when(
        data: (allItems) {
          final now = DateTime.now().toUtc();
          final items = _dueOnly
              ? allItems.where((i) => !i.entry.nextReviewAt.isAfter(now)).toList()
              : allItems;

          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.verified_outlined,
              title: _dueOnly ? 'Nothing due right now' : 'No mistakes yet',
              message: _dueOnly
                  ? 'Come back later. Questions return here when they are due.'
                  : 'Questions you get wrong are saved here so you can master them.',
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Missed ${item.entry.wrongCount}x',
                              style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < item.options.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OptionTile(
                            index: i,
                            text: item.options[i],
                            selected: picked == i,
                            revealed: revealed,
                            isCorrectOption: i == q.correctIndex,
                            onTap: revealed
                                ? null
                                : () => setState(() {
                                      _selectedChoice[q.id] = i;
                                      _revealedIds.add(q.id);
                                    }),
                          ),
                        ),
                      if (revealed) ...[
                        if (q.explanation.isNotEmpty) ...[
                          Text(q.explanation),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _pushBackReview(item.entry),
                                child: const Text('Ask again in 2 days'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => _markResolved(q.id),
                                child: const Text('I got it'),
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