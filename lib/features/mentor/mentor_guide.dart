import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';
import '../../core/providers/core_providers.dart';
import 'tutorial.dart';

/// The friendly guide bot. It walks a new student through the app the first
/// time they open it, and stays available as a small "Mentor" button that
/// gives tips for the tab they are on.
class MentorHost extends ConsumerStatefulWidget {
  const MentorHost({super.key, required this.tabIndex, required this.child});

  /// 0 Home, 1 Study, 2 Planner, 3 Profile.
  final int tabIndex;
  final Widget child;

  @override
  ConsumerState<MentorHost> createState() => _MentorHostState();
}

class _MentorHostState extends ConsumerState<MentorHost> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartTour());
  }

  Future<void> _maybeStartTour() async {
    if (_checked) return;
    _checked = true;
    final uid = ref.read(currentUserIdProvider);
    var seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool('mentor_tour_done_$uid') ?? false;
    } catch (_) {}
    if (seen || !mounted) return;
    // Let the Home screen finish its first layout before spotlighting it.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    TutorialController.instance.start(
      GoRouter.of(context),
      prefsKey: 'mentor_tour_done_$uid',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          left: 12,
          bottom: 14,
          child: TutorialTarget(
            id: 'mentor_bubble',
            child: _MentorBubble(
              onTap: () => showMentorHelp(context, widget.tabIndex),
            ),
          ),
        ),
      ],
    );
  }
}

class MentorAvatar extends StatelessWidget {
  const MentorAvatar({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF06B6D4), Color(0xFF6366F1)],
        ),
      ),
      child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}

class _MentorBubble extends StatelessWidget {
  const _MentorBubble({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Ask the mentor for help',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const MentorAvatar(size: 48),
            ),
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: scheme.tertiary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      color: scheme.onTertiary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Contextual help (the Mentor button)
// -----------------------------------------------------------------------------

const _tabTips = <int, ({String title, List<String> tips})>{
  0: (
    title: 'Home',
    tips: [
      'Tap the big card at the top: it is the best next thing to do today.',
      "Say hi to the word of the day, then tap Got it to keep your streak.",
      'Use "Jump into study" for Practice, Create a test, Games and Mistakes.',
      'Your daily goal fills up as you answer questions.',
    ],
  ),
  1: (
    title: 'Study',
    tips: [
      'Tap Practice for a quick mixed session.',
      'Choose a board and go down the ladder to a single topic.',
      'Review Mistakes often: they are the questions you got wrong.',
      'No questions showing? Open Profile and tap Sync.',
    ],
  ),
  2: (
    title: 'Planner',
    tips: [
      'Add study blocks so you know what to do each day.',
      'Use the focus timer to study without distractions.',
      'Small daily blocks beat long, rare sessions.',
    ],
  ),
  3: (
    title: 'Profile',
    tips: [
      'Tap Sync to download new questions and send your progress.',
      'Your XP, level and streak grow as you practise.',
      'Same account on the website? Your progress is shared.',
    ],
  ),
};

Future<void> showMentorHelp(BuildContext context, int tabIndex) {
  final tips = _tabTips[tabIndex] ?? _tabTips[0]!;
  final router = GoRouter.of(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final textTheme = Theme.of(sheetContext).textTheme;

      void go(VoidCallback action) {
        Navigator.of(sheetContext).pop();
        action();
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const MentorAvatar(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Tips for ${tips.title}. What would you like to do?',
                      style: textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final t in tips.tips)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline_rounded,
                        size: 20, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t)),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text('Quick actions',
                style: textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Start practice'),
                  onPressed: () => go(() => router.go(AppRoutes.studyHub)),
                ),
                ActionChip(
                  avatar: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('Create a test'),
                  onPressed: () => go(() => router.push(AppRoutes.testBuilder)),
                ),
                ActionChip(
                  avatar: const Icon(Icons.sports_esports_rounded, size: 18),
                  label: const Text('Play a game'),
                  onPressed: () => go(() => router.push(AppRoutes.games)),
                ),
                ActionChip(
                  avatar: const Icon(Icons.emoji_events_rounded, size: 18),
                  label: const Text('Leaderboard'),
                  onPressed: () => go(() => router.push(AppRoutes.leaderboard)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextButton.icon(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                TutorialController.instance.start(
                  router,
                  prefsKey:
                      'mentor_tour_done_${ProviderScope.containerOf(context).read(currentUserIdProvider)}',
                );
              },
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Replay the guided tour'),
            ),
          ],
        ),
      );
    },
  );
}
