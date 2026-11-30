import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/router/routes.dart';
import 'mentor_guide.dart' show MentorAvatar;

/// One step of the guided tour.
class TutorialStep {
  const TutorialStep({
    required this.title,
    required this.text,
    this.targetId,
    this.onEnter,
    this.nextLabel = 'Next',
    this.infoOnly = false,
  });

  final String title;
  final String text;

  /// The widget to spotlight. When null the step is a centered message with a
  /// Next button. When set, the student must tap the highlighted widget.
  final String? targetId;

  /// Runs when the step starts (used to move to the right screen).
  final void Function(GoRouter router)? onEnter;
  final String nextLabel;

  /// Highlight the widget but advance with the Next button instead of a tap.
  final bool infoOnly;

  bool get isTap => targetId != null && !infoOnly;
}

/// Wraps a widget so the tour can find and highlight it.
class TutorialTarget extends StatelessWidget {
  const TutorialTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: TutorialController.instance.keyFor(id),
      child: child,
    );
  }
}

class TutorialController extends ChangeNotifier {
  TutorialController._();
  static final TutorialController instance = TutorialController._();

  final Map<String, GlobalKey> _keys = {};
  GlobalKey keyFor(String id) =>
      _keys.putIfAbsent(id, () => GlobalKey(debugLabel: 'tutorial:$id'));

  bool active = false;
  int index = 0;
  GoRouter? _router;
  String? _prefsKey;
  bool _advancing = false;

  TutorialStep get step => tutorialSteps[index];
  int get total => tutorialSteps.length;

  void start(GoRouter router, {String? prefsKey}) {
    _router = router;
    _prefsKey = prefsKey ?? _prefsKey;
    index = 0;
    active = true;
    _advancing = false;
    _enter();
  }

  void _enter() {
    final router = _router;
    if (router != null) step.onEnter?.call(router);
    notifyListeners();
  }

  void next() {
    if (!active) return;
    if (index >= total - 1) {
      finish();
      return;
    }
    index += 1;
    _enter();
  }

  /// Called when the student taps the highlighted widget.
  void onTargetTapped() {
    if (_advancing || !active) return;
    _advancing = true;
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      _advancing = false;
      if (active) next();
    });
  }

  Future<void> finish() async {
    active = false;
    notifyListeners();
    final key = _prefsKey;
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, true);
    } catch (_) {}
  }
}

void _goHome(GoRouter r) => r.go(AppRoutes.home);

final List<TutorialStep> tutorialSteps = [
  TutorialStep(
    targetId: 'theme_toggle',
    title: "Hi, I'm your Mentor! 👋 Pick your look",
    text: 'First, choose how the app looks. Tap this button to switch between '
        'light and dark mode. You can change it any time.',
    onEnter: _goHome,
  ),
  const TutorialStep(
    targetId: 'home_word_gotit',
    title: 'Your word of the day 📖',
    text: 'A new English word every day, with its Urdu meaning. '
        'Read it, then tap "Got it" to start a streak.',
  ),
  const TutorialStep(
    targetId: 'nav_study',
    title: 'Open the Study tab',
    text: 'This is where all your practice lives. Tap Study.',
  ),
  const TutorialStep(
    targetId: 'study_create_test',
    title: 'Create your own test 🧪',
    text: 'Build a test from any boards, classes, subjects or chapters. '
        'Tap "Custom test".',
  ),
  const TutorialStep(
    targetId: 'tb_everything',
    title: 'Step 1: choose topics',
    text: 'You can tick several boards, classes and chapters here. '
        'For now, tap "Everything".',
  ),
  const TutorialStep(
    targetId: 'tb_count',
    title: 'Step 2: how many questions?',
    text: 'Tap a number. Fewer questions = quicker session.',
  ),
  const TutorialStep(
    targetId: 'tb_continue_size',
    title: 'Keep going',
    text: 'Tap Continue.',
  ),
  const TutorialStep(
    targetId: 'tb_continue_time',
    title: 'Step 3: practice or timed',
    text: 'Practice has no timer. A timed test lets you choose minutes. '
        "Let's keep Practice and tap Continue.",
  ),
  const TutorialStep(
    targetId: 'tb_start',
    title: 'Step 4: review and start',
    text: 'Everything looks good. Tap Start practice!',
  ),
  const TutorialStep(
    targetId: 'practice_option_0',
    title: 'Answer a question ✍️',
    text: 'Tap any answer you think is right.',
  ),
  const TutorialStep(
    targetId: 'practice_primary',
    title: 'Check your answer',
    text: 'Tap "Check answer". You will see ✅ or ❌ straight away, '
        'with an explanation.',
  ),
  const TutorialStep(
    targetId: 'practice_primary',
    title: 'Nice! Keep the chain going 🔥',
    text: 'Tap Next to go to the next question. You can also go Back '
        'to a previous question any time.',
  ),
  TutorialStep(
    title: 'You did it! 🎉',
    text: 'Every correct answer gives XP and 10 leaderboard points. '
        "Let's go home and see what else there is.",
    nextLabel: 'Take me home',
    onEnter: _goHome,
  ),
  TutorialStep(
    targetId: 'game_bubble',
    title: 'Games to warm up 🎮',
    text: 'This floating bubble opens the games. You can drag it anywhere. '
        'Tap it now.',
    onEnter: _goHome,
  ),
  const TutorialStep(
    targetId: 'games_first',
    infoOnly: true,
    title: 'Endless levels',
    text: 'Every game has endless levels with timers and move limits. '
        'Win to earn stars and unlock harder ones. Try them any time!',
  ),
  TutorialStep(
    title: 'Back to the leaderboard',
    text: "Let's see how you rank against other students.",
    onEnter: _goHome,
  ),
  const TutorialStep(
    targetId: 'home_leaderboard',
    title: 'The leaderboard 🏆',
    text: 'Tap Leaderboard to see the top students this week.',
  ),
  TutorialStep(
    targetId: 'mentor_bubble',
    infoOnly: true,
    title: "I'm always here",
    text: 'Tap my button any time for tips, or to replay this tour. '
        'Good luck, topper! 🚀',
    nextLabel: 'Finish',
    onEnter: _goHome,
  ),
];

