import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/app_theme.dart';
import 'package:trajectory/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize providers with dependencies
  final overrides = await initializeProviders();
  
  runApp(
    ProviderScope(
      overrides: overrides,
      child: const TrajectoryApp(),
    ),
  );
}

/// Main Application Widget
class TrajectoryApp extends ConsumerWidget {
  const TrajectoryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    return MaterialApp.router(
      title: 'Trajectory',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
    );
  }
}
