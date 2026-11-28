import 'dart:math' as math;
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/topper_hub_theme.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_form_field.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late final AnimationController _waterController;

  bool _agreedToTerms = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _waterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _waterController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _toggleThemeMode() {
    HapticFeedback.selectionClick();
    final notifier = ref.read(dashboardThemeModeProvider.notifier);
    final current = ref.read(dashboardThemeModeProvider);
    notifier.state =
    current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> _onSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      setState(() => _error = 'Please agree to the terms to continue.');
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cleanName = _nameCtrl.text.trim();
      await ref.read(authRepositoryProvider).signUp(
        name: cleanName,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        agreedToTerms: _agreedToTerms,
      );

      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && cleanName.isNotEmpty) {
        await fbUser.updateDisplayName(cleanName);
      }

      // Best-effort: signing in succeeded, so a sync problem (offline, rules)
      // must not be reported as a login failure. main.dart also syncs on auth.
      try {
        await ref.read(syncEngineProvider).syncNow();
      } catch (_) {}
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'email-already-in-use' =>
          'An account with this email already exists. Try signing in.',
          'weak-password' =>
          'Please choose a stronger password (6+ characters).',
          'invalid-email' => 'That email address does not look right.',
          'network-request-failed' =>
          'No internet connection. Please check your network.',
          _ => e.message ?? 'Registration failed (${e.code})',
        };
      });
    } on FirebaseException catch (e) {
      setState(() => _error = e.message ?? 'Firestore profile error (${e.code})');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(dashboardThemeModeProvider);
    final palette = TopperHubSurfacePalette.resolve(context, themeMode);
    final isDark = palette.isDark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;
    final cardRadius = BorderRadius.circular(28);

    final waterFillTop = isDark
        ? Colors.white.withValues(alpha: 0.085)
        : Colors.white.withValues(alpha: 0.62);
    final waterFillBottom = isDark
        ? TopperHubColors.cyan.withValues(alpha: 0.065)
        : TopperHubColors.indigo.withValues(alpha: 0.065);
    final rimColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.85);

    return TopperHubBackground(
      isDark: isDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _waterController,
                builder: (context, _) {
                  final phase =
                  reduceMotion ? 0.0 : _waterController.value * math.pi * 2;
                  return CustomPaint(
                    painter: _SignupWaterRipplesPainter(
                      phase: phase,
                      isDark: isDark,
                    ),
                  );
                },
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconThemeData(color: palette.textPrimary),
              title: Text(
                'Create Student Account',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: palette.textPrimary,
                ),
              ),
              actions: [
                IconButton(
                  tooltip:
                  isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  onPressed: _toggleThemeMode,
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: isDark ? TopperHubColors.amber : TopperHubColors.indigo,
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: ClipRRect(
                      borderRadius: cardRadius,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: cardRadius,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [waterFillTop, waterFillBottom],
                            ),
                            border: Border.all(
                              color: rimColor,
                              width: 1.25,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: TopperHubColors.indigo.withValues(
                                  alpha: isDark ? 0.16 : 0.08,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          TopperHubColors.indigo
                                              .withValues(alpha: 0.24),
                                          TopperHubColors.cyan
                                              .withValues(alpha: 0.18),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: TopperHubColors.cyan
                                            .withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.person_add_alt_1_rounded,
                                      size: 34,
                                      color: isDark
                                          ? TopperHubColors.sky
                                          : TopperHubColors.indigoDeep,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  'Start your journey',
                                  textAlign: TextAlign.center,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.45,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Create your account to track goals and sync practice',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                AuthFormField(
                                  controller: _nameCtrl,
                                  icon: Icons.person_outline,
                                  label: 'Full Name',
                                  autofillHints: const [AutofillHints.name],
                                  validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Enter your name'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                AuthFormField(
                                  controller: _emailCtrl,
                                  icon: Icons.mail_outline,
                                  label: 'Email',
                                  keyboardType: TextInputType.emailAddress,
                                  autofillHints: const [AutofillHints.email],
                                  validator: (v) =>
                                  (v == null || !v.trim().contains('@'))
                                      ? 'Enter a valid email'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                AuthFormField(
                                  controller: _passwordCtrl,
                                  icon: Icons.lock_outline,
                                  label: 'Password',
                                  obscureText: true,
                                  autofillHints: const [
                                    AutofillHints.newPassword,
                                  ],
                                  validator: (v) => (v == null || v.length < 6)
                                      ? 'Minimum 6 characters'
                                      : null,
                                ),
                                const SizedBox(height: 8),
                                CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: TopperHubColors.indigo,
                                  checkColor: Colors.white,
                                  side: BorderSide(color: palette.textSecondary),
                                  value: _agreedToTerms,
                                  onChanged: (v) => setState(
                                        () => _agreedToTerms = v ?? false,
                                  ),
                                  title: Text(
                                    'I agree to the terms of use',
                                    style: TextStyle(
                                      color: palette.textSecondary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: TopperHubColors.rose
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: TopperHubColors.rose
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    child: Text(
                                      _error!,
                                      style: TextStyle(
                                        color: isDark
                                            ? const Color(0xFFFDA4AF)
                                            : const Color(0xFF9F1239),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: TopperHubColors.primaryCtaGradient,
                                    borderRadius: BorderRadius.circular(999),
                                    boxShadow: [
                                      BoxShadow(
                                        color: TopperHubColors.indigo
                                            .withValues(alpha: 0.32),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size.fromHeight(48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                    ),
                                    onPressed: _loading ? null : _onSignup,
                                    child: _loading
                                        ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : const Text(
                                      'Create account',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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

class _SignupWaterRipplesPainter extends CustomPainter {
  const _SignupWaterRipplesPainter({
    required this.phase,
    required this.isDark,
  });

  final double phase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baseAlpha = isDark ? 0.075 : 0.055;
    final cyanPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = TopperHubColors.sky.withValues(alpha: baseAlpha);

    final indigoPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = TopperHubColors.indigo.withValues(alpha: baseAlpha * 0.9);

    for (var row = 0; row < 3; row++) {
      final yBase = size.height * (0.25 + row * 0.25);
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 24) {
        final normX = x / size.width;
        final wave = math.sin(normX * math.pi * 2.5 + phase + row * 1.1) * 14 +
            math.cos(normX * math.pi * 4.0 - phase * 0.7 + row) * 6;
        final py = yBase + wave;
        if (x == 0) {
          path.moveTo(x, py);
        } else {
          path.lineTo(x, py);
        }
      }
      canvas.drawPath(path, row.isEven ? cyanPaint : indigoPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignupWaterRipplesPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.isDark != isDark;
  }
}