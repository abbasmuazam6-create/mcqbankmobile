import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../providers/curriculum_providers.dart';

IconData iconForLevel(String level) {
  switch (level.toLowerCase()) {
    case 'board':
      return Icons.account_balance_outlined;
    case 'class':
    case 'grade':
    case 'year':
      return Icons.groups_2_outlined;
    case 'subject':
      return Icons.menu_book_outlined;
    case 'unit':
    case 'section':
      return Icons.view_module_outlined;
    case 'chapter':
      return Icons.auto_stories_outlined;
    case 'topic':
      return Icons.lightbulb_outline;
    default:
      return Icons.folder_outlined;
  }
}

/// One rung of the ladder: a board, class, subject, chapter or topic.
class NodeCard extends StatelessWidget {
  const NodeCard({
    super.key,
    required this.title,
    required this.level,
    required this.colorIndex,
    required this.stats,
    required this.childCount,
    required this.childLevel,
    required this.onTap,
  });

  final String title;
  final String level;
  final int colorIndex;
  final NodeStats stats;
  final int childCount;
  final String? childLevel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = AppColors.forIndex(colorIndex);
    final isLeaf = childCount == 0;

    final parts = <String>[];
    if (!isLeaf && childLevel != null) {
      parts.add('$childCount ${childLevel!.toLowerCase()}${childCount == 1 ? '' : 's'}');
    }
    parts.add(
      stats.total == 0
          ? 'No questions yet'
          : '${stats.total} question${stats.total == 1 ? '' : 's'}',
    );

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(iconForLevel(level), color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      parts.join(' · '),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (stats.total > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: stats.progress,
                                minHeight: 6,
                                color: stats.completed
                                    ? AppColors.success
                                    : color,
                                backgroundColor:
                                    scheme.surfaceContainerHighest,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stats.completed
                                ? 'Done'
                                : '${stats.attempted}/${stats.total}',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: stats.completed
                                  ? AppColors.success
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isLeaf ? Icons.play_circle_fill_rounded : Icons.chevron_right,
                color: isLeaf ? color : scheme.onSurfaceVariant,
                size: isLeaf ? 30 : 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
