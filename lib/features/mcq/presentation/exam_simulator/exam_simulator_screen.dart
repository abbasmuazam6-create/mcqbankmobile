import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/question.dart';
import '../providers/mcq_providers.dart';

class ExamSimulatorScreen extends ConsumerStatefulWidget {
  const ExamSimulatorScreen({
    super.key,
    this.nodeFilter,
    this.durationMinutes = 15,
    this.questionLimit = 20,
    this.negativeMarkingPenalty = 0.25,
  });

  final String? nodeFilter;
  final int durationMinutes;
  final int questionLimit;
  final double negativeMarkingPenalty;

  @override
  ConsumerState<ExamSimulatorScreen> createState() => _ExamSimulatorScreenState();
}

class _ExamSimulatorScreenState extends ConsumerState<ExamSimulatorScreen> {
  List<Question> _questions = [];
  Map<int, int> _answersByIndex = {};
  Set<int> _flaggedIndices = {};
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
      limit: widget.questionLimit,
    );
    if (!mounted) return;
    setState(() {
      _questions = items;
      _loading = false;
      _startedAt = DateTime.now();
    });
    if (_questions.isNotEmpty) {
      _startTimer();
    }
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

  Future<void> _submitExam() async {
    if (_submitted) return;
    _timer?.cancel();
    setState(() => _submitted = true);

    final submitUseCase = ref.read(submitAnswerUseCaseProvider);
    final totalElapsed = DateTime.now().difference(_startedAt).inSeconds;
    final perQuestionSec = _questions.isEmpty ? 0 : (totalElapsed ~/ _questions.length);

    for (var i = 0; i < _questions.length; i++) {
      final selected = _answersByIndex[i];
      if (selected == null) continue;
      final q = _questions[i];
      await submitUseCase.call(
        attemptId: 'exam_${DateTime.now().microsecondsSinceEpoch}_$i',
        question: q,
        selectedIndex: selected,
        mode: 'exam',
        timeTakenSec: perQuestionSec,
      );
    }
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real Exam Simulator'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Chip(
                avatar: const Icon(Icons.timer_outlined, size: 18),
                label: Text(_formatClock(_remainingSeconds)),
              ),
            ),
          ),
          if (!_submitted && _questions.isNotEmpty)
            TextButton(
              onPressed: _submitExam,
              child: const Text('Submit'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
          ? const Center(child: Text('No questions available for this exam filter.'))
          : _submitted
          ? _buildSummary(context)
          : _buildExamBody(context),
    );
  }

  Widget _buildExamBody(BuildContext context) {
    final question = _questions[_currentIndex];
    final selectedOption = _answersByIndex[_currentIndex];
    final isFlagged = _flaggedIndices.contains(_currentIndex);

    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: _questions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final answered = _answersByIndex.containsKey(index);
              final flagged = _flaggedIndices.contains(index);
              final active = index == _currentIndex;

              return ChoiceChip(
                selected: active,
                label: Text(
                  flagged ? 'Q${index + 1} ⚑' : 'Q${index + 1}',
                ),
                backgroundColor: answered
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : null,
                onSelected: (_) => setState(() => _currentIndex = index),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  IconButton(
                    icon: Icon(isFlagged ? Icons.flag : Icons.flag_outlined),
                    tooltip: 'Flag question',
                    onPressed: () {
                      setState(() {
                        if (isFlagged) {
                          _flaggedIndices.remove(_currentIndex);
                        } else {
                          _flaggedIndices.add(_currentIndex);
                        }
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                question.prompt,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              RadioGroup<int>(
                groupValue: selectedOption,
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _answersByIndex[_currentIndex] = val);
                },
                child: Column(
                  children: [
                    for (var i = 0; i < question.options.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: RadioListTile<int>(
                          value: i,
                          title: Text(question.options[i]),
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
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
                  onPressed: _currentIndex + 1 < _questions.length
                      ? () => setState(() => _currentIndex += 1)
                      : _submitExam,
                  child: Text(
                    _currentIndex + 1 < _questions.length ? 'Next' : 'Finish Exam',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    var correctCount = 0;
    var wrongCount = 0;
    var unattemptedCount = 0;

    for (var i = 0; i < _questions.length; i++) {
      final picked = _answersByIndex[i];
      if (picked == null) {
        unattemptedCount += 1;
      } else if (picked == _questions[i].correctIndex) {
        correctCount += 1;
      } else {
        wrongCount += 1;
      }
    }

    final rawScore = correctCount - (wrongCount * widget.negativeMarkingPenalty);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exam Summary', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text('Correct: $correctCount'),
                Text('Incorrect: $wrongCount'),
                Text('Unattempted: $unattemptedCount'),
                const SizedBox(height: 8),
                Text(
                  'Net Score: ${rawScore.toStringAsFixed(2)} / ${_questions.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to Study Hub'),
        ),
      ],
    );
  }
}