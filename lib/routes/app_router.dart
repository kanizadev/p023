import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p023/features/auth/presentation/splash_screen.dart';
import 'package:p023/features/camera/presentation/analysis_screen.dart';
import 'package:p023/features/camera/presentation/camera_screen.dart';
import 'package:p023/features/food_search/presentation/food_search_screen.dart';
import 'package:p023/features/onboarding/presentation/welcome_screen.dart';
import 'package:p023/features/water/presentation/water_tracker_screen.dart';
import 'package:p023/shared/widgets/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeShellPage(),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HistoryShellPage(),
            ),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalyticsShellPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileShellPage(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) => const CameraScreen(),
      ),
      GoRoute(
        path: '/analysis',
        builder: (context, state) => const AnalysisScreen(),
      ),
      GoRoute(
        path: '/food-search',
        builder: (context, state) => const FoodSearchScreen(),
      ),
      GoRoute(
        path: '/water',
        builder: (context, state) => const WaterTrackerScreen(),
      ),
    ],
  );
});
