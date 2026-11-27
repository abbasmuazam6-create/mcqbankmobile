import 'package:flutter/material.dart';
import '../../domain/entities/question.dart';

class QuestionReviewSheet extends StatelessWidget {
  const QuestionReviewSheet({
    super.key,
    required this.question,
    required this.selectedIndex,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final Question question;
  final int? selectedIndex;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final isCorrect = selectedIndex == question.correctIndex;
    final correctText = question.options.isNotEmpty &&
        question.correctIndex >= 0 &&
        question.correctIndex < question.options.length
        ? question.options[question.correctIndex]
        : 'Option ${question.correctIndex + 1}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  isCorrect ? 'Correct Answer' : 'Incorrect Answer',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  ),
                  tooltip: 'Bookmark for Vault',
                  onPressed: onToggleBookmark,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Answer: $correctText',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Explanation',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              question.explanation.isNotEmpty
                  ? question.explanation
                  : 'No explanation attached to this question yet.',
            ),
          ],
        ),
      ),
    );
  }
}