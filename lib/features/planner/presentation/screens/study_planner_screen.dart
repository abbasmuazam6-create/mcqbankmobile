import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';

final studyBlocksProvider = StreamProvider<List<db.StudyBlock>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return (database.select(database.studyBlocks)
        ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
      .watch();
});

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _dayLabel(DateTime day, DateTime today) {
  final diff = DateTime(day.year, day.month, day.day)
      .difference(DateTime(today.year, today.month, today.day))
      .inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return '${_weekdays[day.weekday - 1]}, ${day.day} ${_months[day.month - 1]}';
}

String _clock(DateTime t) {
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

class StudyPlannerScreen extends ConsumerStatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  ConsumerState<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends ConsumerState<StudyPlannerScreen> {
  Future<void> _addStudyBlock() async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    var targetMinutes = 45;
    var dayOffset = 0;
    var time = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));
    final today = DateTime.now();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plan a study session',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'What will you study?',
                    hintText: 'e.g. Chemistry: Organic reactions',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Day', style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final d = today.add(Duration(days: i));
                      return ChoiceChip(
                        label: Text(_dayLabel(d, today)),
                        selected: dayOffset == i,
                        onSelected: (_) => setSheetState(() => dayOffset = i),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: time,
                          );
                          if (picked != null) setSheetState(() => time = picked);
                        },
                        icon: const Icon(Icons.schedule),
                        label: Text('Starts ${time.format(ctx)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Duration', style: Theme.of(ctx).textTheme.labelLarge),
                    Text(
                      '$targetMinutes min',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Slider(
                  min: 15,
                  max: 180,
                  divisions: 11,
                  value: targetMinutes.toDouble(),
                  label: '$targetMinutes min',
                  onChanged: (v) => setSheetState(() => targetMinutes = v.round()),
                ),
                TextField(
                  controller: targetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Focus area (optional)',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Add to planner'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final title = titleCtrl.text.trim();
    final target = targetCtrl.text.trim().isEmpty ? 'general' : targetCtrl.text.trim();
    titleCtrl.dispose();
    targetCtrl.dispose();

    if (confirmed != true || title.isEmpty) return;

    final database = ref.read(appDatabaseProvider);
    final syncQueue = ref.read(syncQueueProvider);
    final id = 'blk_${DateTime.now().microsecondsSinceEpoch}';
    final day = today.add(Duration(days: dayOffset));
    final startAt =
        DateTime(day.year, day.month, day.day, time.hour, time.minute).toUtc();
    final endAt = startAt.add(Duration(minutes: targetMinutes));
    final updatedAt = DateTime.now().toUtc();

    await database.transaction(() async {
      await database.into(database.studyBlocks).insert(
            db.StudyBlocksCompanion.insert(
              id: id,
              title: title,
              startAt: startAt,
              endAt: endAt,
              actionType: 'practice',
              actionTargetId: target,
              updatedAt: updatedAt,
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
          'action_target_id': target,
          'updated_at': updatedAt.toIso8601String(),
        }),
      );
    });
  }

  Future<void> _toggleComplete(db.StudyBlock block) async {
    final database = ref.read(appDatabaseProvider);
    await (database.update(database.studyBlocks)
          ..where((t) => t.id.equals(block.id)))
        .write(db.StudyBlocksCompanion(isCompleted: Value(!block.isCompleted)));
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

  Future<void> _sync() async {
    try {
      await ref.read(syncEngineProvider).syncNow();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not sync. Check your connection.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocksAsync = ref.watch(studyBlocksProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
        title: const Text('Planner'),
        actions: [
          IconButton(
            tooltip: 'Focus timer',
            icon: const Icon(Icons.timer_outlined),
            onPressed: () => context.push(AppRoutes.focusTimer),
          ),
          IconButton(
            tooltip: 'Sync',
            icon: const Icon(Icons.sync),
            onPressed: _sync,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStudyBlock,
        icon: const Icon(Icons.add),
        label: const Text('Plan session'),
      ),
      body: blocksAsync.when(
        data: (blocks) {
          if (blocks.isEmpty) {
            return EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Plan your study week',
              message:
                  'Short, scheduled sessions beat last-minute cramming. Add your first one.',
              actionLabel: 'Plan a session',
              onAction: _addStudyBlock,
            );
          }
          return _buildPlan(context, blocks);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildPlan(BuildContext context, List<db.StudyBlock> blocks) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    // Group by local calendar day. Upcoming days first, earlier days after.
    final byDay = <DateTime, List<db.StudyBlock>>{};
    for (final b in blocks) {
      final l = b.startAt.toLocal();
      byDay.putIfAbsent(DateTime(l.year, l.month, l.day), () => []).add(b);
    }
    final upcomingDays = byDay.keys.where((d) => !d.isBefore(todayStart)).toList()
      ..sort();
    final pastDays = byDay.keys.where((d) => d.isBefore(todayStart)).toList()
      ..sort((a, b) => b.compareTo(a));

    final todays = byDay[todayStart] ?? const <db.StudyBlock>[];
    final plannedMin = todays
        .where((b) => b.actionType != 'focus')
        .fold<int>(0, (a, b) => a + b.endAt.difference(b.startAt).inMinutes);
    final doneToday = todays.where((b) => b.isCompleted || b.actionType == 'focus').length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.brand, AppColors.brandDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      todays.isEmpty
                          ? 'Nothing planned yet'
                          : '$doneToday of ${todays.length} done · $plannedMin min planned',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brandDark,
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () => context.push(AppRoutes.focusTimer),
                icon: const Icon(Icons.timer_outlined, size: 18),
                label: const Text('Focus'),
              ),
            ],
          ),
        ),
        for (final day in [...upcomingDays, ...pastDays]) ...[
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 10),
            child: Text(
              _dayLabel(day, now),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: day.isBefore(todayStart) ? scheme.onSurfaceVariant : null,
              ),
            ),
          ),
          for (final block in byDay[day]!) _BlockCard(
            block: block,
            onToggle: () => _toggleComplete(block),
            onDelete: () => _deleteBlock(block),
          ),
        ],
      ],
    );
  }
}

class _BlockCard extends StatelessWidget {
  const _BlockCard({
    required this.block,
    required this.onToggle,
    required this.onDelete,
  });

  final db.StudyBlock block;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFocus = block.actionType == 'focus';
    final done = block.isCompleted || isFocus;
    final minutes = block.endAt.difference(block.startAt).inMinutes.clamp(1, 999);
    final accent = isFocus ? AppColors.accent : AppColors.brand;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 44,
                decoration: BoxDecoration(
                  color: done ? AppColors.success : accent,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      block.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: block.isCompleted ? TextDecoration.lineThrough : null,
                        color: block.isCompleted ? scheme.onSurfaceVariant : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_clock(block.startAt)} · $minutes min'
                      '${isFocus ? ' · focus session' : ''}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              if (!isFocus)
                IconButton(
                  tooltip: block.isCompleted ? 'Mark as not done' : 'Mark as done',
                  icon: Icon(
                    block.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: block.isCompleted ? AppColors.success : scheme.outline,
                  ),
                  onPressed: onToggle,
                ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
