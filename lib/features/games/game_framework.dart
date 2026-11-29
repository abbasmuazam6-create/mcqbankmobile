import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/theme/app_colors.dart';

/// What a finished game level reports back to the level screen.
class GameOutcome {
  const GameOutcome({required this.won, required this.stars, this.message = ''});

  final bool won;

  /// 0 when lost, 1–3 when won.
  final int stars;
  final String message;
}

/// Saves stars per level on the device so students keep their progress.
class GameProgress {
  static const _prefix = 'game_stars_';
  static final Map<String, Map<int, int>> _memory = {};

  static Future<Map<int, int>> load(String gameId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList('$_prefix$gameId') ?? const <String>[];
      final out = <int, int>{};
      for (final entry in raw) {
        final parts = entry.split(':');
        if (parts.length != 2) continue;
        final level = int.tryParse(parts[0]);
        final stars = int.tryParse(parts[1]);
        if (level != null && stars != null) out[level] = stars;
      }
      _memory[gameId] = out;
      return out;
    } catch (_) {
      return Map<int, int>.from(_memory[gameId] ?? const <int, int>{});
    }
  }

  static Future<void> save(String gameId, int level, int stars) async {
    final current = await load(gameId);
    if ((current[level] ?? 0) >= stars) return;
    current[level] = stars;
    _memory[gameId] = current;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        '$_prefix$gameId',
        [for (final e in current.entries) '${e.key}:${e.value}'],
      );
    } catch (_) {}
  }
}

/// Countdown helper shared by the games.
mixin GameTimerMixin<T extends StatefulWidget> on State<T> {
  Timer? _gameTimer;
  int timeLeft = 0;

  void startTimer(int seconds, VoidCallback onEnd) {
    _gameTimer?.cancel();
    timeLeft = seconds;
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (timeLeft <= 1) {
        t.cancel();
        setState(() => timeLeft = 0);
        onEnd();
      } else {
        setState(() => timeLeft -= 1);
      }
    });
  }

  void stopTimer() => _gameTimer?.cancel();

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }
}

/// Time / moves / lives / goal chips shown at the top of every game.
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    this.timeLeft,
    this.lives,
    this.maxLives,
    this.movesLeft,
    this.progress,
  });

  final int? timeLeft;
  final int? lives;
  final int? maxLives;
  final int? movesLeft;
  final String? progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String text, Color color) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (timeLeft != null)
          chip(
            Icons.timer_outlined,
            '${timeLeft!} s',
            timeLeft! <= 10 ? AppColors.danger : scheme.primary,
          ),
        if (movesLeft != null)
          chip(
            Icons.touch_app_rounded,
            '$movesLeft moves left',
            movesLeft! <= 3 ? AppColors.danger : AppColors.warning,
          ),
        if (lives != null)
          chip(
            Icons.favorite_rounded,
            '$lives${maxLives != null ? ' / $maxLives' : ''} lives',
            AppColors.danger,
          ),
        if (progress != null)
          chip(Icons.flag_rounded, progress!, AppColors.success),
      ],
    );
  }
}

enum AnswerTileState { idle, correct, wrong }

class AnswerTile extends StatelessWidget {
  const AnswerTile({
    super.key,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final AnswerTileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      AnswerTileState.correct => AppColors.success,
      AnswerTileState.wrong => AppColors.danger,
      AnswerTileState.idle => scheme.outlineVariant,
    };
    return Material(
      color: state == AnswerTileState.idle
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
          child: Text(text, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}

/// Level picker for one game: a grid of levels with stars and locks.
/// Levels unlock one after another.
class GameLevelsScreen extends StatefulWidget {
  const GameLevelsScreen({
    super.key,
    required this.gameId,
    required this.title,
    required this.icon,
    required this.color,
    required this.rules,
    required this.builder,
  });

  final String gameId;
  final String title;
  final IconData icon;
  final Color color;

  /// One or two lines describing the goal, time and move limit of a level.
  final String Function(int level) rules;

  /// Builds the playable screen. It must pop with a [GameOutcome].
  final Widget Function(int level) builder;

  @override
  State<GameLevelsScreen> createState() => _GameLevelsScreenState();
}

class _GameLevelsScreenState extends State<GameLevelsScreen> {
  Map<int, int> _stars = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final s = await GameProgress.load(widget.gameId);
    if (!mounted) return;
    setState(() {
      _stars = s;
      _loaded = true;
    });
  }

  bool _unlocked(int level) => level == 1 || (_stars[level - 1] ?? 0) > 0;

  /// Highest level the student has cleared in a row from level 1.
  int get _cleared {
    var n = 0;
    while ((_stars[n + 1] ?? 0) > 0) {
      n++;
    }
    return n;
  }

  Future<void> _play(int level, {bool showRules = true}) async {
    if (showRules) {
      final go = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.title} · Level $level',
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(widget.rules(level)),
              const SizedBox(height: 6),
              Text(
                'Win with fewer mistakes or moves to earn more stars.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(ctx, true),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Play'),
                ),
              ),
            ],
          ),
        ),
      );
      if (go != true || !mounted) return;
    }

    final outcome = await Navigator.of(context).push<GameOutcome>(
      MaterialPageRoute(builder: (_) => widget.builder(level)),
    );
    if (outcome == null || !mounted) return;
    if (outcome.won) {
      await GameProgress.save(widget.gameId, level, outcome.stars);
      await _reload();
    }
    if (!mounted) return;

    final hasNext = outcome.won; // levels never run out
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(outcome.won ? 'Level $level complete!' : 'Not this time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (outcome.won)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 3; i++)
                    Icon(
                      i <= outcome.stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.warning,
                      size: 38,
                    ),
                ],
              )
            else
              const Text('😅', style: TextStyle(fontSize: 42)),
            const SizedBox(height: 10),
            Text(outcome.message, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'menu'),
            child: const Text('Levels'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'retry'),
            child: const Text('Try again'),
          ),
          if (hasNext)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
              onPressed: () => Navigator.pop(ctx, 'next'),
              child: const Text('Next level'),
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'next') {
      _play(level + 1);
    } else if (action == 'retry') {
      _play(level, showRules: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = _stars.values.fold<int>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Row(
                  children: [
                    Icon(widget.icon, color: widget.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Endless levels: every win unlocks a harder one.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    const Icon(Icons.star_rounded, color: AppColors.warning),
                    Text(
                      ' $total',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // Show everything cleared, the current level and a few
                  // locked ones ahead. More appear as the student wins.
                  itemCount: _cleared + 4 < 9 ? 9 : _cleared + 4,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, i) {
                    final level = i + 1;
                    final open = _unlocked(level);
                    final stars = _stars[level] ?? 0;
                    return Material(
                      color: open
                          ? widget.color.withValues(alpha: 0.14)
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: open ? () => _play(level) : null,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (open)
                              Text(
                                '$level',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: widget.color,
                                ),
                              )
                            else
                              Icon(Icons.lock_rounded,
                                  color: scheme.onSurfaceVariant),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var s = 1; s <= 3; s++)
                                  Icon(
                                    s <= stars
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 18,
                                    color: s <= stars
                                        ? AppColors.warning
                                        : scheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
