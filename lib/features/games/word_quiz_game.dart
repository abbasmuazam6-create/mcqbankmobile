import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../vocabulary/vocab_words.dart';
import 'game_framework.dart';

class _QuizLevel {
  const _QuizLevel(this.rounds, this.secondsPerQuestion, this.lives);
  final int rounds;
  final int secondsPerQuestion;
  final int lives;
}

const _levels = [
  _QuizLevel(6, 20, 3),
  _QuizLevel(7, 18, 3),
  _QuizLevel(8, 16, 3),
  _QuizLevel(9, 14, 3),
  _QuizLevel(10, 12, 3),
  _QuizLevel(11, 11, 2),
  _QuizLevel(12, 10, 2),
  _QuizLevel(14, 8, 2),
];

_QuizLevel _specFor(int level) {
  if (level <= _levels.length) return _levels[level - 1];
  final e = level - _levels.length;
  return _QuizLevel(
    (14 + e ~/ 2).clamp(14, 25),
    (8 - e ~/ 3).clamp(5, 8),
    2,
  );
}

GameLevelsScreen wordQuizLevels() => GameLevelsScreen(
      gameId: 'wordquiz',
      title: 'Word Quiz',
      icon: Icons.translate_rounded,
      color: AppColors.warning,
      rules: (l) {
        final s = _specFor(l);
        return 'Answer ${s.rounds} words. You get ${s.secondsPerQuestion} '
            'seconds per word and ${s.lives} lives: a wrong answer or a '
            'timeout costs one.';
      },
      builder: (l) => WordQuizGame(level: l),
    );

class WordQuizGame extends StatefulWidget {
  const WordQuizGame({super.key, required this.level});
  final int level;

  @override
  State<WordQuizGame> createState() => _WordQuizGameState();
}

class _WordQuizGameState extends State<WordQuizGame>
    with GameTimerMixin<WordQuizGame> {
  late final _QuizLevel _spec = _specFor(widget.level);
  final _rng = math.Random();
  late final List<VocabWord> _deck =
      ([...kVocabWords]..shuffle(_rng)).take(_spec.rounds).toList();
  int _round = 0;
  late int _lives = _spec.lives;
  List<VocabWord> _options = const [];
  int? _picked;
  bool _timedOut = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  void _prepare() {
    final correct = _deck[_round];
    final others = ([...kVocabWords]..remove(correct))..shuffle(_rng);
    _options = [correct, ...others.take(3)]..shuffle(_rng);
    _picked = null;
    _timedOut = false;
    startTimer(_spec.secondsPerQuestion, _onTimeout);
  }

  void _onTimeout() {
    if (_picked != null || _done) return;
    setState(() {
      _timedOut = true;
      _lives -= 1;
    });
    if (_lives <= 0) _finish(false, 'You ran out of lives.');
  }

  void _choose(int i) {
    if (_picked != null || _timedOut || _done) return;
    stopTimer();
    setState(() {
      _picked = i;
      if (_options[i] != _deck[_round]) _lives -= 1;
    });
    if (_lives <= 0) _finish(false, 'You ran out of lives.');
  }

  void _advance() {
    if (_done) return;
    if (_round + 1 >= _spec.rounds) {
      final stars = _lives >= _spec.lives ? 3 : (_lives >= 2 ? 2 : 1);
      _finish(true, 'You kept $_lives ${_lives == 1 ? 'life' : 'lives'}.',
          stars: stars);
      return;
    }
    setState(() {
      _round += 1;
      _prepare();
    });
  }

  void _finish(bool won, String message, {int stars = 0}) {
    if (_done) return;
    _done = true;
    stopTimer();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        Navigator.of(context)
            .pop(GameOutcome(won: won, stars: stars, message: message));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final word = _deck[_round];
    final answered = _picked != null || _timedOut;

    return Scaffold(
      appBar: AppBar(title: Text('Word Quiz · Level ${widget.level}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GameHud(
            timeLeft: timeLeft,
            lives: _lives,
            maxLives: _spec.lives,
            progress: '${_round + 1}/${_spec.rounds}',
          ),
          const SizedBox(height: 20),
          Text('What does this word mean?', style: textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            word.word,
            style:
                textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(word.type,
              style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 18),
          for (var i = 0; i < _options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnswerTile(
                text: _options[i].meaning,
                state: !answered
                    ? AnswerTileState.idle
                    : (_options[i] == word
                        ? AnswerTileState.correct
                        : (i == _picked
                            ? AnswerTileState.wrong
                            : AnswerTileState.idle)),
                onTap: () => _choose(i),
              ),
            ),
          if (answered) ...[
            if (_timedOut)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('Time is up for this word.'),
              ),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                'اردو: ${word.urdu}',
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            Text('“${word.example}”',
                style: textTheme.bodyMedium
                    ?.copyWith(fontStyle: FontStyle.italic)),
            const SizedBox(height: 14),
            if (!_done)
              FilledButton(
                onPressed: _advance,
                child: Text(
                    _round + 1 >= _spec.rounds ? 'Finish' : 'Next word'),
              ),
          ],
        ],
      ),
    );
  }
}
