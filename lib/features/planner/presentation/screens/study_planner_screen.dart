import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';

final studyBlocksProvider = StreamProvider<List<db.StudyBlock>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return (database.select(database.studyBlocks)
    ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
      .watch();
});

class StudyPlannerScreen extends ConsumerStatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  ConsumerState<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends ConsumerState<StudyPlannerScreen> {
  final Set<String> _completedIds = {};

  Future<void> _addStudyBlock() async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: 'general');
    var targetMinutes = 45;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Study Block'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Topic / Task'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: 'Target Node / Focus'),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Target Duration'),
                  Text('$targetMinutes min'),
                ],
              ),
              Slider(
                min: 15,
                max: 180,
                divisions: 11,
                value: targetMinutes.toDouble(),
                label: '$targetMinutes min',
                onChanged: (v) => setDialogState(() => targetMinutes = v.round()),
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
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    final title = titleCtrl.text.trim();
    final actionTargetId = targetCtrl.text.trim().isEmpty ? 'general' : targetCtrl.text.trim();
    titleCtrl.dispose();
    targetCtrl.dispose();

    if (confirmed != true || title.isEmpty) return;

    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);
    final id = 'blk_${DateTime.now().microsecondsSinceEpoch}';
    final startAt = DateTime.now().toUtc();
    final endAt = startAt.add(Duration(minutes: targetMinutes));

    await database.transaction(() async {
      await database.into(database.studyBlocks).insert(
        db.StudyBlocksCompanion.insert(
          id: id,
          title: title,
          startAt: startAt,
          endAt: endAt,
          actionType: 'practice',
          actionTargetId: actionTargetId,
          updatedAt: startAt,
          isSynced: const Value(false),
        ),
      );

      await syncQueue.enqueue(
        entityType: 'study_block',
        entityId: id,
        operation: 'upsert',
        payloadJson: jsonEncode({
          'id': id,
          'title': title,
          'start_at': startAt.toIso8601String(),
          'end_at': endAt.toIso8601String(),
          'action_type': 'practice',
          'action_target_id': actionTargetId,
          'updated_at': startAt.toIso8601String(),
        }),
      );
    });
  }

  void _toggleComplete(String id) {
    setState(() {
      if (_completedIds.contains(id)) {
        _completedIds.remove(id);
      } else {
        _completedIds.add(id);
      }
    });
  }

  Future<void> _deleteBlock(db.StudyBlock block) async {
    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);

    await database.transaction(() async {
      await (database.delete(database.studyBlocks)
        ..where((t) => t.id.equals(block.id)))
          .go();

      await syncQueue.enqueue(
        entityType: 'study_block',
        entityId: block.id,
        operation: 'delete',
        payloadJson: jsonEncode({'id': block.id}),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final blocksAsync = ref.watch(studyBlocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () => ref.read(syncEngineProvider).syncNow(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStudyBlock,
        icon: const Icon(Icons.add),
        label: const Text('Add Block'),
      ),
      body: blocksAsync.when(
        data: (blocks) => blocks.isEmpty
            ? const Center(child: Text('No study blocks scheduled yet.'))
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: blocks.length,
          itemBuilder: (context, index) {
            final block = blocks[index];
            final isDone = _completedIds.contains(block.id);
            final durationMin =
            block.endAt.difference(block.startAt).inMinutes.clamp(1, 999);

            return Card(
              child: ListTile(
                leading: Checkbox(
                  value: isDone,
                  onChanged: (_) => _toggleComplete(block.id),
                ),
                title: Text(
                  block.title,
                  style: TextStyle(
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  '${block.actionTargetId} · $durationMin min',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      block.isSynced
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off,
                      size: 18,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteBlock(block),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}