import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/widgets/empty_state.dart';
import '../curriculum/widgets/node_card.dart';
import '../providers/curriculum_providers.dart';

enum _Phase { topics, size, time, review }

/// Create-a-test wizard. The student is walked through four short steps:
///   1. What to study  (board → class → subject → chapters, one tap each)
///   2. How many questions and how hard
///   3. Practice or timed test, and the time limit
///   4. Review and start
class TestBuilderScreen extends ConsumerStatefulWidget {
  const TestBuilderScreen({super.key});

  @override
  ConsumerState<TestBuilderScreen> createState() => _TestBuilderScreenState();
}

class _TestBuilderScreenState extends ConsumerState<TestBuilderScreen> {
  _Phase _phase = _Phase.topics;

  // Step 1 state
  final List<db.CurriculumNode> _path = [];
  final Set<String> _multi = {};
  final Set<String> _expanded = {};
  bool _everything = false; // "all topics" chosen explicitly
  Set<String> _finalIds = {};

  // Step 2 state
  int _count = 20;
  final Set<String> _difficulties = {};
  bool _unattemptedOnly = false;

  // Step 3 state
  bool _timed = false;
  int? _minutes; // null => suggested
  bool _instantFeedback = true;

  int get _suggestedMinutes => ((_count * 3) / 4).ceil().clamp(5, 180);
  int get _effectiveMinutes => _minutes ?? _suggestedMinutes;

  static const _stepTitles = ['Topics', 'Questions', 'Time', 'Review'];

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------

  void _goTo(_Phase p) => setState(() => _phase = p);

  void _back() {
    switch (_phase) {
      case _Phase.topics:
        if (_path.isNotEmpty) {
          setState(() {
            _path.removeLast();
            _multi.clear();
            _expanded.clear();
            _everything = false;
          });
        } else {
          context.pop();
        }
      case _Phase.size:
        _goTo(_Phase.topics);
      case _Phase.time:
        _goTo(_Phase.size);
      case _Phase.review:
        _goTo(_Phase.time);
    }
  }

  /// Leaves step 1 with a final selection.
  void _finishTopics(Set<String> ids, {bool everything = false}) {
    setState(() {
      _finalIds = ids;
      _everything = everything;
      _phase = _Phase.size;
    });
  }

  void _start(NodeIndex index) {
    final ids = _finalIds.toList();
    String? title;
    if (ids.length == 1) {
      title = index.byId[ids.first]?.title;
    } else if (ids.length > 1) {
      title = '${ids.length} topics';
    }
    final minutes = _effectiveMinutes;
    final params = <String, String>{
      'limit': '$_count',
      if (ids.isNotEmpty) 'nodeId': ids.join(','),
      if (title != null && title.isNotEmpty) 'title': title,
      if (_difficulties.isNotEmpty) 'difficulty': _difficulties.join(','),
      if (_unattemptedOnly) 'unattempted': 'true',
      if (_timed) 'minutes': '$minutes',
      if (_timed && !_instantFeedback) 'feedback': 'false',
    };
    final path = _timed ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
    context.push(Uri(path: path, queryParameters: params).toString());
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final nodes = ref.watch(allNodesProvider);
    final stats = ref.watch(nodeStatsProvider).valueOrNull ?? const {};
    final index = NodeIndex(nodes.valueOrNull ?? const []);

    return PopScope(
      canPop: _phase == _Phase.topics && _path.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create a test'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _back,
          ),
        ),
        body: Column(
          children: [
            _StepBar(current: _phase.index, titles: _stepTitles),
            Expanded(
              child: nodes.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : switch (_phase) {
                      _Phase.topics => _buildTopics(index, stats),
                      _Phase.size => _buildSize(stats, index),
                      _Phase.time => _buildTime(),
                      _Phase.review => _buildReview(index),
                    },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Step 1: topics
  // ---------------------------------------------------------------------------

  Widget _buildTopics(NodeIndex index, Map<String, NodeStats> stats) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (index.byId.isEmpty) {
      return EmptyState(
        icon: Icons.account_tree_outlined,
        title: 'No topics downloaded yet',
        message:
            'You can still build a test from all available questions, or sync '
            'from your Profile first.',
        actionLabel: 'Use all questions',
        onAction: () => _finishTopics({}, everything: true),
      );
    }

    final parent = _path.isEmpty ? null : _path.last;
    final options = parent == null ? index.roots : index.childrenOf(parent.id);
    final isLeafLevel = options.isNotEmpty &&
        options.every((n) {
          final l = n.level.toLowerCase();
          return l == 'chapter' || l == 'topic';
        });

    // Nothing deeper to choose: use the picked node directly.
    if (options.isEmpty && parent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _phase == _Phase.topics) {
          _finishTopics({parent.id});
        }
      });
      return const Center(child: CircularProgressIndicator());
    }

