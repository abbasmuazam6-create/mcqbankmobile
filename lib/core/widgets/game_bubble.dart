import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/router/routes.dart';
import '../../features/mentor/tutorial.dart';

/// A small draggable bubble that floats above the main tabs and opens the
/// Games screen. Drag it anywhere; it snaps to the nearest screen edge.
class GameBubble extends StatefulWidget {
  const GameBubble({super.key});

  @override
  State<GameBubble> createState() => _GameBubbleState();
}

class _GameBubbleState extends State<GameBubble>
    with SingleTickerProviderStateMixin {
  static const double _size = 56;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  Offset? _pos; // top-left of the bubble

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, box) {
        final maxX = box.maxWidth - _size;
        final maxY = box.maxHeight - _size;
        // Start on the right edge, a little above the navigation bar.
        final pos = _pos ?? Offset(maxX - 8, maxY - 24);
        final clamped = Offset(
          pos.dx.clamp(0.0, maxX < 0 ? 0.0 : maxX),
          pos.dy.clamp(0.0, maxY < 0 ? 0.0 : maxY),
        );

        return Stack(
          children: [
            Positioned(
              left: clamped.dx,
              top: clamped.dy,
              child: GestureDetector(
                onPanUpdate: (d) => setState(() {
                  _pos = Offset(
                    (clamped.dx + d.delta.dx).clamp(0.0, maxX < 0 ? 0.0 : maxX),
                    (clamped.dy + d.delta.dy).clamp(0.0, maxY < 0 ? 0.0 : maxY),
                  );
                }),
                onPanEnd: (_) => setState(() {
                  final p = _pos ?? clamped;
                  final snapRight = p.dx + _size / 2 > box.maxWidth / 2;
                  _pos = Offset(snapRight ? maxX - 8 : 8, p.dy);
                }),
                onTap: () => context.push(AppRoutes.games),
                child: TutorialTarget(
                  id: 'game_bubble',
                  child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.06).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: Semantics(
                    button: true,
                    label: 'Open games',
                    child: Container(
                      width: _size,
                      height: _size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [scheme.primary, scheme.tertiary],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withValues(alpha: 0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.sports_esports_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
