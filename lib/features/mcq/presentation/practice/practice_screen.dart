import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../domain/entities/question.dart';
import '../providers/mcq_providers.dart';

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({
    super.key,
    this.nodeFilter,
    this.difficultyFilter,
  });

  final String? nodeFilter;
  final String? difficultyFilter;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  List<Question> _questions = [];
  bool _loading = true;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _submitted = false;
  DateTime _questionStartedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final repo = ref.read(mcqRepositoryProvider);
    final list = await repo.getQuestions(
      chapter: widget.nodeFilter,
      difficulty: widget.difficultyFilter,
      limit: 20,
    );
    if (!mounted) return;
    setState(() {
      _questions = list;
      _loading = false;
      _currentIndex = 0;
      _selectedOption = null;
      _submitted = false;
      _questionStartedAt = DateTime.now();
    });
  }

  Future<void> _submitCurrent() async {
    if (_selectedOption == null || _submitted || _questions.isEmpty) return;
    final question = _questions[_currentIndex];
    final elapsedSec = DateTime.now().difference(_questionStartedAt).inSeconds;
    final attemptId = 'att_${DateTime.now().microsecondsSinceEpoch}';

    await ref.read(submitAnswerUseCaseProvider).call(
      attemptId: attemptId,
      question: question,
      selectedIndex: _selectedOption!,
      mode: 'practice',
      timeTakenSec: elapsedSec,
    );

    if (!mounted) return;
    setState(() => _submitted = true);
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
        _submitted = false;
        _questionStartedAt = DateTime.now();
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _questions.isEmpty
              ? 'Practice Mode'
              : 'Practice (${_currentIndex + 1}/${_questions.length})',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync now',
            onPressed: () async {
              await ref.read(syncEngineProvider).syncNow();
              await _loadQuestions();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _questions.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No local questions found yet.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  await ref.read(syncEngineProvider).syncNow();
                  await _loadQuestions();
                },
                child: const Text('Sync Questions from Firestore'),
              ),
            ],
          ),
        ),
      )
          : _buildQuestionView(context, _questions[_currentIndex]),
    );
  }

  Widget _buildQuestionView(BuildContext context, Question question) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Difficulty: ${question.difficulty}',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        Text(
          question.prompt,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        RadioGroup<int>(
          groupValue: _selectedOption,
          onChanged: (val) {
            if (_submitted) return;
            setState(() => _selectedOption = val);
          },
          child: Column(
            children: [
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RadioListTile<int>(
                    value: i,
                    enabled: !_submitted,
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
        const SizedBox(height: 12),
        if (!_submitted)
          FilledButton(
            onPressed: _selectedOption == null ? null : _submitCurrent,
            child: const Text('Check Answer'),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedOption == question.correctIndex
                        ? 'Correct!'
                        : 'Incorrect — Correct option: ${question.options[question.correctIndex]}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (question.explanation.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(question.explanation),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _nextQuestion,
            child: Text(
              _currentIndex + 1 < _questions.length ? 'Next Question' : 'Finish Session',
            ),
          ),
        ],
      ],
    );
  }
}