import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/core_providers.dart';
import '../core/theme/topper_hub_theme.dart';
import '../features/mentor/tutorial.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class TopperHubApp extends ConsumerWidget {
  const TopperHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(dashboardThemeModeProvider);

    return MaterialApp.router(
      title: 'TopperHub Student OS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      // One shared TopperHub background behind every screen. Scaffolds are
      // transparent (see AppTheme) so the same backdrop shows everywhere.
      builder: (context, child) {
        final isDark = switch (themeMode) {
          ThemeMode.dark => true,
          ThemeMode.light => false,
          ThemeMode.system =>
            MediaQuery.platformBrightnessOf(context) == Brightness.dark,
        };
        return TutorialLayer(
          child: TopperHubBackground(
            isDark: isDark,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}