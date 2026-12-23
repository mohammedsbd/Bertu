import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/log_in_screen.dart';
import '../features/auth/presentation/sign_up_screen.dart';
import '../features/onboarding/presentation/about_you_screen.dart';
import '../features/onboarding/presentation/intro_screen.dart';
import '../features/onboarding/presentation/permissions_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/your_goal_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/profile/presentation/devices_screen.dart';
import '../features/profile/presentation/goals_screen.dart';
import '../features/profile/presentation/personal_info_screen.dart';
import '../features/profile/presentation/preferences_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/stats/presentation/milestone_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/workouts/presentation/active_session_notifier.dart';
import '../features/workouts/presentation/summary_screen.dart';
import '../features/workouts/presentation/tracker_screen.dart';
import '../features/workouts/presentation/workout_detail_screen.dart';
import '../features/workouts/presentation/workouts_screen.dart';
import 'app_shell.dart';
import 'app_stage.dart';

const _signedOutPaths = {'/intro', '/signup', '/login'};

/// Where to send the user instead of [uri], or null to let them through.
String? redirectFor(AppStage stage, Uri uri) {
  final path = uri.path;
  switch (stage) {
    case AppStage.starting || AppStage.failed:
      if (path == '/splash') return null;
      // Remember the link, so it opens after the session check.
      return Uri(
        path: '/splash',
        queryParameters: {'from': uri.toString()},
      ).toString();
    case AppStage.switching:
      return null;
    case AppStage.signedOut:
      return _signedOutPaths.contains(path) ? null : '/intro';
    case AppStage.onboarding:
      return path.startsWith('/onboarding') ? null : '/onboarding/about';
    case AppStage.ready:
      if (path == '/splash') return uri.queryParameters['from'] ?? '/home';
      final isEntry =
          path == '/' ||
          _signedOutPaths.contains(path) ||
          path.startsWith('/onboarding');
      return isEntry ? '/home' : null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final stage = ValueNotifier(ref.read(appStageProvider));
  ref.listen(appStageProvider, (_, next) => stage.value = next);

  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/splash',
    refreshListenable: stage,
    redirect: (context, state) => redirectFor(stage.value, state.uri),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/intro', builder: (_, _) => const IntroScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LogInScreen()),
      GoRoute(
        path: '/onboarding/about',
        builder: (_, _) => const AboutYouScreen(),
      ),
      GoRoute(
        path: '/onboarding/goal',
        builder: (_, _) => const YourGoalScreen(),
      ),
      GoRoute(
        path: '/onboarding/permissions',
        builder: (_, _) => const PermissionsScreen(),
      ),
      GoRoute(
        path: '/session',
        // Nothing is running after a restart, so there is nothing to show.
        redirect: (_, _) =>
            ref.read(activeSessionProvider) == null ? '/workouts' : null,
        builder: (_, _) => const TrackerScreen(),
      ),
      GoRoute(
        path: '/summary/:id',
        builder: (_, state) =>
            SummaryScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/milestone', builder: (_, _) => const MilestoneScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workouts',
                builder: (_, _) => const WorkoutsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    // Covers the bottom bar, as in the wireframe.
                    parentNavigatorKey: rootKey,
                    builder: (_, state) =>
                        WorkoutDetailScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  for (final (path, screen) in const [
                    ('info', PersonalInfoScreen()),
                    ('goals', GoalsScreen()),
                    ('devices', DevicesScreen()),
                    ('preferences', PreferencesScreen()),
                  ])
                    GoRoute(
                      path: path,
                      parentNavigatorKey: rootKey,
                      builder: (_, _) => screen,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    stage.dispose();
  });
  return router;
});