/// Place this once, above the Navigator (MaterialApp.builder), so the tour can
/// follow the student across screens.
class TutorialLayer extends StatelessWidget {
  const TutorialLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        const _TutorialOverlay(),
      ],
    );
  }
}

class _TutorialOverlay extends StatefulWidget {
  const _TutorialOverlay();

  @override
  State<_TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<_TutorialOverlay>
    with TickerProviderStateMixin {
  final TutorialController _c = TutorialController.instance;
  late final Ticker _ticker;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  int _lastIndex = -1;
  DateTime _stepStarted = DateTime.now();
  bool _scrolledToTarget = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChanged);
    // Keeps the spotlight glued to its widget while screens animate/scroll.
    _ticker = createTicker((_) {
      if (_c.active && mounted) setState(() {});
    })..start();
    _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.removeListener(_onChanged);
    _ticker.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_c.index != _lastIndex || !_c.active) {
      _lastIndex = _c.index;
      _stepStarted = DateTime.now();
      _scrolledToTarget = false;
    }
    if (mounted) setState(() {});
  }

  /// Screen rectangle of the target, or null if it is not on screen right now
  /// (not built, on another tab, or covered by another route).
  Rect? _rectFor(String id) {
    final ctx = TutorialController.instance.keyFor(id).currentContext;
    if (ctx == null || !ctx.mounted) return null;
    if (!TickerMode.of(ctx)) return null; // inactive tab / covered route
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    return topLeft & box.size;
  }

  @override
  Widget build(BuildContext context) {
    if (!_c.active) return const SizedBox.shrink();

    final step = _c.step;
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    Rect? rect = step.targetId == null ? null : _rectFor(step.targetId!);

    // Bring off-screen targets (in lists) into view once.
    if (rect != null && !_scrolledToTarget) {
      final onScreen = Offset.zero & size;
      if (!onScreen.contains(rect.center)) {
        _scrolledToTarget = true;
        final ctx = _c.keyFor(step.targetId!).currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.4,
            duration: const Duration(milliseconds: 300),
          );
        }
      } else {
        _scrolledToTarget = true;
      }
    }

    final waiting = step.targetId != null && rect == null;
    final waitedMs = DateTime.now().difference(_stepStarted).inMilliseconds;

    final scheme = Theme.of(context).colorScheme;
    final children = <Widget>[];

    RRect? hole;
    if (rect != null) {
      hole = RRect.fromRectAndRadius(
        rect.inflate(6),
        const Radius.circular(16),
      );
    }

    // Dark scrim with a hole around the target, plus a pulsing ring.
    children.add(
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => CustomPaint(
              painter: _SpotlightPainter(
                hole: hole,
                pulse: _pulse.value,
                ring: scheme.primary,
              ),
            ),
          ),
        ),
      ),
    );

    // Everything outside the hole is blocked; the hole itself lets taps
    // through to the real button underneath.
    Widget blocker(double l, double t, double w, double h) => Positioned(
          left: l,
          top: t,
          width: w < 0 ? 0 : w,
          height: h < 0 ? 0 : h,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            onPanDown: (_) {},
            child: const SizedBox.expand(),
          ),
        );

    if (hole == null) {
      children.add(blocker(0, 0, size.width, size.height));
    } else if (step.infoOnly) {
      // Highlight only: the whole screen stays blocked.
      children.add(blocker(0, 0, size.width, size.height));
    } else {
      children
        ..add(blocker(0, 0, size.width, hole.top))
        ..add(blocker(0, hole.bottom, size.width, size.height - hole.bottom))
        ..add(blocker(0, hole.top, hole.left, hole.height))
        ..add(blocker(hole.right, hole.top, size.width - hole.right, hole.height))
        ..add(
          Positioned(
            left: hole.left,
            top: hole.top,
            width: hole.width,
            height: hole.height,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerUp: (_) => _c.onTargetTapped(),
            ),
          ),
        );

      // Bouncing hand pointing at the target.
      final handBelow = hole.bottom + 56 < size.height - padding.bottom;
      children.add(
        Positioned(
          left: hole.center.dx - 18,
          top: handBelow ? hole.bottom - 2 : hole.top - 44,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, (handBelow ? 1 : -1) * 8 * _pulse.value),
                child: child,
              ),
              child: Icon(
                Icons.touch_app_rounded,
                size: 38,
                color: Colors.white,
                shadows: const [Shadow(blurRadius: 8, color: Colors.black54)],
              ),
            ),
          ),
        ),
      );
    }

    // Mentor speech card: opposite half of the screen from the target.
    final cardAtTop = rect != null && rect.center.dy > size.height * 0.5;
    final centered = step.targetId == null || waiting;

    final showSkipStep = waiting && waitedMs > 4000;

    final card = Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MentorAvatar(size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        waiting && !showSkipStep ? 'One moment…' : step.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        waiting
                            ? (showSkipStep
                                ? "I can't find that on this screen yet "
                                    '(maybe there are no questions downloaded). '
                                    'You can skip this step.'
                                : 'Getting things ready…')
                            : step.text,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${_c.index + 1} / ${_c.total}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                TextButton(
                  onPressed: _c.finish,
                  child: const Text('Skip tour'),
                ),
                if (!step.isTap)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(110, 44),
                    ),
                    onPressed: _c.next,
                    child: Text(step.nextLabel),
                  )
                else if (showSkipStep)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(110, 44),
                    ),
                    onPressed: _c.next,
                    child: const Text('Skip step'),
                  )
                else if (!waiting)
                  Text(
                    'Tap the glowing spot',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    children.add(
      centered
          ? Positioned(
              left: 20,
              right: 20,
              top: 0,
              bottom: 0,
              child: Center(child: card),
            )
          : Positioned(
              left: 16,
              right: 16,
              top: cardAtTop ? padding.top + 12 : null,
              bottom: cardAtTop ? null : padding.bottom + 16,
              child: card,
            ),
    );

    return Material(
      type: MaterialType.transparency,
      child: Stack(fit: StackFit.expand, children: children),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required this.hole,
    required this.pulse,
    required this.ring,
  });

  final RRect? hole;
  final double pulse;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.74);
    if (hole == null) {
      canvas.drawPath(full, scrim);
      return;
    }
    final cut = Path.combine(
      PathOperation.difference,
      full,
      Path()..addRRect(hole!),
    );
    canvas.drawPath(cut, scrim);

    // Soft glow + crisp ring that breathe.
    canvas.drawRRect(
      hole!.inflate(4 + 6 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = ring.withValues(alpha: 0.25 * (1 - pulse * 0.5))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      hole!.inflate(2 + 2 * pulse),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 0.95),
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) =>
      old.hole != hole || old.pulse != pulse || old.ring != ring;
}
