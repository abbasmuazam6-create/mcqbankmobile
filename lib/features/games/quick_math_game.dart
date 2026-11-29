import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'game_framework.dart';

class _MathLevel {
  const _MathLevel(this.target, this.seconds, this.lives, this.range, this.ops);
  final int target;
  final int seconds;
  final int lives;
  final int range;

  /// Allowed operations: 0 add, 1 subtract, 2 multiply, 3 divide.
  final List<int> ops;
}

const _levels = [
  _MathLevel(6, 60, 3, 20, [0, 1]),
  _MathLevel(8, 60, 3, 50, [0, 1]),
  _MathLevel(10, 60, 3, 50, [0, 1, 2]),
  _MathLevel(12, 55, 3, 100, [0, 1, 2]),
  _MathLevel(14, 55, 3, 100, [0, 1, 2, 3]),
  _MathLevel(16, 50, 3, 150, [0, 1, 2, 3]),
  _MathLevel(18, 50, 2, 200, [0, 1, 2, 3]),
  _MathLevel(20, 45, 2, 300, [0, 1, 2, 3]),
];

_MathLevel _specFor(int level) {
  if (level <= _levels.length) return _levels[level - 1];
  final e = level - _levels.length;
  return _MathLevel(
    20 + e,
    (45 - e ~/ 2).clamp(30, 45),
    2,
    300 + 50 * e,
    const [0, 1, 2, 3],
  );
}

GameLevelsScreen quickMathLevels() => GameLevelsScreen(
      gameId: 'math',
      title: 'Quick Math',
      icon: Icons.calculate_rounded,
      color: AppColors.brand,
      rules: (l) {
        final s = _specFor(l);
        return 'Solve ${s.target} sums in ${s.seconds} seconds. '
            'You have ${s.lives} lives: every wrong answer costs one.';
      },
      builder: (l) => QuickMathGame(level: l),
    );

class QuickMathGame extends StatefulWidget {
  const QuickMathGame({super.key, required this.level});
  final int level;

  @override
  State<QuickMathGame> createState() => _QuickMathGameState();
}

class _QuickMathGameState extends State<QuickMathGame>
    with GameTimerMixin<QuickMathGame> {
  late final _MathLevel _spec = _specFor(widget.level);
  final _rng = math.Random();
  int _solved = 0;
  late int _lives = _spec.lives;
  String _question = '';
  int _answer = 0;
  List<int> _options = const [];
  int? _picked;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _next();
    startTimer(_spec.seconds, () => _finish(false, 'Time is up.'));
  }

  void _finish(bool won, String message) {
    if (_done) return;
    _done = true;
    stopTimer();
    var stars = 0;
    if (won) {
      final ratio = timeLeft / _spec.seconds;
      stars = ratio >= 0.4 ? 3 : (ratio >= 0.2 ? 2 : 1);
    }
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        Navigator.of(context)
            .pop(GameOutcome(won: won, stars: stars, message: message));
      }
    });
  }

  void _next() {
    final op = _spec.ops[_rng.nextInt(_spec.ops.length)];
    final r = _spec.range;
    int a, b, ans;
    String sym;
    switch (op) {
      case 0:
        a = 2 + _rng.nextInt(r);
        b = 2 + _rng.nextInt(r);
        ans = a + b;
        sym = '+';
      case 1:
        a = 5 + _rng.nextInt(r);
        b = 1 + _rng.nextInt(a - 1);
        ans = a - b;
        sym = '−';
      case 2:
        final cap = (r ~/ 10).clamp(6, 15);
        a = 2 + _rng.nextInt(cap);
        b = 2 + _rng.nextInt(cap);
        ans = a * b;
        sym = '×';
      default:
        b = 2 + _rng.nextInt(11);
        ans = 2 + _rng.nextInt(12);
        a = b * ans;
        sym = '÷';
    }
    final opts = <int>{ans};
    while (opts.length < 4) {
      final delta = 1 + _rng.nextInt(10);
      final v = ans + (_rng.nextBool() ? delta : -delta);
      if (v >= 0) opts.add(v);
    }
    _question = '$a $sym $b';
    _answer = ans;
    _options = opts.toList()..shuffle(_rng);
    _picked = null;
  }

  Future<void> _choose(int value) async {
    if (_done || _picked != null) return;
    setState(() {
      _picked = value;
      if (value == _answer) {
        _solved += 1;
      } else {
        _lives -= 1;
      }
    });
    if (_solved >= _spec.target) {
      _finish(true, 'You solved $_solved sums with $timeLeft s to spare.');
      return;
    }
    if (_lives <= 0) {
      _finish(false, 'You ran out of lives.');
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted && !_done) setState(_next);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Quick Math · Level ${widget.level}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GameHud(
              timeLeft: timeLeft,
              lives: _lives,
              maxLives: _spec.lives,
              progress: '$_solved/${_spec.target}',
            ),
            const Spacer(),
            Text(
              _question,
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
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
                    style: _picked == null
                        ? null
                        : FilledButton.styleFrom(
                            backgroundColor: o == _answer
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
