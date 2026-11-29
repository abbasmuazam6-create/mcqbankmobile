import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../vocabulary/vocab_words.dart';

/// Small, quick games that warm the brain up between study sessions.
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Games')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Take a short break and sharpen your mind.',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          _GameCard(
            icon: Icons.calculate_rounded,
            color: AppColors.brand,
            title: 'Quick Math',
            subtitle: '60 seconds. Solve as many as you can.',
            onTap: () => _open(context, const _QuickMathGame()),
          ),
          _GameCard(
            icon: Icons.translate_rounded,
            color: AppColors.warning,
            title: 'Word Quiz',
            subtitle: 'Pick the right meaning. Grow your vocabulary.',
            onTap: () => _open(context, const _WordQuizGame()),
          ),
          _GameCard(
            icon: Icons.grid_view_rounded,
            color: AppColors.success,
            title: 'Memory Match',
            subtitle: 'Find all the matching pairs.',
            onTap: () => _open(context, const _MemoryGame()),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Quick Math
// -----------------------------------------------------------------------------

class _QuickMathGame extends StatefulWidget {
  const _QuickMathGame();

  @override
  State<_QuickMathGame> createState() => _QuickMathGameState();
}

class _QuickMathGameState extends State<_QuickMathGame> {
  static const _seconds = 60;
  final _rng = math.Random();
  Timer? _timer;
  int _left = _seconds;
  int _score = 0;
  int _streak = 0;
  bool _running = false;
  bool _over = false;
  String _question = '';
  int _answer = 0;
  List<int> _options = const [];
  int? _picked;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _left = _seconds;
      _score = 0;
      _streak = 0;
      _running = true;
      _over = false;
    });
    _next();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_left <= 1) {
        t.cancel();
        setState(() {
          _left = 0;
          _running = false;
          _over = true;
        });
      } else {
        setState(() => _left -= 1);
      }
    });
  }

  void _next() {
    final op = _rng.nextInt(3);
    int a, b, ans;
    String sym;
    if (op == 0) {
      a = 5 + _rng.nextInt(60);
      b = 5 + _rng.nextInt(60);
      ans = a + b;
      sym = '+';
    } else if (op == 1) {
      a = 20 + _rng.nextInt(80);
      b = 1 + _rng.nextInt(a - 1);
      ans = a - b;
      sym = '−';
    } else {
      a = 2 + _rng.nextInt(11);
      b = 2 + _rng.nextInt(11);
      ans = a * b;
      sym = '×';
    }
    final opts = <int>{ans};
    while (opts.length < 4) {
      final delta = 1 + _rng.nextInt(10);
      final v = ans + (_rng.nextBool() ? delta : -delta);
      if (v >= 0) opts.add(v);
    }
    setState(() {
      _question = '$a $sym $b';
      _answer = ans;
      _options = opts.toList()..shuffle(_rng);
      _picked = null;
    });
  }

  Future<void> _choose(int value) async {
    if (!_running || _picked != null) return;
    setState(() {
      _picked = value;
      if (value == _answer) {
        _score += 1;
        _streak += 1;
      } else {
        _streak = 0;
      }
    });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted && _running) _next();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    Widget body;
    if (!_running && !_over) {
      body = _Centered(
        icon: Icons.calculate_rounded,
        title: 'Quick Math',
        message: 'Solve as many sums as you can in 60 seconds.',
        button: 'Start',
        onPressed: _start,
      );
    } else if (_over) {
      body = _Centered(
        icon: Icons.emoji_events_rounded,
        title: 'Time is up!',
        message: 'You solved $_score ${_score == 1 ? 'sum' : 'sums'}.',
        button: 'Play again',
        onPressed: _start,
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text('$_left s'),
                ),
                Chip(label: Text('Score $_score')),
                if (_streak >= 3)
                  Chip(
                    avatar: const Icon(
                      Icons.local_fire_department,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    label: Text('$_streak'),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              _question,
              style: textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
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
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Math')),
      body: body,
    );
  }
}

// -----------------------------------------------------------------------------
// Word Quiz
// -----------------------------------------------------------------------------

class _WordQuizGame extends StatefulWidget {
  const _WordQuizGame();

  @override
  State<_WordQuizGame> createState() => _WordQuizGameState();
}

