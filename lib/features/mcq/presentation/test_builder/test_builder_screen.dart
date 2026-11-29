import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/widgets/section_header.dart';
import '../curriculum/widgets/node_card.dart';
import '../providers/curriculum_providers.dart';

/// Builds a custom test: pick any number of boards / subjects / chapters /
/// topics, any mix of difficulties, a question count and (for timed tests) a
/// time limit.
class TestBuilderScreen extends ConsumerStatefulWidget {
  const TestBuilderScreen({super.key});

  @override
  ConsumerState<TestBuilderScreen> createState() => _TestBuilderScreenState();
}

class _TestBuilderScreenState extends ConsumerState<TestBuilderScreen> {
  final Set<String> _selectedNodeIds = {};
  final Set<String> _difficulties = {};
  bool _unattemptedOnly = false;
  int _questionCount = 20;
  bool _timed = false;
  bool _instantFeedback = true;
  int _minutes = 15;
  bool _minutesTouched = false;

  /// Suggested time: about 45 seconds per question.
  int get _suggestedMinutes => ((_questionCount * 3) / 4).ceil().clamp(5, 180);

  Future<void> _pickNodes(NodeIndex index) async {
    final picked = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _NodePickerSheet(index: index, initial: _selectedNodeIds),
    );
    if (picked == null) return;
    setState(() {
      _selectedNodeIds
        ..clear()
        ..addAll(picked);
    });
  }

  void _start() {
    final titles = _selectedNodeIds.length == 1
        ? ref.read(allNodesProvider).valueOrNull
            ?.where((n) => n.id == _selectedNodeIds.first)
            .map((n) => n.title)
            .firstOrNull
        : _selectedNodeIds.isEmpty
            ? null
            : '${_selectedNodeIds.length} topics';

    final params = <String, String>{
      'limit': '$_questionCount',
      if (_selectedNodeIds.isNotEmpty) 'nodeId': _selectedNodeIds.join(','),
      if (titles != null && titles.isNotEmpty) 'title': titles,
      if (_difficulties.isNotEmpty) 'difficulty': _difficulties.join(','),
      if (_unattemptedOnly) 'unattempted': 'true',
      if (_timed && !_instantFeedback) 'feedback': 'false',
      if (_timed)
        'minutes': '${_minutesTouched ? _minutes : _suggestedMinutes}',
    };

    final path = _timed ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
    context.push(Uri(path: path, queryParameters: params).toString());
  }

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(allNodesProvider);
    final stats = ref.watch(nodeStatsProvider).valueOrNull ?? const {};
    final scheme = Theme.of(context).colorScheme;
    final index = NodeIndex(nodesAsync.valueOrNull ?? const []);

    final available = _selectedNodeIds.isEmpty
        ? index.roots.fold<int>(0, (a, r) => a + (stats[r.id]?.total ?? 0))
        : _selectedNodeIds
            .where((id) => !index
                .ancestorsOf(id)
                .any((a) => _selectedNodeIds.contains(a.id)))
            .fold<int>(0, (a, id) => a + (stats[id]?.total ?? 0));

    final minutes = _minutesTouched ? _minutes : _suggestedMinutes;

    return Scaffold(
      appBar: AppBar(title: const Text('Custom test')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const SectionHeader(title: 'Topics to include'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_selectedNodeIds.isEmpty)
                    Row(
                      children: [
                        Icon(Icons.all_inclusive, color: scheme.primary),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text('Everything – all boards and subjects'),
                        ),
                      ],
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final id in _selectedNodeIds)
                          InputChip(
                            avatar: Icon(
                              iconForLevel(index.byId[id]?.level ?? ''),
                              size: 18,
                            ),
                            label: Text(
                              (index.byId[id]?.title.isNotEmpty ?? false)
                                  ? index.byId[id]!.title
                                  : id,
                            ),
                            onDeleted: () =>
                                setState(() => _selectedNodeIds.remove(id)),
                          ),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => _pickNodes(index),
                        icon: const Icon(Icons.checklist_rounded),
                        label: Text(_selectedNodeIds.isEmpty
                            ? 'Choose topics'
                            : 'Change selection'),
                      ),
                      if (_selectedNodeIds.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedNodeIds.clear()),
                          child: const Text('Clear'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Difficulty (pick any)'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in const ['easy', 'medium', 'hard'])
                FilterChip(
                  label: Text(d[0].toUpperCase() + d.substring(1)),
                  selected: _difficulties.contains(d),
                  onSelected: (on) => setState(() {
                    on ? _difficulties.add(d) : _difficulties.remove(d);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 22),
          SectionHeader(title: 'Number of questions: $_questionCount'),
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
          Slider(
            min: 5,
            max: 200,
            divisions: 39,
            value: _questionCount.clamp(5, 200).toDouble(),
            label: '$_questionCount',
            onChanged: (v) => setState(() => _questionCount = v.round()),
          ),
          const SizedBox(height: 6),
          const SectionHeader(title: 'Test type'),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.school_outlined),
                label: Text('Practice'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.timer_outlined),
                label: Text('Timed test'),
              ),
            ],
            selected: {_timed},
            onSelectionChanged: (set) => setState(() => _timed = set.first),
          ),
          const SizedBox(height: 6),
          Text(
            _timed
                ? 'Countdown timer with a full review at the end.'
                : 'No timer. You see right and wrong after every question.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (_timed) ...[
            const SizedBox(height: 22),
            SectionHeader(title: 'Time limit: $minutes min'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in const [10, 15, 20, 30, 45, 60, 90, 120])
                  ChoiceChip(
                    label: Text('$m min'),
                    selected: minutes == m,
                    onSelected: (_) => setState(() {
                      _minutes = m;
                      _minutesTouched = true;
                    }),
                  ),
              ],
            ),
            Slider(
              min: 1,
              max: 180,
              divisions: 179,
              value: minutes.clamp(1, 180).toDouble(),
              label: '$minutes min',
              onChanged: (v) => setState(() {
                _minutes = v.round();
                _minutesTouched = true;
              }),
            ),
          ],
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('New questions only'),
                  subtitle: const Text('Skip ones you have already answered'),
                  value: _unattemptedOnly,
                  onChanged: (v) => setState(() => _unattemptedOnly = v),
                ),
                if (_timed) ...[
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('Show right / wrong after each answer'),
                    subtitle: const Text('Turn off for a real exam feel'),
                    value: _instantFeedback,
                    onChanged: (v) => setState(() => _instantFeedback = v),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (available > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '$available question${available == 1 ? '' : 's'} available in your selection',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
          FilledButton.icon(
            onPressed: _start,
            icon: Icon(_timed ? Icons.timer_outlined : Icons.play_arrow_rounded),
            label: Text(_timed ? 'Start timed test' : 'Start practice'),
          ),
        ],
      ),
    );
  }
}

