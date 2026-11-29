import 'dart:math' as math;
import 'package:flutter/material.dart';

class TopperHubColors {
  static const indigo = Color(0xFF6366F1);
  static const indigoDeep = Color(0xFF4F46E5);
  static const violet = Color(0xFF8B5CF6);
  static const violetDeep = Color(0xFF7C3AED);
  static const cyan = Color(0xFF06B6D4);
  static const cyanDeep = Color(0xFF0891B2);
  static const sky = Color(0xFF38BDF8);
  static const emerald = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
  static const rose = Color(0xFFF43F5E);

  // Dark canvas & glass surfaces
  static const darkBg = Color(0xFF070B14);
  static const darkSurface = Color(0xFF0F172A);
  static const darkSurfaceGlass = Color(0xCC0F172A);
  static const darkSurfaceElevated = Color(0xFF162038);
  static const darkBorder = Color(0x386366F1);
  static const darkTextPrimary = Color(0xFFF1F5F9);
  static const darkTextSecondary = Color(0xFF94A3B8);
  static const darkAvatarBg = Color(0xFF1E1B4B);
  static const darkAvatarFg = Color(0xFFC7D2FE);

  // Light canvas & glass surfaces
  static const lightBg = Color(0xFFF8FAFC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceGlass = Color(0xE6FFFFFF);
  static const lightSurfaceElevated = Color(0xFFF1F5F9);
  static const lightBorder = Color(0xFFE2E8F0);
  static const lightTextPrimary = Color(0xFF0F172A);
  static const lightTextSecondary = Color(0xFF475569);
  static const lightAvatarBg = Color(0xFFE0E7FF);
  static const lightAvatarFg = Color(0xFF3730A3);

  static const primaryCtaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [indigoDeep, violetDeep, cyanDeep],
  );
}

class TopperHubSurfacePalette {
  const TopperHubSurfacePalette._({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.glassSurface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.avatarBg,
    required this.avatarFg,
    required this.cardTintAlpha,
    required this.cardBorderAlpha,
  });

  factory TopperHubSurfacePalette.resolve(
      BuildContext context,
      ThemeMode mode,
      ) {
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final bool isDark;
    if (mode == ThemeMode.dark) {
      isDark = true;
    } else if (mode == ThemeMode.light) {
      isDark = false;
    } else {
      isDark = platformDark;
    }

    if (isDark) {
      return const TopperHubSurfacePalette._(
        isDark: true,
        canvas: TopperHubColors.darkBg,
        surface: TopperHubColors.darkSurface,
        glassSurface: TopperHubColors.darkSurfaceGlass,
        surfaceElevated: TopperHubColors.darkSurfaceElevated,
        border: TopperHubColors.darkBorder,
        textPrimary: TopperHubColors.darkTextPrimary,
        textSecondary: TopperHubColors.darkTextSecondary,
        avatarBg: TopperHubColors.darkAvatarBg,
        avatarFg: TopperHubColors.darkAvatarFg,
        cardTintAlpha: 0.14,
        cardBorderAlpha: 0.34,
      );
    }

    return const TopperHubSurfacePalette._(
      isDark: false,
      canvas: TopperHubColors.lightBg,
      surface: TopperHubColors.lightSurface,
      glassSurface: TopperHubColors.lightSurfaceGlass,
      surfaceElevated: TopperHubColors.lightSurfaceElevated,
      border: TopperHubColors.lightBorder,
      textPrimary: TopperHubColors.lightTextPrimary,
      textSecondary: TopperHubColors.lightTextSecondary,
      avatarBg: TopperHubColors.lightAvatarBg,
      avatarFg: TopperHubColors.lightAvatarFg,
      cardTintAlpha: 0.08,
      cardBorderAlpha: 0.26,
    );
  }

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color glassSurface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color avatarBg;
  final Color avatarFg;
  final double cardTintAlpha;
  final double cardBorderAlpha;
}