class _WordQuizGameState extends State<_WordQuizGame> {
  static const _rounds = 10;
  final _rng = math.Random();
  late List<VocabWord> _deck;
  int _round = 0;
  int _score = 0;
  List<VocabWord> _options = const [];
  int? _picked;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _deck = ([...kVocabWords]..shuffle(_rng)).take(_rounds).toList();
    _round = 0;
    _score = 0;
    _over = false;
    _prepare();
  }

  void _prepare() {
    final correct = _deck[_round];
    final others = ([...kVocabWords]..remove(correct))..shuffle(_rng);
    _options = [correct, ...others.take(3)]..shuffle(_rng);
    _picked = null;
  }

  void _choose(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (_options[i] == _deck[_round]) _score += 1;
    });
  }

  void _advance() {
    setState(() {
      if (_round + 1 >= _rounds) {
        _over = true;
      } else {
        _round += 1;
        _prepare();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (_over) {
      return Scaffold(
        appBar: AppBar(title: const Text('Word Quiz')),
        body: _Centered(
          icon: Icons.emoji_events_rounded,
          title: 'You got $_score / $_rounds',
          message: _score >= 8
              ? 'Excellent vocabulary!'
              : 'Nice effort. Play again to learn more words.',
          button: 'Play again',
          onPressed: () => setState(_restart),
        ),
      );
    }

    final word = _deck[_round];
    return Scaffold(
      appBar: AppBar(title: Text('Word Quiz  ${_round + 1}/$_rounds')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'What does this word mean?',
            style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            word.word,
            style: textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            word.type,
            style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AnswerTile(
                text: _options[i].meaning,
                state: _picked == null
                    ? _TileState.idle
                    : (_options[i] == word
                        ? _TileState.correct
                        : (i == _picked ? _TileState.wrong : _TileState.idle)),
                onTap: () => _choose(i),
              ),
            ),
          if (_picked != null) ...[
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                'اردو: ${word.urdu}',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '“${word.example}”',
              style: textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _advance,
              child: Text(_round + 1 >= _rounds ? 'See score' : 'Next word'),
            ),
          ],
        ],
      ),
    );
  }
}

enum _TileState { idle, correct, wrong }

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _TileState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      _TileState.correct => AppColors.success,
      _TileState.wrong => AppColors.danger,
      _TileState.idle => scheme.outlineVariant,
    };
    return Material(
      color: state == _TileState.idle
          ? scheme.surface
          : color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Text(text),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Memory Match
// -----------------------------------------------------------------------------

class _MemoryGame extends StatefulWidget {
  const _MemoryGame();

  @override
  State<_MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends State<_MemoryGame> {
  static const _symbols = ['📚', '✏️', '🧠', '🔬', '🌍', '🧮', '💡', '🎯'];
  late List<String> _cards;
  final Set<int> _matched = {};
  final List<int> _open = [];
  int _moves = 0;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _cards = [..._symbols, ..._symbols]..shuffle();
    _matched.clear();
    _open.clear();
    _moves = 0;
    _locked = false;
  }

  Future<void> _tap(int i) async {
    if (_locked || _matched.contains(i) || _open.contains(i)) return;
    setState(() => _open.add(i));
    if (_open.length == 2) {
      _moves += 1;
      _locked = true;
      final a = _open[0];
      final b = _open[1];
      if (_cards[a] == _cards[b]) {
        setState(() {
          _matched..add(a)..add(b);
          _open.clear();
          _locked = false;
        });
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (!mounted) return;
        setState(() {
          _open.clear();
          _locked = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final won = _matched.length == _cards.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Memory Match  •  $_moves moves'),
        actions: [
          IconButton(
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_reset),
          ),
        ],
      ),
      body: won
          ? _Centered(
              icon: Icons.emoji_events_rounded,
              title: 'You did it!',
              message: 'All pairs found in $_moves moves.',
              button: 'Play again',
              onPressed: () => setState(_reset),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, i) {
                  final shown = _open.contains(i) || _matched.contains(i);
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _matched.contains(i)
                            ? AppColors.success.withValues(alpha: 0.2)
                            : (shown
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        shown ? _cards[i] : '?',
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({
    required this.icon,
    required this.title,
    required this.message,
    required this.button,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: scheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 22),
            FilledButton(onPressed: onPressed, child: Text(button)),
          ],
        ),
      ),
    );
  }
}
