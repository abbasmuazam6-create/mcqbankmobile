import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'game_framework.dart';
import 'memory_match_game.dart';
import 'number_pattern_game.dart';
import 'quick_math_game.dart';
import 'word_quiz_game.dart';
import 'word_scramble_game.dart';

class _GameInfo {
  const _GameInfo(
    this.id,
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.levels,
    this.open,
  );
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int levels;
  final Widget Function() open;
}

final List<_GameInfo> _games = [
  _GameInfo('math', 'Quick Math', 'Beat the clock. Limited lives.',
      Icons.calculate_rounded, AppColors.brand, 8, quickMathLevels),
  _GameInfo('wordquiz', 'Word Quiz', 'Pick the right meaning.',
      Icons.translate_rounded, AppColors.warning, 8, wordQuizLevels),
  _GameInfo('scramble', 'Word Scramble', 'Unscramble the vocabulary word.',
      Icons.shuffle_rounded, const Color(0xFF8B5CF6), 8, wordScrambleLevels),
  _GameInfo('pattern', 'Number Pattern', 'Find the missing number.',
      Icons.pin_rounded, const Color(0xFFEC4899), 8, numberPatternLevels),
  _GameInfo('memory', 'Memory Match', 'Match pairs within a move limit.',
      Icons.grid_view_rounded, AppColors.success, 8, memoryMatchLevels),
];

/// Hub of all games. Every game has levels, a time limit and a limit on
/// moves or lives; stars are kept on the device.
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final Map<String, Map<int, int>> _progress = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final g in _games) {
      final p = await GameProgress.load(g.id);
      if (!mounted) return;
      setState(() => _progress[g.id] = p);
    }
  }

  Future<void> _open(_GameInfo g) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => g.open()));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalStars = _progress.values
        .expand((m) => m.values)
        .fold<int>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: const Text('Games')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.warning, size: 34),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$totalStars stars collected',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(
                          'Clear levels to unlock harder ones.',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final g in _games)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _open(g),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: g.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(g.icon, color: g.color, size: 30),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17)),
                              const SizedBox(height: 2),
                              Text(g.subtitle),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  minHeight: 6,
                                  value: ((_progress[g.id]?.values
                                                  .where((s) => s > 0)
                                                  .length ??
                                              0) /
                                          g.levels)
                                      .clamp(0.0, 1.0),
                                  color: g.color,
                                  backgroundColor:
                                      g.color.withValues(alpha: 0.15),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_progress[g.id]?.values.where((s) => s > 0).length ?? 0}/${g.levels} levels',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
