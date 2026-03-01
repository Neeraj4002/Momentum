import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/icons.dart';

/// Navigation index provider - shared across all screens
final navigationIndexProvider = StateProvider<int>((ref) => 0);

/// App Shell - Main scaffold with bottom navigation (4 tabs)
/// Consolidated navigation: Home, Tasks, Goals, Profile
class AppShell extends ConsumerWidget {
  final Widget child;
  
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationIndexProvider);
    
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          ref.read(navigationIndexProvider.notifier).state = index;
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
              break;
            case 1:
              context.go(AppRoutes.tasks);
              break;
            case 2:
              context.go(AppRoutes.goals);
              break;
            case 3:
              context.go(AppRoutes.profile);
              break;
          }
        },
        destinations: [
          NavigationDestination(
            icon: PhosphorIcon(AppIcons.home),
            selectedIcon: PhosphorIcon(AppIcons.homeFill),
            label: 'Today',
          ),
          NavigationDestination(
            icon: PhosphorIcon(AppIcons.tasks),
            selectedIcon: PhosphorIcon(AppIcons.tasksFill),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: PhosphorIcon(AppIcons.goals),
            selectedIcon: PhosphorIcon(AppIcons.goalsFill),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: PhosphorIcon(AppIcons.profile),
            selectedIcon: PhosphorIcon(AppIcons.profileFill),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

/// Get index from route location
int getIndexFromRoute(String location) {
  if (location.startsWith(AppRoutes.tasks)) return 1;
  if (location.startsWith(AppRoutes.goals)) return 2;
  if (location.startsWith(AppRoutes.profile)) return 3;
  // Timer is accessed from Home, not a separate nav item
  return 0; // home
}