    final nextLevel = options.isEmpty ? '' : levelLabel(options.first.level);
    final heading = isLeafLevel
        ? 'Tick the ${nextLevel.toLowerCase()}s you want'
        : 'Choose a ${nextLevel.toLowerCase()}';

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              // Breadcrumb so students always know where they are.
              if (_path.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.home_rounded, size: 16),
                        label: const Text('Start'),
                        onPressed: () => setState(() {
                          _path.clear();
                          _multi.clear();
                          _expanded.clear();
                        }),
                      ),
                      for (var i = 0; i < _path.length; i++) ...[
                        const Icon(Icons.chevron_right_rounded, size: 18),
                        ActionChip(
                          label: Text(_path[i].title),
                          onPressed: () => setState(() {
                            _path.removeRange(i + 1, _path.length);
                            _multi.clear();
                            _expanded.clear();
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              Text(
                heading,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                isLeafLevel
                    ? 'Pick one or more. Tick a chapter to include all its topics.'
                    : 'Tap one to continue.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),

              // "Use everything here" shortcut.
              _OptionCard(
                icon: Icons.all_inclusive_rounded,
                title: parent == null
                    ? 'All boards and subjects'
                    : 'All of ${parent.title}',
                subtitle: parent == null
                    ? '${_sumTotal(index.roots, stats)} questions'
                    : '${stats[parent.id]?.total ?? 0} questions',
                highlighted: false,
                onTap: () => _finishTopics(
                  parent == null ? <String>{} : {parent.id},
                  everything: parent == null,
                ),
              ),
              const SizedBox(height: 8),

              if (isLeafLevel)
                ..._treeRows(options, index, stats, 0)
              else
                for (final n in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _OptionCard(
                      icon: iconForLevel(n.level),
                      title: n.title.isEmpty ? n.id : n.title,
                      subtitle: '${stats[n.id]?.total ?? 0} questions',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => setState(() {
                        _path.add(n);
                        _multi.clear();
                        _expanded.clear();
                      }),
                    ),
                  ),
            ],
          ),
        ),
        if (isLeafLevel)
          _BottomBar(
            secondary: TextButton(
              onPressed: () => setState(() {
                _multi
                  ..clear()
                  ..addAll(options.map((o) => o.id));
              }),
              child: const Text('Select all'),
            ),
            primaryLabel: _multi.isEmpty
                ? 'Pick at least one'
                : 'Continue (${_multi.length})',
            onPrimary: _multi.isEmpty ? null : () => _finishTopics({..._multi}),
          ),
      ],
    );
  }

  int _sumTotal(List<db.CurriculumNode> nodes, Map<String, NodeStats> stats) =>
      nodes.fold<int>(0, (a, n) => a + (stats[n.id]?.total ?? 0));

  /// Checkbox rows for chapters (expandable into topics).
  List<Widget> _treeRows(
    List<db.CurriculumNode> nodes,
    NodeIndex index,
    Map<String, NodeStats> stats,
    int depth,
  ) {
    final rows = <Widget>[];
    for (final n in nodes) {
      final coveredByParent =
          index.ancestorsOf(n.id).any((a) => _multi.contains(a.id));
      final checked = _multi.contains(n.id) || coveredByParent;
      final hasKids = index.hasChildren(n.id);
      final open = _expanded.contains(n.id);
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: 8, left: depth * 16.0),
          child: _OptionCard(
            icon: iconForLevel(n.level),
            title: n.title.isEmpty ? n.id : n.title,
            subtitle: '${stats[n.id]?.total ?? 0} questions',
            highlighted: checked,
            leading: Checkbox(
              value: checked,
              onChanged: coveredByParent ? null : (_) => _toggleMulti(n.id, index),
            ),
            trailing: hasKids
                ? IconButton(
                    tooltip: open ? 'Hide topics' : 'Show topics',
                    icon: Icon(open ? Icons.expand_less : Icons.expand_more),
                    onPressed: () => setState(() {
                      open ? _expanded.remove(n.id) : _expanded.add(n.id);
                    }),
                  )
                : null,
            onTap: coveredByParent ? null : () => _toggleMulti(n.id, index),
          ),
        ),
      );
      if (hasKids && open) {
        rows.addAll(_treeRows(index.childrenOf(n.id), index, stats, depth + 1));
      }
    }
    return rows;
  }

  void _toggleMulti(String id, NodeIndex index) {
    setState(() {
      if (_multi.contains(id)) {
        _multi.remove(id);
      } else {
        _multi.removeWhere((s) => index.ancestorsOf(s).any((a) => a.id == id));
        _multi.add(id);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Step 2: size and difficulty
  // ---------------------------------------------------------------------------

  Widget _buildSize(Map<String, NodeStats> stats, NodeIndex index) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final available = _finalIds.isEmpty
        ? index.roots.fold<int>(0, (a, r) => a + (stats[r.id]?.total ?? 0))
        : _finalIds
            .where((id) =>
                !index.ancestorsOf(id).any((a) => _finalIds.contains(a.id)))
            .fold<int>(0, (a, id) => a + (stats[id]?.total ?? 0));

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text('How many questions?',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final n in const [10, 20, 30, 50, 100])
                    ChoiceChip(
                      label: Text('$n'),
                      selected: _count == n,
                      onSelected: (_) => setState(() => _count = n),
                    ),
                ],
              ),
              Slider(
                min: 5,
                max: 200,
                divisions: 39,
                value: _count.clamp(5, 200).toDouble(),
                label: '$_count',
                onChanged: (v) => setState(() => _count = v.round()),
              ),
              Center(
                child: Text(
                  available > 0
                      ? '$_count selected · $available available'
                      : '$_count selected',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 26),
              Text('How hard?',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Pick any, or leave empty for a mix.',
                  style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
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
              const SizedBox(height: 18),
              Card(
                child: SwitchListTile(
                  title: const Text('New questions only'),
                  subtitle: const Text('Skip questions you already answered'),
                  value: _unattemptedOnly,
                  onChanged: (v) => setState(() => _unattemptedOnly = v),
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          primaryLabel: 'Continue',
          onPrimary: () => _goTo(_Phase.time),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 3: time
  // ---------------------------------------------------------------------------

  Widget _buildTime() {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final minutes = _effectiveMinutes;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text('How do you want to play?',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _OptionCard(
                icon: Icons.school_outlined,
                title: 'Practice',
                subtitle: 'No timer. See right and wrong after every question.',
                highlighted: !_timed,
                trailing: _timed ? null : const Icon(Icons.check_circle),
                onTap: () => setState(() => _timed = false),
              ),
              const SizedBox(height: 8),
              _OptionCard(
                icon: Icons.timer_outlined,
                title: 'Timed test',
                subtitle: 'Race the clock with a full review at the end.',
                highlighted: _timed,
                trailing: _timed ? const Icon(Icons.check_circle) : null,
                onTap: () => setState(() => _timed = true),
              ),
              if (_timed) ...[
                const SizedBox(height: 24),
                Text('Time limit: $minutes min',
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final m in const [10, 15, 20, 30, 45, 60, 90, 120])
                      ChoiceChip(
                        label: Text('$m min'),
                        selected: minutes == m,
                        onSelected: (_) => setState(() => _minutes = m),
                      ),
                  ],
                ),
                Slider(
                  min: 1,
                  max: 180,
                  divisions: 179,
                  value: minutes.clamp(1, 180).toDouble(),
                  label: '$minutes min',
                  onChanged: (v) => setState(() => _minutes = v.round()),
                ),
                Text(
                  'Suggested for $_count questions: $_suggestedMinutes min',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Card(
                  child: SwitchListTile(
                    title: const Text('Show right / wrong after each answer'),
                    subtitle: const Text('Turn off for a real exam feel'),
                    value: _instantFeedback,
                    onChanged: (v) => setState(() => _instantFeedback = v),
                  ),
                ),
              ],
            ],
          ),
        ),
        _BottomBar(
          primaryLabel: 'Continue',
          onPrimary: () => _goTo(_Phase.review),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 4: review
  // ---------------------------------------------------------------------------

  Widget _buildReview(NodeIndex index) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget row(IconData icon, String label, String value, _Phase edit) {
      return ListTile(
        leading: Icon(icon, color: scheme.primary),
        title: Text(label, style: textTheme.bodySmall),
        subtitle: Text(
          value,
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        trailing: TextButton(
          onPressed: () => _goTo(edit),
          child: const Text('Change'),
        ),
      );
    }

    final topicsText = _finalIds.isEmpty
        ? 'Everything'
        : _finalIds.map((id) => index.byId[id]?.title ?? id).join(', ');

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text('Ready? Check your test',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    row(Icons.account_tree_outlined, 'Topics', topicsText,
                        _Phase.topics),
                    const Divider(height: 1),
                    row(
                      Icons.format_list_numbered_rounded,
                      'Questions',
                      '$_count'
                          '${_difficulties.isEmpty ? ' · mixed difficulty' : ' · ${_difficulties.join(', ')}'}'
                          '${_unattemptedOnly ? ' · new only' : ''}',
                      _Phase.size,
                    ),
                    const Divider(height: 1),
                    row(
                      _timed ? Icons.timer_outlined : Icons.school_outlined,
                      'Type',
                      _timed
                          ? 'Timed test · $_effectiveMinutes min'
                          : 'Practice · no timer',
                      _Phase.time,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _BottomBar(
          primaryLabel: _timed ? 'Start timed test' : 'Start practice',
          primaryIcon: _timed ? Icons.timer_outlined : Icons.play_arrow_rounded,
          onPrimary: () => _start(index),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Small widgets
// -----------------------------------------------------------------------------

class _StepBar extends StatelessWidget {
  const _StepBar({required this.current, required this.titles});

  final int current;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          for (var i = 0; i < titles.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: i <= current
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${i + 1}. ${titles[i]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          i == current ? FontWeight.w800 : FontWeight.w500,
                      color: i == current
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (i < titles.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
    this.trailing,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: highlighted
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: highlighted ? scheme.primary : scheme.outlineVariant,
              width: highlighted ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) leading!,
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.secondary,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final IconData? primaryIcon;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            if (secondary != null) ...[secondary!, const SizedBox(width: 8)],
            Expanded(
              child: primaryIcon == null
                  ? FilledButton(
                      onPressed: onPrimary,
                      child: Text(primaryLabel),
                    )
                  : FilledButton.icon(
                      onPressed: onPrimary,
                      icon: Icon(primaryIcon),
                      label: Text(primaryLabel),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
