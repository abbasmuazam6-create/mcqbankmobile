import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';

final formulaNotesStreamProvider = StreamProvider<List<db.CustomMcq>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return (database.select(database.customMcqs)
    ..where((t) => t.deckName.equals('Formula Notes')))
      .watch();
});

class FormulaNotesScreen extends ConsumerStatefulWidget {
  const FormulaNotesScreen({super.key});

  @override
  ConsumerState<FormulaNotesScreen> createState() => _FormulaNotesScreenState();
}

class _FormulaNotesScreenState extends ConsumerState<FormulaNotesScreen> {
  String _searchQuery = '';

  Future<void> _addFormulaNote() async {
    final subjectCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final detailCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Formula / Key Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject / Topic'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Formula or Rule Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: detailCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Expression / Key Point'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final subject = subjectCtrl.text.trim().isEmpty ? 'General' : subjectCtrl.text.trim();
    final title = titleCtrl.text.trim();
    final detail = detailCtrl.text.trim();
    subjectCtrl.dispose();
    titleCtrl.dispose();
    detailCtrl.dispose();

    if (saved != true || title.isEmpty) return;

    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);
    final id = 'note_${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toUtc();

    await database.transaction(() async {
      await database.into(database.customMcqs).insert(
        db.CustomMcqsCompanion.insert(
          id: id,
          deckName: 'Formula Notes',
          subject: subject,
          prompt: title,
          optionsJson: jsonEncode(const ['Note']),
          correctIndex: 0,
          memoryTrick: Value(detail.isEmpty ? null : detail),
          updatedAt: now,
        ),
      );

      await syncQueue.enqueue(
        entityType: 'custom_mcq',
        entityId: id,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'id': id,
          'deck_name': 'Formula Notes',
          'subject': subject,
          'prompt': title,
          'detail': detail,
          'updated_at': now.toIso8601String(),
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(formulaNotesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Formula & Revision Notes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addFormulaNote,
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search formulas, subjects or rules',
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: notesAsync.when(
              data: (notes) {
                final filtered = _searchQuery.isEmpty
                    ? notes
                    : notes.where((n) {
                  final haystack =
                  '${n.subject} ${n.prompt} ${n.memoryTrick ?? ''}'.toLowerCase();
                  return haystack.contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: _searchQuery.isEmpty
                        ? 'No notes yet'
                        : 'No notes match your search',
                    message: _searchQuery.isEmpty
                        ? 'Save formulas and key rules here for quick revision.'
                        : null,
                    actionLabel: _searchQuery.isEmpty ? 'Add first note' : null,
                    onAction: _searchQuery.isEmpty ? _addFormulaNote : null,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final item = filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          item.prompt,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.subject,
                                style: Theme.of(context).textTheme.labelSmall),
                            if (item.memoryTrick != null &&
                                item.memoryTrick!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(item.memoryTrick!),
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
          ),
        ],
      ),
    );
  }
}