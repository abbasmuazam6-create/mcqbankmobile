import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'game_framework.dart';

class _PatternLevel {
  const _PatternLevel(this.rounds, this.seconds, this.lives, this.tier);
  final int rounds;
  final int seconds; // per question
  final int lives;
  final int tier;
}

const _levels = [
  _PatternLevel(6, 20, 3, 1),
  _PatternLevel(7, 18, 3, 1),
  _PatternLevel(8, 18, 3, 2),
  _PatternLevel(8, 16, 3, 2),
  _PatternLevel(9, 15, 3, 3),
  _PatternLevel(10, 14, 3, 3),
  _PatternLevel(10, 13, 2, 4),
  _PatternLevel(12, 12, 2, 4),
];

_PatternLevel _specFor(int level) {
  if (level <= _levels.length) return _levels[level - 1];
  final e = level - _levels.length;
  return _PatternLevel(
    (12 + e ~/ 2).clamp(12, 20),
    (12 - e ~/ 3).clamp(7, 12),
    2,
    4,
  );
}

GameLevelsScreen numberPatternLevels() => GameLevelsScreen(
      gameId: 'pattern',
      title: 'Number Pattern',
      icon: Icons.pin_rounded,
      color: const Color(0xFFEC4899),
      rules: (l) {
        final s = _specFor(l);
        return 'Find the missing number in ${s.rounds} sequences. '
            '${s.seconds} seconds each, ${s.lives} lives.';
      },
      builder: (l) => NumberPatternGame(level: l),
    );

class _Puzzle {
  const _Puzzle(this.shown, this.answer);
  final List<int> shown;
  final int answer;
}

class NumberPatternGame extends StatefulWidget {
  const NumberPatternGame({super.key, required this.level});
  final int level;

  @override
  State<NumberPatternGame> createState() => _NumberPatternGameState();
}

class _NumberPatternGameState extends State<NumberPatternGame>
    with GameTimerMixin<NumberPatternGame> {
  late final _PatternLevel _spec = _specFor(widget.level);
  final _rng = math.Random();
  int _round = 0;
  late int _lives = _spec.lives;
  late _Puzzle _puzzle;
  List<int> _options = const [];
  int? _picked;
  bool _timedOut = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  /// Builds a sequence of 6 terms; the first 5 are shown, the 6th is hidden.
  List<int> _sequence() {
    final kind = _rng.nextInt(_spec.tier * 2).clamp(0, 7);
    final start = 1 + _rng.nextInt(15);
    final seq = <int>[];
    switch (kind) {
      case 0:
      case 1:
        final d = 2 + _rng.nextInt(8);
        for (var i = 0; i < 6; i++) {
          seq.add(start + d * i);
        }
      case 2:
        final r = 2 + _rng.nextInt(2);
        var v = 1 + _rng.nextInt(4);
        for (var i = 0; i < 6; i++) {
          seq.add(v);
          v *= r;
        }
      case 3:
        final d = 5 + _rng.nextInt(10);
        for (var i = 0; i < 6; i++) {
          seq.add(100 - d * i);
        }
      case 4:
        var v = start;
        for (var i = 0; i < 6; i++) {
          seq.add(v);
          v += i + 1; // differences grow by one
        }
      case 5:
        for (var i = 1; i <= 6; i++) {
          seq.add(i * i + start % 5);
        }
      case 6:
        var a = 1 + _rng.nextInt(3);
        var b = a + 1 + _rng.nextInt(3);
        for (var i = 0; i < 6; i++) {
          seq.add(a);
          final c = a + b;
          a = b;
          b = c;
        }
      default:
        final add = 2 + _rng.nextInt(4);
        var v = 1 + _rng.nextInt(5);
        for (var i = 0; i < 6; i++) {
          seq.add(v);
          v = i.isEven ? v + add : v * 2;
        }
    }
    return seq;
  }

  void _prepare() {
    final seq = _sequence();
    _puzzle = _Puzzle(seq.sublist(0, 5), seq[5]);
    final opts = <int>{_puzzle.answer};
    while (opts.length < 4) {
      final delta = 1 + _rng.nextInt(math.max(3, _puzzle.answer.abs() ~/ 5));
      opts.add(_puzzle.answer + (_rng.nextBool() ? delta : -delta));
    }
    _options = opts.toList()..shuffle(_rng);
    _picked = null;
    _timedOut = false;
    startTimer(_spec.seconds, _onTimeout);
  }

  void _onTimeout() {
    if (_picked != null || _done) return;
    setState(() {
      _timedOut = true;
      _lives -= 1;
    });
    if (_lives <= 0) {
      _finish(false, 'You ran out of lives.');
    } else {
      Future<void>.delayed(const Duration(milliseconds: 900), _advance);
    }
  }

  void _choose(int value) {
    if (_picked != null || _timedOut || _done) return;
    stopTimer();
    setState(() {
      _picked = value;
      if (value != _puzzle.answer) _lives -= 1;
    });
    if (_lives <= 0) {
      _finish(false, 'You ran out of lives.');
      return;
    }
    Future<void>.delayed(const Duration(milliseconds: 800), _advance);
  }

  void _advance() {
    if (!mounted || _done) return;
    if (_round + 1 >= _spec.rounds) {
      final stars = _lives >= _spec.lives ? 3 : (_lives >= 2 ? 2 : 1);
      _finish(true, 'Pattern master! You kept $_lives lives.', stars: stars);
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
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        Navigator.of(context)
            .pop(GameOutcome(won: won, stars: stars, message: message));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final answered = _picked != null || _timedOut;

    return Scaffold(
      appBar: AppBar(title: Text('Number Pattern · Level ${widget.level}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GameHud(
              timeLeft: timeLeft,
              lives: _lives,
              maxLives: _spec.lives,
              progress: '${_round + 1}/${_spec.rounds}',
            ),
            const SizedBox(height: 24),
            Text('What number comes next?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in _puzzle.shown)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$n',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: answered
                        ? AppColors.success.withValues(alpha: 0.25)
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.primary, width: 2),
                  ),
                  child: Text(answered ? '${_puzzle.answer}' : '?',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const Spacer(),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final o in _options)
                  FilledButton.tonal(
                    style: !answered
                        ? null
                        : FilledButton.styleFrom(
                            backgroundColor: o == _puzzle.answer
                                ? AppColors.success.withValues(alpha: 0.35)
                                : (o == _picked
                                    ? AppColors.danger.withValues(alpha: 0.35)
                                    : scheme.surfaceContainerHighest),
                          ),
                    onPressed: () => _choose(o),
                    child: Text('$o', style: const TextStyle(fontSize: 22)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
