import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trajectory/features/auth/screens/login_screen.dart';
import 'package:trajectory/features/auth/screens/register_screen.dart';
import 'package:trajectory/features/goals/screens/goals_screen.dart';
import 'package:trajectory/features/home/screens/home_content.dart';
import 'package:trajectory/features/home/screens/profile_screen.dart';
import 'package:trajectory/features/onboarding/screens/onboarding_screen.dart';
import 'package:trajectory/features/shell/app_shell.dart';
import 'package:trajectory/features/splash/screens/splash_screen.dart';
import 'package:trajectory/features/tasks/screens/weekly_tasks_screen.dart';
import 'package:trajectory/features/timer/screens/timer_screen.dart';
import 'package:trajectory/providers/auth_provider.dart';

/// Route names
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String goals = '/goals';
  static const String timer = '/timer';
  static const String profile = '/profile';
  static const String settings = '/settings';
}

/// Listenable for auth state changes
class AuthChangeNotifier extends ChangeNotifier {
  AuthChangeNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) {
      notifyListeners();
    });
  }
}

final authChangeNotifierProvider = Provider<AuthChangeNotifier>((ref) {
  return AuthChangeNotifier(ref);
});

/// Shell navigator key
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// App Router Provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authChangeNotifier = ref.watch(authChangeNotifierProvider);
  
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: authChangeNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final isLoggedIn = authState.isAuthenticated;
      final isLoading = authState.isLoading;
      final isOnSplash = state.matchedLocation == AppRoutes.splash;
      final isOnAuth = state.matchedLocation == AppRoutes.login || 
                       state.matchedLocation == AppRoutes.register;
      final isOnOnboarding = state.matchedLocation == AppRoutes.onboarding;
      
      // If still loading, stay on splash
      if (isLoading && isOnSplash) return null;
      
      // If on splash, let it handle navigation
      if (isOnSplash) return null;
      
      // If not logged in and not on auth pages, redirect to login
      if (!isLoggedIn && !isOnAuth && !isOnOnboarding) {
        return AppRoutes.login;
      }
      
      // If logged in and on auth pages, redirect to home
      if (isLoggedIn && isOnAuth) {
        return AppRoutes.home;
      }
      
      return null;
    },
    routes: [
      // Auth routes (no shell)
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      
      // Main app routes (with shell/bottom nav)
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          // Update navigation index based on route
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final container = ProviderScope.containerOf(context);
            container.read(navigationIndexProvider.notifier).state = 
                getIndexFromRoute(state.matchedLocation);
          });
          return AppShell(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeContent(),
            ),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: WeeklyTasksScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.timer,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TimerScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.goals,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: GoalsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(state.matchedLocation),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
