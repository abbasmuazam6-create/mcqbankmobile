import '../../../../core/providers/core_providers.dart';
import '../../../../core/web/web_progress_service.dart';
import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/option_tile.dart';
import '../../domain/entities/question.dart';
import '../providers/mcq_providers.dart';

class ExamSimulatorScreen extends ConsumerStatefulWidget {
  const ExamSimulatorScreen({
    super.key,
    this.nodeFilter,
    this.title,
    this.difficultyFilter,
    this.durationMinutes = 15,
    this.questionLimit = 20,
    this.negativeMarkingPenalty = 0.25,
    this.instantFeedback = true,
    this.unattemptedOnly = false,
  });

  final String? nodeFilter;
  final String? title;
  final String? difficultyFilter;
  final int durationMinutes;
  final int questionLimit;
  final double negativeMarkingPenalty;

  /// Reveal right/wrong (and the explanation) as soon as an option is chosen.
  /// A chosen answer is then locked.
  final bool instantFeedback;
  final bool unattemptedOnly;

  @override
  ConsumerState<ExamSimulatorScreen> createState() => _ExamSimulatorScreenState();
}

class _ExamSimulatorScreenState extends ConsumerState<ExamSimulatorScreen> {
  List<Question> _questions = [];
  final Map<int, int> _answersByIndex = {};
  final Set<int> _flaggedIndices = {};
  int _currentIndex = 0;
  bool _loading = true;
  bool _submitted = false;
  late int _remainingSeconds;
  Timer? _timer;
  late DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationMinutes * 60;
    _startedAt = DateTime.now();
    _loadExam();
  }

  Future<void> _loadExam() async {
    final repo = ref.read(mcqRepositoryProvider);
    final items = await repo.getQuestions(
      chapter: widget.nodeFilter,
      difficulty: widget.difficultyFilter,
      unattemptedOnly: widget.unattemptedOnly,
      limit: widget.questionLimit,
    );
    if (!mounted) return;
    setState(() {
      _questions = items;
      _loading = false;
      _startedAt = DateTime.now();
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
        _submitExam();
      } else {
        setState(() => _remainingSeconds -= 1);
      }
    });
  }

  Future<void> _confirmAndSubmit() async {
    final unanswered = _questions.length - _answersByIndex.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit exam?'),
        content: Text(
          unanswered == 0
              ? 'You have answered every question.'
              : 'You still have $unanswered unanswered question${unanswered == 1 ? '' : 's'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    if (ok == true) await _submitExam();
  }

  Future<void> _submitExam() async {
    if (_submitted) return;
    _timer?.cancel();
    setState(() => _submitted = true);

    final submitUseCase = ref.read(submitAnswerUseCaseProvider);
    final totalElapsed = DateTime.now().difference(_startedAt).inSeconds;
    final perQuestionSec =
        _questions.isEmpty ? 0 : (totalElapsed ~/ _questions.length);

    for (var i = 0; i < _questions.length; i++) {
      final selected = _answersByIndex[i];
      if (selected == null) continue;
      await submitUseCase.call(
        attemptId: 'exam_${DateTime.now().microsecondsSinceEpoch}_$i',
        question: _questions[i],
        selectedIndex: selected,
        mode: 'exam',
        timeTakenSec: perQuestionSec,
      );
    }

    // Same history / mistakes / leaderboard records the web app writes.
    ref.read(webProgressServiceProvider).recordSession(
          mode: 'exam',
          title: (widget.title?.trim().isNotEmpty ?? false)
              ? widget.title!.trim()
              : 'Timed test',
          answers: [
            for (var i = 0; i < _questions.length; i++)
              AnsweredQuestion(_questions[i], _answersByIndex[i] ?? -1),
          ],
          durationSec: totalElapsed,
        );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatClock(int totalSec) {
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final low = _remainingSeconds <= 60;
    final timerColor = low ? AppColors.danger : Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (widget.title?.trim().isNotEmpty ?? false) ? widget.title! : 'Timed test',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (!_submitted && _questions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: timerColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, size: 18, color: timerColor),
                  const SizedBox(width: 6),
                  Text(
                    _formatClock(_remainingSeconds),
                    style: TextStyle(
                      color: timerColor,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
              ? EmptyState(
                  icon: Icons.quiz_outlined,
                  title: 'No questions for this test',
                  message: 'Try another topic or sync to download more questions.',
                  actionLabel: 'Go back',
                  onAction: () => Navigator.of(context).maybePop(),
                )
              : _submitted
                  ? _buildSummary(context)
                  : _buildExamBody(context),
    );
  }

  Widget _buildExamBody(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final question = _questions[_currentIndex];
    final selectedOption = _answersByIndex[_currentIndex];
    final isFlagged = _flaggedIndices.contains(_currentIndex);
    final isLast = _currentIndex + 1 >= _questions.length;

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: _questions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final answered = _answersByIndex.containsKey(index);
              final flagged = _flaggedIndices.contains(index);
              final active = index == _currentIndex;

              final bool? right = (answered && widget.instantFeedback)
                  ? _answersByIndex[index] == _questions[index].correctIndex
                  : null;
              final Color bg = active
                  ? scheme.primary
                  : right != null
                      ? (right ? AppColors.success : AppColors.danger)
                          .withValues(alpha: 0.85)
                      : (answered
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest);
              final Color fg = active
                  ? scheme.onPrimary
                  : right != null
                      ? Colors.white
                      : (answered
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant);

              return InkWell(
                customBorder: const CircleBorder(),
                onTap: () => setState(() => _currentIndex = index),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (flagged)
                      const Positioned(
                        right: -2,
                        top: -2,
                        child: Icon(Icons.flag, size: 14, color: AppColors.warning),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      if (isFlagged) {
                        _flaggedIndices.remove(_currentIndex);
                      } else {
                        _flaggedIndices.add(_currentIndex);
                      }
                    }),
                    icon: Icon(isFlagged ? Icons.flag : Icons.flag_outlined, size: 18),
                    label: Text(isFlagged ? 'Flagged' : 'Flag'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    question.prompt,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OptionTile(
                    index: i,
                    text: question.options[i],
                    selected: selectedOption == i,
                    revealed: widget.instantFeedback && selectedOption != null,
                    isCorrectOption: i == question.correctIndex,
                    onTap: (widget.instantFeedback && selectedOption != null)
                        ? null
                        : () => setState(() {
                              // Without instant feedback, tapping the chosen
                              // option again clears the answer.
                              if (!widget.instantFeedback &&
                                  selectedOption == i) {
                                _answersByIndex.remove(_currentIndex);
                              } else {
                                _answersByIndex[_currentIndex] = i;
                              }
                            }),
                  ),
                ),
              if (widget.instantFeedback && selectedOption != null)
                _InstantResult(
                  correct: selectedOption == question.correctIndex,
                  correctText: question.options[question.correctIndex],
                  explanation: question.explanation,
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _currentIndex > 0
                        ? () => setState(() => _currentIndex -= 1)
                        : null,
                    child: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: isLast
                        ? _confirmAndSubmit
                        : () => setState(() => _currentIndex += 1),
                    child: Text(isLast ? 'Finish exam' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    var correct = 0;
    var wrong = 0;
    var skipped = 0;

    for (var i = 0; i < _questions.length; i++) {
      final picked = _answersByIndex[i];
      if (picked == null) {
        skipped += 1;
      } else if (picked == _questions[i].correctIndex) {
        correct += 1;
      } else {
        wrong += 1;
      }
    }

    final total = _questions.length;
    final net = correct - (wrong * widget.negativeMarkingPenalty);
    final pct = total == 0 ? 0 : (correct * 100 / total).round();
    final color = pct >= 70
        ? AppColors.success
        : (pct >= 40 ? AppColors.warning : AppColors.danger);

    Widget stat(String label, int value, Color c) => Expanded(
          child: Column(
            children: [
              Text(
                '$value',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: c,
                ),
              ),
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SizedBox(
                  width: 130,
                  height: 130,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 130,
                        height: 130,
                        child: CircularProgressIndicator(
                          value: total == 0 ? 0 : correct / total,
                          strokeWidth: 10,
                          color: color,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Net score ${net.toStringAsFixed(2)} / $total',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Wrong answers cost ${widget.negativeMarkingPenalty} mark each',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    stat('Correct', correct, AppColors.success),
                    stat('Wrong', wrong, AppColors.danger),
                    stat('Skipped', skipped, scheme.onSurfaceVariant),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Review',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _questions.length; i++) _reviewTile(context, i),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _reviewTile(BuildContext context, int i) {
    final q = _questions[i];
    final picked = _answersByIndex[i];
    final isCorrect = picked == q.correctIndex;
    final skipped = picked == null;
    final color = skipped
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (isCorrect ? AppColors.success : AppColors.danger);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          leading: CircleAvatar(
            radius: 14,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(
              skipped ? Icons.remove : (isCorrect ? Icons.check : Icons.close),
              size: 16,
              color: color,
            ),
          ),
          title: Text(
            q.prompt,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!skipped && !isCorrect)
              Text('Your answer: ${q.options[picked!]}'),
            if (skipped) const Text('You skipped this question.'),
            const SizedBox(height: 4),
            Text(
              'Correct answer: ${q.options[q.correctIndex]}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (q.explanation.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(q.explanation),
            ],
          ],
        ),
      ),
    );
  }
}

class _InstantResult extends StatelessWidget {
  const _InstantResult({
    required this.correct,
    required this.correctText,
    required this.explanation,
  });

  final bool correct;
  final String correctText;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.danger;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : 'Wrong',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 6),
            Text(
              'Correct answer: $correctText',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
          if (explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(explanation),
          ],
        ],
      ),
    );
  }
}
