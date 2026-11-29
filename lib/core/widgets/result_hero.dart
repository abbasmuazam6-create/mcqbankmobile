import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Celebratory result card used after practice and timed tests: an animated
/// score ring on a gradient, a headline that matches the score, and
/// correct / wrong / skipped tiles.
class ResultHero extends StatelessWidget {
  const ResultHero({
    super.key,
    required this.correct,
    required this.wrong,
    required this.skipped,
    this.xp,
    this.bestCombo,
    this.footnote,
  });

  final int correct;
  final int wrong;
  final int skipped;
  final int? xp;
  final int? bestCombo;
  final String? footnote;

  int get total => correct + wrong + skipped;
  int get pct => total == 0 ? 0 : (correct * 100 / total).round();

  ({String emoji, String title, String sub, Color color}) get _tier {
    if (pct >= 90) {
      return (
        emoji: '🏆',
        title: 'Outstanding!',
        sub: 'You nailed it. Keep this momentum going.',
        color: AppColors.success,
      );
    }
    if (pct >= 70) {
      return (
        emoji: '🎉',
        title: 'Great job!',
        sub: 'Strong result. A little more revision and you are there.',
        color: AppColors.success,
      );
    }
    if (pct >= 40) {
      return (
        emoji: '💪',
        title: 'Good effort!',
        sub: 'Review the ones you missed and try again.',
        color: AppColors.warning,
      );
    }
    return (
      emoji: '🌱',
      title: 'Keep growing',
      sub: 'Every attempt teaches you something. Review and retry.',
      color: AppColors.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tier = _tier;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tier.color.withValues(alpha: 0.22),
            scheme.primary.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(color: tier.color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(tier.emoji, style: const TextStyle(fontSize: 44)),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total == 0 ? 0 : correct / total),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: 150,
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        color: tier.color,
                        backgroundColor:
                            scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(value * 100).round()}%',
                          style: textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '$correct / $total',
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            tier.title,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            tier.sub,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (footnote != null) ...[
            const SizedBox(height: 6),
            Text(
              footnote!,
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              _Tile(
                icon: Icons.check_circle_rounded,
                value: correct,
                label: 'Correct',
                color: AppColors.success,
              ),
              const SizedBox(width: 10),
              _Tile(
                icon: Icons.cancel_rounded,
                value: wrong,
                label: 'Wrong',
                color: AppColors.danger,
              ),
              if (skipped > 0) ...[
                const SizedBox(width: 10),
                _Tile(
                  icon: Icons.remove_circle_rounded,
                  value: skipped,
                  label: 'Skipped',
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
          if (xp != null || (bestCombo ?? 0) >= 2) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                if (xp != null)
                  _Pill(
                    icon: Icons.bolt_rounded,
                    color: AppColors.brand,
                    text: '+$xp XP earned',
                  ),
                if ((bestCombo ?? 0) >= 2)
                  _Pill(
                    icon: Icons.local_fire_department,
                    color: AppColors.warning,
                    text: 'Best streak: $bestCombo',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, color: color),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
