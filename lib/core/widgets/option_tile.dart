import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// A tappable answer choice with an A/B/C/D badge. After [revealed] it shows
/// the correct option in green and a wrongly picked option in red.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.selected,
    required this.onTap,
    this.revealed = false,
    this.isCorrectOption = false,
  });

  final int index;
  final String text;
  final bool selected;
  final bool revealed;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    var border = scheme.outlineVariant;
    var fill = scheme.surface;
    var badge = scheme.surfaceContainerHighest;
    var badgeText = scheme.onSurfaceVariant;
    IconData? trailing;

    if (revealed) {
      if (isCorrectOption) {
        border = AppColors.success;
        fill = AppColors.success.withValues(alpha: 0.10);
        badge = AppColors.success;
        badgeText = Colors.white;
        trailing = Icons.check_circle;
      } else if (selected) {
        border = AppColors.danger;
        fill = AppColors.danger.withValues(alpha: 0.10);
        badge = AppColors.danger;
        badgeText = Colors.white;
        trailing = Icons.cancel;
      }
    } else if (selected) {
      border = scheme.primary;
      fill = scheme.primaryContainer.withValues(alpha: 0.5);
      badge = scheme.primary;
      badgeText = scheme.onPrimary;
    }

    final emphasised = selected || (revealed && isCorrectOption);

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: emphasised ? 2 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: badgeText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Icon(
                  trailing,
                  color: isCorrectOption ? AppColors.success : AppColors.danger,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