class TopperHubBackground extends StatefulWidget {
  const TopperHubBackground({
    super.key,
    required this.child,
    this.isDark,
    this.enableConstellation = true,
  });

  final Widget child;
  final bool? isDark;
  final bool enableConstellation;

  @override
  State<TopperHubBackground> createState() => _TopperHubBackgroundState();
}

class _TopperHubBackgroundState extends State<TopperHubBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConstellationNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    final rng = math.Random(42);
    _nodes = List.generate(26, (i) {
      return _ConstellationNode(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        vx: (rng.nextDouble() - 0.5) * 0.045,
        vy: (rng.nextDouble() - 0.5) * 0.045,
        radius: 1.3 + rng.nextDouble() * 1.6,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        widget.isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final baseBg = isDark ? TopperHubColors.darkBg : TopperHubColors.lightBg;

    return ColoredBox(
      color: baseBg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = reduceMotion ? 0.0 : _controller.value * math.pi * 2;
              return Stack(
                fit: StackFit.expand,
                children: [
                  _GlowOrb(
                    alignment: Alignment(
                      -0.85 + math.cos(t) * 0.14,
                      -0.85 + math.sin(t) * 0.12,
                    ),
                    size: 390,
                    color: TopperHubColors.indigo.withValues(
                      alpha: isDark ? 0.22 : 0.11,
                    ),
                  ),
                  _GlowOrb(
                    alignment: Alignment(
                      0.90 + math.sin(t * 0.8) * 0.14,
                      -0.10 + math.cos(t * 0.8) * 0.15,
                    ),
                    size: 410,
                    color: TopperHubColors.cyan.withValues(
                      alpha: isDark ? 0.16 : 0.09,
                    ),
                  ),
                  _GlowOrb(
                    alignment: Alignment(
                      -0.25 + math.cos(t * 0.6) * 0.16,
                      0.85 + math.sin(t * 0.6) * 0.12,
                    ),
                    size: 350,
                    color: TopperHubColors.violet.withValues(
                      alpha: isDark ? 0.16 : 0.08,
                    ),
                  ),
                ],
              );
            },
          ),
          ),
          if (widget.enableConstellation)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _ConstellationPainter(
                        nodes: _nodes,
                        progress: reduceMotion ? 0.0 : _controller.value,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),
            ),
          RepaintBoundary(child: widget.child),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.alignment,
    required this.size,
    required this.color,
  });

  final Alignment alignment;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConstellationNode {
  const _ConstellationNode({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
  });

  final double x;
  final double y;
  final double vx;
  final double vy;
  final double radius;
}

class _ConstellationPainter extends CustomPainter {
  _ConstellationPainter({
    required this.nodes,
    required this.progress,
    required this.isDark,
  });

  final List<_ConstellationNode> nodes;
  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final elapsedSeconds = progress * 18.0;
    final points = nodes.map((n) {
      final rawX = (n.x + n.vx * elapsedSeconds) % 1.0;
      final rawY = (n.y + n.vy * elapsedSeconds) % 1.0;
      final wrappedX = rawX < 0 ? rawX + 1.0 : rawX;
      final wrappedY = rawY < 0 ? rawY + 1.0 : rawY;
      return Offset(wrappedX * size.width, wrappedY * size.height);
    }).toList();

    final dotPaint = Paint()
      ..color = TopperHubColors.indigo.withValues(alpha: isDark ? 0.45 : 0.24);

    const maxDist = 135.0;
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], nodes[i].radius, dotPaint);
      for (var j = i + 1; j < points.length; j++) {
        final dist = (points[i] - points[j]).distance;
        if (dist < maxDist) {
          final alpha = (1.0 - dist / maxDist) * (isDark ? 0.16 : 0.09);
          final linePaint = Paint()
            ..color = TopperHubColors.sky.withValues(alpha: alpha)
            ..strokeWidth = 1.0;
          canvas.drawLine(points[i], points[j], linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}