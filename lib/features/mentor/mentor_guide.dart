import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';
import '../../core/providers/core_providers.dart';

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
    await showMentorTour(context);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('mentor_tour_done_$uid', true);
    } catch (_) {}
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
          child: _MentorBubble(
            onTap: () => showMentorHelp(context, widget.tabIndex),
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
// First-time tour
// -----------------------------------------------------------------------------

class _Slide {
  const _Slide({
    required this.emoji,
    required this.title,
    required this.body,
    this.actionLabel,
    this.route,
    this.go = false,
  });

  final String emoji;
  final String title;
  final String body;
  final String? actionLabel;
  final String? route;

  /// true => context.go (switch tab), false => context.push (open screen).
  final bool go;
}

const _slides = [
  _Slide(
    emoji: '👋',
    title: "Hi, I'm your Mentor!",
    body: "I'll show you around in under a minute so you know exactly "
        "where to start. You can always tap my button to get help again.",
  ),
  _Slide(
    emoji: '☁️',
    title: 'First, get your questions',
    body: 'Open Profile and tap Sync once while you are online. '
        'All MCQs are saved on your phone so you can practise offline too.',
    actionLabel: 'Open Profile',
    route: AppRoutes.profile,
    go: true,
  ),
  _Slide(
    emoji: '🪜',
    title: 'Study like a ladder',
    body: 'In Study, choose your board, then class, subject, chapter and '
        'topic. Tap Practice anywhere on the ladder and pick how many '
        'questions and how much time you want.',
    actionLabel: 'Open Study',
    route: AppRoutes.studyHub,
    go: true,
  ),
  _Slide(
    emoji: '🧪',
    title: 'Create your own test',
    body: 'Mix boards, classes, subjects and chapters in a simple 4-step '
        'wizard: topics, questions, time, review. Then start!',
    actionLabel: 'Create a test',
    route: AppRoutes.testBuilder,
  ),
  _Slide(
    emoji: '📖',
    title: 'A new word every day',
    body: 'Your Home screen shows a word of the day with its Urdu meaning. '
        'Tap Got it to build a daily streak and grow your vocabulary.',
  ),
  _Slide(
    emoji: '🎮',
    title: 'Play to warm up',
    body: 'Games have endless levels with timers and move limits. '
        'Earn stars and unlock harder levels.',
    actionLabel: 'Open games',
    route: AppRoutes.games,
  ),
  _Slide(
    emoji: '🏆',
    title: 'Climb the leaderboard',
    body: 'Every correct answer gives 10 points. Review your mistakes '
        'regularly: that is the fastest way to improve.',
    actionLabel: 'See leaderboard',
    route: AppRoutes.leaderboard,
  ),
  _Slide(
    emoji: '🚀',
    title: "You're ready!",
    body: 'Start with a short practice of 10 questions. '
        "I'm just a tap away if you need me.",
  ),
];

Future<void> showMentorTour(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _TourSheet(hostContext: context),
  );
}

class _TourSheet extends StatefulWidget {
  const _TourSheet({required this.hostContext});
  final BuildContext hostContext;

  @override
  State<_TourSheet> createState() => _TourSheetState();
}

class _TourSheetState extends State<_TourSheet> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openRoute(_Slide s) {
    final router = GoRouter.of(widget.hostContext);
    Navigator.of(context).pop();
    if (s.go) {
      router.go(s.route!);
    } else {
      router.push(s.route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final last = _page == _slides.length - 1;

    return SizedBox(
      height: 460,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final s = _slides[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const MentorAvatar(size: 52),
                          const SizedBox(width: 12),
                          Text(s.emoji, style: const TextStyle(fontSize: 46)),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        s.title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.body,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      if (s.actionLabel != null) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size(160, 46)),
                          onPressed: () => _openRoute(s),
                          child: Text(s.actionLabel!),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i == _page
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Row(
              children: [
                if (!last)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Skip'),
                  ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(140, 48)),
                  onPressed: () {
                    if (last) {
                      Navigator.of(context).pop();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(last ? "Let's go!" : 'Next'),
                ),
              ],
            ),
          ),
        ],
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
                showMentorTour(context);
              },
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Replay the full tour'),
            ),
          ],
        ),
      );
    },
  );
}
