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

  final router = GoRouter(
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
      GoRoute(path: '/home', builder: (_, _) => const Placeholder()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    stage.dispose();
  });
  return router;
});
