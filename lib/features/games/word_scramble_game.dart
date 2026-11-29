import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../vocabulary/vocab_words.dart';
import 'game_framework.dart';

class _ScrambleLevel {
  const _ScrambleLevel(this.rounds, this.minLen, this.seconds, this.lives, this.hints);
  final int rounds;
  final int minLen;
  final int seconds; // per word
  final int lives;
  final int hints;
}

const _levels = [
  _ScrambleLevel(4, 5, 50, 3, 3),
  _ScrambleLevel(4, 5, 45, 3, 3),
  _ScrambleLevel(5, 6, 45, 3, 2),
  _ScrambleLevel(5, 6, 40, 3, 2),
  _ScrambleLevel(5, 7, 40, 3, 2),
  _ScrambleLevel(6, 7, 35, 3, 1),
  _ScrambleLevel(6, 8, 35, 2, 1),
  _ScrambleLevel(7, 8, 30, 2, 1),
];

_ScrambleLevel _specFor(int level) {
  if (level <= _levels.length) return _levels[level - 1];
  final e = level - _levels.length;
  return _ScrambleLevel(
    (7 + e ~/ 3).clamp(7, 12),
    (8 + e ~/ 4).clamp(8, 10),
    (30 - e ~/ 2).clamp(18, 30),
    2,
    1,
  );
}

GameLevelsScreen wordScrambleLevels() => GameLevelsScreen(
      gameId: 'scramble',
      title: 'Word Scramble',
      icon: Icons.shuffle_rounded,
      color: const Color(0xFF8B5CF6),
      rules: (l) {
        final s = _specFor(l);
        return 'Unscramble ${s.rounds} words, ${s.seconds} seconds each. '
            'Wrong guesses cost a life (you have ${s.lives}). '
            'You can use ${s.hints} hint${s.hints == 1 ? '' : 's'}.';
      },
      builder: (l) => WordScrambleGame(level: l),
    );

class WordScrambleGame extends StatefulWidget {
  const WordScrambleGame({super.key, required this.level});
  final int level;

  @override
  State<WordScrambleGame> createState() => _WordScrambleGameState();
}

class _WordScrambleGameState extends State<WordScrambleGame>
    with GameTimerMixin<WordScrambleGame> {
  late final _ScrambleLevel _spec = _specFor(widget.level);
  final _rng = math.Random();
  late final List<VocabWord> _deck = _pickWords();
  int _round = 0;
  late int _lives = _spec.lives;
  late int _hints = _spec.hints;
  late List<String> _letters;
  final List<int> _picked = [];
  bool _done = false;
  bool _shake = false;

  List<VocabWord> _pickWords() {
    final fits = kVocabWords
        .where((w) => w.word.length >= _spec.minLen && w.word.length <= _spec.minLen + 3)
        .toList()
      ..shuffle(_rng);
    final pool = fits.length >= _spec.rounds
        ? fits
        : ([...kVocabWords]..shuffle(_rng));
    return pool.take(_spec.rounds).toList();
  }

  String get _target => _deck[_round].word.toUpperCase();

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  void _prepare() {
    var letters = _target.split('')..shuffle(_rng);
    var guard = 0;
    while (letters.join() == _target && guard++ < 10) {
      letters = _target.split('')..shuffle(_rng);
    }
    _letters = letters;
    _picked.clear();
    startTimer(_spec.seconds, _onTimeout);
  }

  void _onTimeout() {
    if (_done) return;
    setState(() => _lives -= 1);
    if (_lives <= 0) {
      _finish(false, 'You ran out of lives.');
    } else {
      _nextWord(skipped: true);
    }
  }

  String get _answer => _picked.map((i) => _letters[i]).join();

  void _tapLetter(int i) {
    if (_done || _picked.contains(i)) return;
    setState(() => _picked.add(i));
    if (_picked.length == _target.length) _check();
  }

  void _check() {
    if (_answer == _target) {
      stopTimer();
      _nextWord();
    } else {
      setState(() {
        _lives -= 1;
        _shake = true;
        _picked.clear();
      });
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => _shake = false);
      });
      if (_lives <= 0) _finish(false, 'You ran out of lives.');
    }
  }

  void _nextWord({bool skipped = false}) {
    if (_round + 1 >= _spec.rounds) {
      final stars = _lives >= _spec.lives ? 3 : (_lives >= 2 ? 2 : 1);
      _finish(true, 'You unscrambled every word!', stars: stars);
      return;
    }
    setState(() {
      _round += 1;
      _prepare();
    });
  }

  void _hint() {
    if (_hints <= 0 || _done) return;
    // Keep the correct prefix, then place the next correct letter.
    var keep = 0;
    while (keep < _picked.length && _letters[_picked[keep]] == _target[keep]) {
      keep++;
    }
    final next = _target[keep];
    final idx = List.generate(_letters.length, (i) => i)
        .firstWhere((i) => _letters[i] == next && !_picked.sublist(0, keep).contains(i));
    setState(() {
      _hints -= 1;
      _picked
        ..removeRange(keep, _picked.length)
        ..add(idx);
    });
    if (_picked.length == _target.length) _check();
  }

  void _finish(bool won, String message, {int stars = 0}) {
    if (_done) return;
    _done = true;
    stopTimer();
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.of(context)
            .pop(GameOutcome(won: won, stars: stars, message: message));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final word = _deck[_round];

    return Scaffold(
      appBar: AppBar(title: Text('Word Scramble · Level ${widget.level}')),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CLUE', style: textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(word.meaning, style: textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(word.urdu,
                        style: textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            transform: Matrix4.translationValues(_shake ? 8 : 0, 0, 0),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _target.length; i++)
                  Container(
                    width: 40,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < _picked.length
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(
                      i < _picked.length ? _letters[_picked[i]] : '',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _letters.length; i++)
                Opacity(
                  opacity: _picked.contains(i) ? 0.25 : 1,
                  child: Material(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _tapLetter(i),
                      child: SizedBox(
                        width: 46,
                        height: 52,
                        child: Center(
                          child: Text(
                            _letters[i],
                            style: TextStyle(
                              color: scheme.onPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(120, 46)),
                onPressed: _picked.isEmpty
                    ? null
                    : () => setState(() => _picked.removeLast()),
                icon: const Icon(Icons.backspace_outlined),
                label: const Text('Undo'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(140, 46)),
                onPressed: _hints > 0 ? _hint : null,
                icon: const Icon(Icons.lightbulb_outline, color: AppColors.warning),
                label: Text('Hint ($_hints)'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
