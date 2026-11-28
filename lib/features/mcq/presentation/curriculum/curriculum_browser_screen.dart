import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/curriculum_providers.dart';
import 'widgets/node_card.dart';

/// Climbs down the ladder one level per screen:
/// Board -> Class -> Subject -> Unit -> Chapter -> Topic.
/// [parentId] null shows the top of the ladder.
class CurriculumBrowserScreen extends ConsumerStatefulWidget {
  const CurriculumBrowserScreen({super.key, this.parentId});

  final String? parentId;

  @override
  ConsumerState<CurriculumBrowserScreen> createState() =>
      _CurriculumBrowserScreenState();
}

class _CurriculumBrowserScreenState
    extends ConsumerState<CurriculumBrowserScreen> {
  bool _syncing = false;

  Future<void> _sync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      await ref.read(syncEngineProvider).syncNow();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sync. Check your connection.')),
        );
      }
    }
    if (mounted) setState(() => _syncing = false);
  }

  void _practice(db.CurriculumNode node, {bool timed = false}) {
    final path = timed ? AppRoutes.examSimulator : AppRoutes.mcqPractice;
    context.push(
      '$path?nodeId=${Uri.encodeComponent(node.id)}&title=${Uri.encodeComponent(node.title)}',
    );
  }

  void _open(db.CurriculumNode node, NodeIndex index) {
    if (index.hasChildren(node.id)) {
      context.push('${AppRoutes.browse}?parent=${Uri.encodeComponent(node.id)}');
    } else {
      _practice(node);
    }
  }

  /// Jump back up the ladder by popping [steps] screens.
  void _popSteps(int steps) {
    for (var i = 0; i < steps; i++) {
      if (context.canPop()) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nodesAsync = ref.watch(allNodesProvider);
    final stats = ref.watch(nodeStatsProvider).valueOrNull ?? const {};

    return nodesAsync.when(
      data: (nodes) {
        final index = NodeIndex(nodes);
        final current =
            widget.parentId == null ? null : index.byId[widget.parentId];
        final children = current == null
            ? index.roots
            : index.childrenOf(current.id);
        final ancestors =
            current == null ? const <db.CurriculumNode>[] : index.ancestorsOf(current.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              current == null
                  ? 'Start learning'
                  : (current.title.isEmpty ? current.id : current.title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'Sync content',
                onPressed: _syncing ? null : _sync,
                icon: _syncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
              ),
            ],
          ),
          body: nodes.isEmpty
              ? EmptyState(
                  icon: Icons.cloud_download_outlined,
                  title: 'Nothing downloaded yet',
                  message: 'Sync to download your boards, subjects and topics.',
                  actionLabel: _syncing ? 'Syncing…' : 'Sync now',
                  onAction: _syncing ? null : _sync,
                )
              : RefreshIndicator(
                  onRefresh: _sync,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      _Breadcrumb(
                        ancestors: ancestors,
                        current: current,
                        onRoot: () => _popSteps(ancestors.length + (current == null ? 0 : 1)),
                        onAncestor: (i) => _popSteps(ancestors.length - i),
                      ),
                      const SizedBox(height: 14),
                      if (current != null)
                        _CurrentHeader(
                          node: current,
                          stats: stats[current.id] ?? const NodeStats(),
                          onPractice: () => _practice(current),
                          onExam: () => _practice(current, timed: true),
                        ),
                      if (children.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 20, bottom: 10),
                          child: Text(
                            current == null
                                ? 'Choose your ${children.first.level.toLowerCase()}'
                                : 'Choose a ${children.first.level.toLowerCase()}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        for (var i = 0; i < children.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: NodeCard(
                              title: children[i].title.isEmpty
                                  ? children[i].id
                                  : children[i].title,
                              level: children[i].level,
                              colorIndex: i,
                              stats: stats[children[i].id] ?? const NodeStats(),
                              childCount: index.childrenOf(children[i].id).length,
                              childLevel: index.childrenOf(children[i].id).isEmpty
                                  ? null
                                  : index.childrenOf(children[i].id).first.level,
                              onTap: () => _open(children[i], index),
                            ),
                          ),
                      ] else if (current != null)
                        const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: Center(
                            child: Text(
                              'This is the last step of the ladder.\nStart practicing above!',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Could not load: $e')),
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({
    required this.ancestors,
    required this.current,
    required this.onRoot,
    required this.onAncestor,
  });

  final List<db.CurriculumNode> ancestors;
  final db.CurriculumNode? current;
  final VoidCallback onRoot;
  final void Function(int index) onAncestor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget crumb(String label, {VoidCallback? onTap, bool active = false}) {
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              color: active ? scheme.onSurface : scheme.primary,
            ),
          ),
        ),
      );
    }

    final items = <Widget>[
      crumb('All', onTap: current == null ? null : onRoot, active: current == null),
    ];
    for (var i = 0; i < ancestors.length; i++) {
      items.add(Icon(Icons.chevron_right, size: 16, color: scheme.onSurfaceVariant));
      items.add(crumb(ancestors[i].title, onTap: () => onAncestor(i)));
    }
    if (current != null) {
      items.add(Icon(Icons.chevron_right, size: 16, color: scheme.onSurfaceVariant));
      items.add(crumb(current!.title, active: true));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: items),
    );
  }
}

class _CurrentHeader extends StatelessWidget {
  const _CurrentHeader({
    required this.node,
    required this.stats,
    required this.onPractice,
    required this.onExam,
  });

  final db.CurriculumNode node;
  final NodeStats stats;
  final VoidCallback onPractice;
  final VoidCallback onExam;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final percent = (stats.progress * 100).round();
    final hasQuestions = stats.total > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brand, AppColors.brandDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              levelLabel(node.level),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            node.title.isEmpty ? node.id : node.title,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasQuestions
                ? '${stats.attempted} of ${stats.total} questions done · $percent%'
                : 'No questions here yet. Sync to check for new ones.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
          ),
          if (hasQuestions) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: stats.progress,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.brandDark,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: hasQuestions ? onPractice : null,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Practice'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: hasQuestions ? onExam : null,
                  icon: const Icon(Icons.timer_outlined),
                  label: const Text('Timed test'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
