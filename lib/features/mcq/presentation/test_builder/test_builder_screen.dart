import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/widgets/section_header.dart';
import '../curriculum/widgets/node_card.dart';
import '../providers/curriculum_providers.dart';

class TestBuilderScreen extends ConsumerStatefulWidget {
  const TestBuilderScreen({super.key});

  @override
  ConsumerState<TestBuilderScreen> createState() => _TestBuilderScreenState();
}

class _TestBuilderScreenState extends ConsumerState<TestBuilderScreen> {
  String? _selectedNodeId;
  String _difficulty = 'all';
  bool _unattemptedOnly = false;
  int _questionCount = 20;
  bool _timedExamMode = false;

  Future<void> _pickNode(NodeIndex index) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NodePickerSheet(index: index, selectedId: _selectedNodeId),
    );
    if (picked == null) return;
    // The sheet returns '' for "everything".
    setState(() => _selectedNodeId = picked.isEmpty ? null : picked);
  }

  void _start(NodeIndex index) {
    final node = _selectedNodeId == null ? null : index.byId[_selectedNodeId];
    final params = <String, String>{
      'limit': '$_questionCount',
      if (_selectedNodeId != null) 'nodeId': _selectedNodeId!,
      if (node != null && node.title.isNotEmpty) 'title': node.title,
      if (_difficulty != 'all') 'difficulty': _difficulty,
      if (_unattemptedOnly) 'unattempted': 'true',
    };

    final path = _timedExamMode ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
    context.push(Uri(path: path, queryParameters: params).toString());
  }

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(allNodesProvider);
    final stats = ref.watch(nodeStatsProvider).valueOrNull ?? const {};
    final scheme = Theme.of(context).colorScheme;
    final index = NodeIndex(nodesAsync.valueOrNull ?? const []);

    final selected = _selectedNodeId == null ? null : index.byId[_selectedNodeId];
    final available = _selectedNodeId == null
        ? stats.values.isEmpty
            ? 0
            : (index.roots
                .map((r) => stats[r.id]?.total ?? 0)
                .fold<int>(0, (a, b) => a + b))
        : (stats[_selectedNodeId]?.total ?? 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Custom test')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const SectionHeader(title: 'What do you want to be tested on?'),
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  selected == null
                      ? Icons.all_inclusive
                      : iconForLevel(selected.level),
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                selected == null
                    ? 'Everything'
                    : (selected.title.isEmpty ? selected.id : selected.title),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                selected == null
                    ? 'Questions from all boards and subjects'
                    : [
                        ...index.ancestorsOf(selected.id).map((n) => n.title),
                        levelLabel(selected.level),
                      ].join(' › '),
              ),
              trailing: const Icon(Icons.keyboard_arrow_down),
              onTap: () => _pickNode(index),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Difficulty'),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'all', label: Text('All')),
              ButtonSegment(value: 'easy', label: Text('Easy')),
              ButtonSegment(value: 'medium', label: Text('Medium')),
              ButtonSegment(value: 'hard', label: Text('Hard')),
            ],
            selected: {_difficulty},
            onSelectionChanged: (set) => setState(() => _difficulty = set.first),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Number of questions'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in const [10, 20, 30, 50, 100])
                ChoiceChip(
                  label: Text('$n'),
                  selected: _questionCount == n,
                  onSelected: (_) => setState(() => _questionCount = n),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('New questions only'),
                  subtitle: const Text('Skip ones you have already answered'),
                  value: _unattemptedOnly,
                  onChanged: (v) => setState(() => _unattemptedOnly = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Timed exam mode'),
                  subtitle: const Text('Countdown, answers shown at the end'),
                  value: _timedExamMode,
                  onChanged: (v) => setState(() => _timedExamMode = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (available > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '$available question${available == 1 ? '' : 's'} available here',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          FilledButton.icon(
            onPressed: () => _start(index),
            icon: Icon(_timedExamMode ? Icons.timer_outlined : Icons.play_arrow_rounded),
            label: Text(_timedExamMode ? 'Start timed test' : 'Start practice'),
          ),
        ],
      ),
    );
  }
}

/// Searchable picker that shows the whole ladder, indented by level.
class _NodePickerSheet extends StatefulWidget {
  const _NodePickerSheet({required this.index, required this.selectedId});

  final NodeIndex index;
  final String? selectedId;

  @override
  State<_NodePickerSheet> createState() => _NodePickerSheetState();
}

class _NodePickerSheetState extends State<_NodePickerSheet> {
  String _query = '';

  List<(db.CurriculumNode, int)> _flatten() {
    final out = <(db.CurriculumNode, int)>[];
    final seen = <String>{};
    void walk(db.CurriculumNode n, int depth) {
      if (!seen.add(n.id)) return;
      out.add((n, depth));
      for (final c in widget.index.childrenOf(n.id)) {
        walk(c, depth + 1);
      }
    }

    for (final r in widget.index.roots) {
      walk(r, 0);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final all = _flatten();
    final q = _query.trim().toLowerCase();
    final rows = q.isEmpty
        ? all
        : all.where((e) => e.$1.title.toLowerCase().contains(q)).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search boards, subjects, chapters, topics',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.all_inclusive),
            title: const Text('Everything'),
            selected: widget.selectedId == null,
            onTap: () => Navigator.pop(context, ''),
          ),
          const Divider(height: 1),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('Nothing matches your search'))
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final (node, depth) = rows[i];
                      final isSelected = node.id == widget.selectedId;
                      return ListTile(
                        contentPadding: EdgeInsets.only(
                          left: 16 + (q.isEmpty ? depth * 18.0 : 0),
                          right: 16,
                        ),
                        leading: Icon(
                          iconForLevel(node.level),
                          size: 20,
                          color: isSelected ? scheme.primary : null,
                        ),
                        title: Text(
                          node.title.isEmpty ? node.id : node.title,
                          style: TextStyle(
                            fontWeight: depth == 0 ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(levelLabel(node.level)),
                        selected: isSelected,
                        trailing: isSelected ? const Icon(Icons.check) : null,
                        onTap: () => Navigator.pop(context, node.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
