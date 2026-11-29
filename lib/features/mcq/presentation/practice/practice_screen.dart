import '../../../mentor/tutorial.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/widgets/result_hero.dart';
import '../../../../core/web/web_progress_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/option_tile.dart';
import '../../../gamification/domain/entities/player_stats.dart';
import '../../domain/entities/question.dart';
import '../providers/mcq_providers.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({
    super.key,
    this.nodeFilter,
    this.difficultyFilter,
    this.title,
    this.limit = 20,
    this.mistakesOnly = false,
    this.unattemptedOnly = false,
  });

  /// Subject / chapter / topic id to practice. Null means "all questions".
  final String? nodeFilter;
  final String? difficultyFilter;

  /// Shown in the app bar, e.g. the chapter name.
  final String? title;
  final int limit;

  /// Practice only the questions that are due in the mistake bank.
  final bool mistakesOnly;

  /// Skip questions the student has already answered.
  final bool unattemptedOnly;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  List<Question> _questions = [];
  bool _loading = true;
  bool _syncing = false;
  bool _finished = false;
  int _currentIndex = 0;
  int _correctCount = 0;
  int _combo = 0;
  int _bestCombo = 0;
  int _sessionXp = 0;
  int? _selectedOption;
  bool _submitted = false;
  // Answers already checked, so the student can step back and review them.
  final Map<int, int> _answers = {};
  final Set<int> _checked = {};
  bool _reported = false;
  DateTime _sessionStart = DateTime.now();
  DateTime _questionStartedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  String get _screenTitle {
    final t = widget.title?.trim();
    if (t != null && t.isNotEmpty) return t;
    if (widget.mistakesOnly) return 'Mistake Review';
    return 'Practice';
  }

  Future<void> _loadQuestions() async {
    final repo = ref.read(mcqRepositoryProvider);
    final list = widget.mistakesOnly
        ? await repo.getDueMistakeQuestions(limit: widget.limit)
        : await repo.getQuestions(
            chapter: widget.nodeFilter,
            difficulty: widget.difficultyFilter,
            unattemptedOnly: widget.unattemptedOnly,
            limit: widget.limit,
          );
    if (!mounted) return;
    setState(() {
      _questions = list;
      _loading = false;
      _finished = false;
      _currentIndex = 0;
      _correctCount = 0;
      _combo = 0;
      _bestCombo = 0;
      _sessionXp = 0;
      _selectedOption = null;
      _submitted = false;
      _answers.clear();
      _checked.clear();
      _reported = false;
      _sessionStart = DateTime.now();
      _questionStartedAt = DateTime.now();
    });
  }

  Future<void> _syncAndReload() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      await ref.read(syncEngineProvider).syncNow();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sync. Check your connection.')),
        );
      }
    }
    await _loadQuestions();
    if (mounted) setState(() => _syncing = false);
  }

  Future<void> _submitCurrent() async {
    if (_selectedOption == null || _submitted || _questions.isEmpty) return;
    final question = _questions[_currentIndex];
    final elapsedSec = DateTime.now().difference(_questionStartedAt).inSeconds;
    final attemptId = 'att_${DateTime.now().microsecondsSinceEpoch}';
    final isCorrect = _selectedOption == question.correctIndex;

    // Show the result immediately; saving happens in the background.
    setState(() {
      _submitted = true;
      _answers[_currentIndex] = _selectedOption!;
      _checked.add(_currentIndex);
      if (isCorrect) {
        _correctCount += 1;
        _combo += 1;
        if (_combo > _bestCombo) _bestCombo = _combo;
        _sessionXp += PlayerStats.xpPerCorrect;
      } else {
        _combo = 0;
        _sessionXp += PlayerStats.xpPerWrong;
      }
    });

    await ref.read(submitAnswerUseCaseProvider).call(
          attemptId: attemptId,
          question: question,
          selectedIndex: _selectedOption!,
          mode: widget.mistakesOnly ? 'mistakes' : 'practice',
          timeTakenSec: elapsedSec,
        );
  }

  void _goTo(int index) {
    setState(() {
      _currentIndex = index;
      _selectedOption = _answers[index];
      _submitted = _checked.contains(index);
      _questionStartedAt = DateTime.now();
    });
  }

  /// Sends the finished (or abandoned) session to the same place the web app
  /// writes to, so history, mistakes and the leaderboard match across devices.
  void _report() {
    if (_reported || _answers.isEmpty) return;
    _reported = true;
    final items = [
      for (final e in _answers.entries)
        AnsweredQuestion(_questions[e.key], e.value),
    ];
    ref.read(webProgressServiceProvider).recordSession(
          mode: widget.mistakesOnly ? 'mistakes' : 'practice',
          title: _screenTitle,
          answers: items,
          durationSec: DateTime.now().difference(_sessionStart).inSeconds,
        );
  }

  @override
  void dispose() {
    _report();
    super.dispose();
  }

  void _previousQuestion() {
    if (_currentIndex > 0) _goTo(_currentIndex - 1);
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      _goTo(_currentIndex + 1);
    } else {
      _report();
      setState(() => _finished = true);
    }
  }

  Future<void> _toggleBookmark(Question q) async {
    final next = !q.isBookmarked;
    await ref.read(mcqRepositoryProvider).toggleBookmark(
          questionId: q.id,
          isBookmarked: next,
        );
    if (!mounted) return;
    setState(() {
      _questions[_currentIndex] = Question(
        id: q.id,
        nodeId: q.nodeId,
        nodeLevel: q.nodeLevel,
        topicId: q.topicId,
        path: q.path,
        difficulty: q.difficulty,
        prompt: q.prompt,
        options: q.options,
        correctIndex: q.correctIndex,
        explanation: q.explanation,
        isBookmarked: next,
        bookmarkFolder: q.bookmarkFolder,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasQuestions = !_loading && _questions.isNotEmpty && !_finished;

    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (hasQuestions && _combo >= 2)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(
                  Icons.local_fire_department,
                  size: 18,
                  color: AppColors.warning,
                ),
                label: Text('$_combo in a row'),
              ),
            ),
          if (hasQuestions)
            IconButton(
              tooltip: _questions[_currentIndex].isBookmarked
                  ? 'Remove bookmark'
                  : 'Bookmark question',
              icon: Icon(
                _questions[_currentIndex].isBookmarked
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
              onPressed: () => _toggleBookmark(_questions[_currentIndex]),
            ),
        ],
        bottom: hasQuestions
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: (_currentIndex + (_submitted ? 1 : 0)) /
                      _questions.length,
                  minHeight: 4,
                ),
              )
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
              ? _buildEmpty(context)
              : _finished
                  ? _buildSummary(context)
                  : _buildQuestionView(context, _questions[_currentIndex]),
    );
  }

  // ---------------------------------------------------------------------------

  Widget _buildEmpty(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String headline;
    final String body;
    if (widget.mistakesOnly) {
      headline = 'No mistakes to review';
      body = 'You are all caught up. Questions you get wrong will show up '
          'here for spaced-repetition practice.';
    } else if (widget.nodeFilter != null) {
      headline = 'No questions here yet';
      body = 'There are no downloaded questions for this topic. Sync to '
          'fetch the latest ones, or pick another topic.';
    } else {
      headline = 'No questions downloaded';
      body = 'Sync to download the question bank so you can practice, even '
          'offline.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                widget.mistakesOnly
                    ? Icons.verified_outlined
                    : Icons.cloud_download_outlined,
                size: 40,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              headline,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            if (!widget.mistakesOnly)
              FilledButton.icon(
                onPressed: _syncing ? null : _syncAndReload,
                icon: _syncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(_syncing ? 'Syncing…' : 'Sync questions'),
              ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final answered = _answers.length;
    final wrong = answered - _correctCount;
    final skipped = _questions.length - answered;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ResultHero(
          correct: _correctCount,
          wrong: wrong < 0 ? 0 : wrong,
          skipped: skipped < 0 ? 0 : skipped,
          xp: _sessionXp,
          bestCombo: _bestCombo,
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () {
            setState(() => _loading = true);
            _loadQuestions();
          },
          icon: const Icon(Icons.replay),
          label: const Text('Practice again'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.leaderboard),
          icon: const Icon(Icons.emoji_events_rounded),
          label: const Text('See leaderboard'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Done'),
        ),
        const SizedBox(height: 14),
        Text(
          'Review your answers',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _questions.length; i++) _reviewTile(context, i),
      ],
    );
  }

  Widget _reviewTile(BuildContext context, int i) {
    final q = _questions[i];
    final picked = _answers[i];
    final skipped = picked == null;
    final ok = picked == q.correctIndex;
    final color = skipped
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (ok ? AppColors.success : AppColors.danger);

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
              skipped ? Icons.remove : (ok ? Icons.check : Icons.close),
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
            if (!skipped && !ok && picked < q.options.length)
              Text('Your answer: ${q.options[picked]}'),
            if (skipped) const Text('You skipped this question.'),
            const SizedBox(height: 4),
            if (q.correctIndex >= 0 && q.correctIndex < q.options.length)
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

  Widget _buildQuestionView(BuildContext context, Question question) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCorrect = _selectedOption == question.correctIndex;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Row(
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  _DifficultyChip(difficulty: question.difficulty),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    question.prompt,
                    style: textTheme.titleMedium?.copyWith(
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
                  child: _maybeTarget(
                    i == 0,
                    'practice_option_0',
                    OptionTile(
                    index: i,
                    text: question.options[i],
                    selected: _selectedOption == i,
                    revealed: _submitted,
                    isCorrectOption: i == question.correctIndex,
                    onTap: _submitted
                        ? null
                        : () => setState(() => _selectedOption = i),
                  ),
                  ),
                ),
              if (_submitted) ...[
                const SizedBox(height: 6),
                _FeedbackCard(
                  xp: isCorrect ? PlayerStats.xpPerCorrect : PlayerStats.xpPerWrong,
                  correct: isCorrect,
                  correctText: question.options[question.correctIndex],
                  explanation: question.explanation,
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                if (_currentIndex > 0) ...[
                  OutlinedButton.icon(
                    onPressed: _previousQuestion,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: TutorialTarget(
                    id: 'practice_primary',
                    child: _submitted
                      ? FilledButton(
                          onPressed: _nextQuestion,
                          child: Text(
                            _currentIndex + 1 < _questions.length
                                ? 'Next question'
                                : 'See results',
                          ),
                        )
                      : FilledButton(
                          onPressed:
                              _selectedOption == null ? null : _submitCurrent,
                          child: const Text('Check answer'),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Small building blocks
// -----------------------------------------------------------------------------

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({required this.difficulty});

  final String difficulty;

  @override
  Widget build(BuildContext context) {
    final d = difficulty.toLowerCase();
    final color = d == 'easy'
        ? AppColors.success
        : (d == 'hard' ? AppColors.danger : AppColors.warning);
    final label = d.isEmpty ? 'Medium' : d[0].toUpperCase() + d.substring(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.xp,
    required this.correct,
    required this.correctText,
    required this.explanation,
  });

  final int xp;
  final bool correct;
  final String correctText;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final color = correct ? AppColors.success : AppColors.danger;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle : Icons.info, color: color),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct!' : 'Not quite',
                style: textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '+$xp XP',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 8),
            Text('Correct answer: $correctText', style: textTheme.bodyMedium),
          ],
          if (explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              explanation,
              style: textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

Widget _maybeTarget(bool on, String id, Widget child) =>
    on ? TutorialTarget(id: id, child: child) : child;