/// Full-height checkbox tree of the whole ladder. Ticking a parent covers
/// everything below it. Searchable.
class _NodePickerSheet extends StatefulWidget {
  const _NodePickerSheet({required this.index, required this.initial});

  final NodeIndex index;
  final Set<String> initial;

  @override
  State<_NodePickerSheet> createState() => _NodePickerSheetState();
}

class _NodePickerSheetState extends State<_NodePickerSheet> {
  late final Set<String> _selected = {...widget.initial};
  final Set<String> _expanded = {};
  String _query = '';

  bool _coveredByAncestor(String id) => widget.index
      .ancestorsOf(id)
      .any((a) => _selected.contains(a.id));

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        // Ticking a parent replaces any ticked descendants.
        _selected.removeWhere(
          (s) => widget.index.ancestorsOf(s).any((a) => a.id == id),
        );
        _selected.add(id);
      }
    });
  }

  List<(db.CurriculumNode, int)> _visibleRows() {
    final out = <(db.CurriculumNode, int)>[];
    final seen = <String>{};
    final q = _query.trim().toLowerCase();

    void walk(db.CurriculumNode n, int depth) {
      if (!seen.add(n.id)) return;
      out.add((n, depth));
      if (_expanded.contains(n.id)) {
        for (final c in widget.index.childrenOf(n.id)) {
          walk(c, depth + 1);
        }
      }
    }

    if (q.isNotEmpty) {
      for (final n in widget.index.byId.values) {
        if (n.title.toLowerCase().contains(q)) out.add((n, 0));
      }
      return out;
    }
    for (final r in widget.index.roots) {
      walk(r, 0);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = _visibleRows();
    final searching = _query.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search boards, subjects, chapters, topics',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('Nothing matches your search'))
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final (node, depth) = rows[i];
                      final covered = _coveredByAncestor(node.id);
                      final checked = _selected.contains(node.id) || covered;
                      final hasKids = widget.index.hasChildren(node.id);
                      final open = _expanded.contains(node.id);
                      return InkWell(
                        onTap: covered ? null : () => _toggle(node.id),
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: 8 + (searching ? 0 : depth * 18.0),
                            right: 8,
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: checked,
                                onChanged:
                                    covered ? null : (_) => _toggle(node.id),
                              ),
                              Icon(iconForLevel(node.level),
                                  size: 20, color: scheme.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        node.title.isEmpty
                                            ? node.id
                                            : node.title,
                                        style: TextStyle(
                                          fontWeight: depth == 0
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        levelLabel(node.level),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (hasKids && !searching)
                                IconButton(
                                  tooltip: open ? 'Collapse' : 'Show inside',
                                  icon: Icon(open
                                      ? Icons.expand_less
                                      : Icons.expand_more),
                                  onPressed: () => setState(() {
                                    open
                                        ? _expanded.remove(node.id)
                                        : _expanded.add(node.id);
                                  }),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => setState(_selected.clear),
                    child: const Text('Clear all'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, _selected),
                    child: Text(_selected.isEmpty
                        ? 'Use everything'
                        : 'Done (${_selected.length})'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
