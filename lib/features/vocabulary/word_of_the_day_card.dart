import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';
import '../mentor/tutorial.dart';
import 'vocab_words.dart';

/// Highlighted "Word of the day" card for the home screen: bold gradient,
/// a "WORD OF THE DAY" badge, English + Urdu meaning, pronunciation, and a
/// "Got it" button that builds a daily word streak.
class WordOfTheDayCard extends StatefulWidget {
  const WordOfTheDayCard({super.key});

  @override
  State<WordOfTheDayCard> createState() => _WordOfTheDayCardState();
}

class _WordOfTheDayCardState extends State<WordOfTheDayCard> {
  static const _prefsKey = 'word_learned_days';
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  FlutterTts? _tts;
  Set<String> _learned = {};

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    try {
      _tts?.stop();
    } catch (_) {}
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefsKey) ?? const <String>[];
      if (mounted) setState(() => _learned = saved.toSet());
    } catch (_) {}
  }

  Future<void> _toggleLearned() async {
    final today = _dayKey(DateTime.now());
    setState(() {
      _learned.contains(today) ? _learned.remove(today) : _learned.add(today);
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsKey, _learned.toList());
    } catch (_) {}
  }

  int get _streak {
    var count = 0;
    var day = DateTime.now();
    // Today may not be done yet: the streak still counts through yesterday.
    if (!_learned.contains(_dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    while (_learned.contains(_dayKey(day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  Future<void> _speak(String word) async {
    try {
      _tts ??= FlutterTts();
      await _tts!.setLanguage('en-US');
      await _tts!.setSpeechRate(0.45);
      await _tts!.speak(word);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pronunciation is not available on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = wordOfTheDay();
    final now = DateTime.now();
    final done = _learned.contains(_dayKey(now));
    final streak = _streak;
    final textTheme = Theme.of(context).textTheme;
    const onGradient = Colors.white;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFDB2777)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Decorative soft circles.
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -50,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.5)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome_rounded,
                                size: 16, color: Color(0xFFFDE68A)),
                            SizedBox(width: 6),
                            Text(
                              'WORD OF THE DAY',
                              style: TextStyle(
                                color: onGradient,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_weekdays[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}',
                        style: const TextStyle(
                          color: onGradient,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          w.word,
                          style: textTheme.displaySmall?.copyWith(
                            color: onGradient,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Hear it',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.22),
                          foregroundColor: onGradient,
                        ),
                        onPressed: () => _speak(w.word),
                        icon: const Icon(Icons.volume_up_rounded),
                      ),
                    ],
                  ),
                  Text(
                    w.type,
                    style: textTheme.bodyMedium?.copyWith(
                      color: onGradient.withValues(alpha: 0.85),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    w.meaning,
                    style: textTheme.titleMedium?.copyWith(
                      color: onGradient,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'اردو: ${w.urdu}',
                        style: textTheme.titleMedium?.copyWith(
                          color: onGradient,
                          fontWeight: FontWeight.w800,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '“${w.example}”',
                    style: textTheme.bodyMedium?.copyWith(
                      color: onGradient.withValues(alpha: 0.9),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TutorialTarget(
                        id: 'home_word_gotit',
                        child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(110, 44),
                          backgroundColor:
                              done ? const Color(0xFF34D399) : Colors.white,
                          foregroundColor:
                              done ? Colors.white : const Color(0xFF4F46E5),
                        ),
                        onPressed: _toggleLearned,
                        icon: Icon(done
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded),
                        label: Text(done ? 'Learned' : 'Got it'),
                      ),
                      ),
                      const SizedBox(width: 10),
                      if (streak > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '🔥 $streak-day streak',
                            style: const TextStyle(
                              color: onGradient,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Play word games',
                        color: onGradient,
                        onPressed: () => context.push(AppRoutes.games),
                        icon: const Icon(Icons.sports_esports_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
