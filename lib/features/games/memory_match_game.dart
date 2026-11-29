import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'game_framework.dart';

class _MemoryLevel {
  const _MemoryLevel(this.pairs, this.cols, this.moves, this.seconds);
  final int pairs;
  final int cols;
  final int moves;
  final int seconds;
}

const _levels = [
  _MemoryLevel(3, 3, 10, 45),
  _MemoryLevel(4, 4, 12, 60),
  _MemoryLevel(6, 4, 16, 75),
  _MemoryLevel(8, 4, 20, 90),
  _MemoryLevel(10, 5, 24, 100),
  _MemoryLevel(12, 4, 28, 120),
  _MemoryLevel(15, 5, 34, 140),
  _MemoryLevel(18, 6, 40, 160),
];

/// Levels beyond the table get harder forever: more pairs (up to 24), then
/// fewer spare moves and less time.
_MemoryLevel _specFor(int level) {
  if (level <= _levels.length) return _levels[level - 1];
  final e = level - _levels.length;
  final pairs = (18 + e ~/ 2).clamp(18, 24);
  final cols = pairs > 20 ? 6 : 6;
  final spare = (12 - e ~/ 2).clamp(3, 12);
  final seconds = (160 - 4 * e).clamp(pairs * 4, 160);
  return _MemoryLevel(pairs, cols, pairs * 2 + spare, seconds);
}

const _symbols = [
  '📚', '✏️', '🧠', '🔬', '🌍', '🧮', '💡', '🎯', '🚀', '🎨',
  '🎵', '⚽', '🍎', '🌙', '⭐', '🔑', '🧩', '🏆',
  '🌈', '🔥', '🎲', '🪁', '🦉', '🧭',
];

GameLevelsScreen memoryMatchLevels() => GameLevelsScreen(
      gameId: 'memory',
      title: 'Memory Match',
      icon: Icons.grid_view_rounded,
      color: AppColors.success,
      rules: (l) {
        final s = _specFor(l);
        return 'Find all ${s.pairs} pairs using at most ${s.moves} moves '
            'within ${s.seconds} seconds. A move is two cards turned over.';
      },
      builder: (l) => MemoryMatchGame(level: l),
    );

class MemoryMatchGame extends StatefulWidget {
  const MemoryMatchGame({super.key, required this.level});
  final int level;

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame>
    with GameTimerMixin<MemoryMatchGame> {
  late final _MemoryLevel _spec = _specFor(widget.level);
  late List<String> _cards;
  final Set<int> _matched = {};
  final List<int> _open = [];
  int _moves = 0;
  bool _locked = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final picked = ([..._symbols]..shuffle()).take(_spec.pairs).toList();
    _cards = [...picked, ...picked]..shuffle();
    startTimer(_spec.seconds, () => _finish(false, 'Time ran out.'));
  }

  void _finish(bool won, String message) {
    if (_done) return;
    _done = true;
    stopTimer();
    var stars = 0;
    if (won) {
      stars = _moves <= _spec.pairs * 1.6
          ? 3
          : (_moves <= _spec.pairs * 2.2 ? 2 : 1);
    }
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (mounted) {
        Navigator.of(context).pop(
          GameOutcome(won: won, stars: stars, message: message),
        );
      }
    });
  }

  Future<void> _tap(int i) async {
    if (_done || _locked || _matched.contains(i) || _open.contains(i)) return;
    setState(() => _open.add(i));
    if (_open.length < 2) return;

    _locked = true;
    final a = _open[0];
    final b = _open[1];
    setState(() => _moves += 1);
    if (_cards[a] == _cards[b]) {
      setState(() {
        _matched..add(a)..add(b);
        _open.clear();
        _locked = false;
      });
      if (_matched.length == _cards.length) {
        _finish(true, 'All pairs found in $_moves moves.');
        return;
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() {
        _open.clear();
        _locked = false;
      });
    }
    if (_moves >= _spec.moves && _matched.length < _cards.length) {
      _finish(false, 'You used all ${_spec.moves} moves.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Memory Match · Level ${widget.level}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GameHud(
              timeLeft: timeLeft,
              movesLeft: (_spec.moves - _moves).clamp(0, 999),
              progress: '${_matched.length ~/ 2}/${_spec.pairs} pairs',
            ),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _spec.cols,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, i) {
                  final shown = _open.contains(i) || _matched.contains(i);
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _matched.contains(i)
                            ? AppColors.success.withValues(alpha: 0.2)
                            : (shown
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(shown ? _cards[i] : '?',
                              style: const TextStyle(fontSize: 28)),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
