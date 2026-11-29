import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/home/presentation/screens/today_dashboard_screen.dart';
import '../../features/mcq/presentation/curriculum/curriculum_browser_screen.dart';
import '../../features/mcq/presentation/exam_simulator/exam_simulator_screen.dart';
import '../../features/mcq/presentation/hub/study_hub_screen.dart';
import '../../features/mcq/presentation/mistake_bank/mistake_bank_screen.dart';
import '../../features/mcq/presentation/notes/formula_notes_screen.dart';
import '../../features/mcq/presentation/practice/practice_screen.dart';
import '../../features/mcq/presentation/test_builder/test_builder_screen.dart';
import '../../features/mcq/presentation/vault/custom_mcq_creator_screen.dart';
import '../../features/mcq/presentation/vault/vault_screen.dart';
import '../../features/planner/presentation/screens/focus_timer_screen.dart';
import '../../features/planner/presentation/screens/study_planner_screen.dart';
import '../../features/profile/presentation/screens/profile_sync_screen.dart';
import '../../features/video_hub/presentation/screens/video_list_screen.dart';
import '../../features/video_hub/presentation/screens/video_player_screen.dart';
import '../../features/games/games_screen.dart';
import '../../features/leaderboard/leaderboard_screen.dart';
import '../../core/widgets/game_bubble.dart';
import '../../features/mentor/mentor_guide.dart';
import '../../features/mentor/tutorial.dart';
import 'routes.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final refreshListenable = _GoRouterRefreshStream(authRepo.authStateChanges());
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final isSignedIn = authRepo.currentUser != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == AppRoutes.login || loc == AppRoutes.signup;

      if (!isSignedIn && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (isSignedIn && isAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.mcqPractice,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          final nodeId = q['nodeId'];
          return PracticeScreen(
            // A new key per selection guarantees a fresh session instead of
            // reusing the state of a previously opened quiz.
            key: ValueKey('practice:${state.uri}'),
            nodeFilter: (nodeId == null || nodeId.isEmpty) ? null : nodeId,
            title: q['title'],
            difficultyFilter: q['difficulty'],
            limit: int.tryParse(q['limit'] ?? '') ?? 20,
            mistakesOnly: q['mode'] == 'mistakes',
            unattemptedOnly: q['unattempted'] == 'true',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.examSimulator,
        builder: (context, state) {
          final q = state.uri.queryParameters;
          final limit = int.tryParse(q['limit'] ?? '') ?? 20;
          final nodeId = q['nodeId'];
          return ExamSimulatorScreen(
            key: ValueKey('exam:${state.uri}'),
            nodeFilter: (nodeId == null || nodeId.isEmpty) ? null : nodeId,
            title: q['title'],
            difficultyFilter: q['difficulty'],
            questionLimit: limit,
            instantFeedback: q['feedback'] != 'false',
            unattemptedOnly: q['unattempted'] == 'true',
            // Student-chosen time; falls back to ~45 seconds per question.
            durationMinutes: (int.tryParse(q['minutes'] ?? '') ??
                    ((limit * 3) / 4).ceil())
                .clamp(1, 300),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.leaderboard,
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.games,
        builder: (context, state) => const GamesScreen(),
      ),
      GoRoute(
        path: AppRoutes.testBuilder,
        builder: (context, state) => const TestBuilderScreen(),
      ),
      GoRoute(
        path: AppRoutes.mcqVault,
        builder: (context, state) => const VaultScreen(),
      ),
      GoRoute(
        path: AppRoutes.customMcqCreator,
        builder: (context, state) => const CustomMcqCreatorScreen(),
      ),
      GoRoute(
        path: '/study/videos',
        builder: (context, state) => const VideoListScreen(),
      ),
      GoRoute(
        path: AppRoutes.videoPlayer,
        builder: (context, state) => VideoPlayerScreen(
          videoId: state.uri.queryParameters['videoId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/planner',
        builder: (context, state) => const StudyPlannerScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: '/study/mistakes',
        builder: (context, state) => const MistakeBankScreen(),
      ),
      GoRoute(
        path: AppRoutes.browse,
        builder: (context, state) => CurriculumBrowserScreen(
          key: ValueKey('browse:${state.uri}'),
          parentId: state.uri.queryParameters['parent'],
        ),
      ),
      GoRoute(
        path: AppRoutes.curriculum,
        builder: (context, state) => CurriculumBrowserScreen(
          parentId: state.uri.queryParameters['subjectId'],
        ),
      ),
      GoRoute(
        path: '/study/notes',
        builder: (context, state) => const FormulaNotesScreen(),
      ),
      GoRoute(
        path: '/planner/focus',
        builder: (context, state) {
          final mins =
              int.tryParse(state.uri.queryParameters['mins'] ?? '') ?? 25;
          return FocusTimerScreen(initialMinutes: mins);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Scaffold(
            body: MentorHost(
              tabIndex: navigationShell.currentIndex,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  navigationShell,
                  const Positioned.fill(child: GameBubble()),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: TutorialTarget(
                    id: 'nav_study',
                    child: Icon(Icons.menu_book_outlined),
                  ),
                  selectedIcon: Icon(Icons.menu_book),
                  label: 'Study',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_today),
                  label: 'Planner',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const TodayDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.studyHub,
                builder: (context, state) => const StudyHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.planner,
                builder: (context, state) => const StudyPlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileSyncScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});