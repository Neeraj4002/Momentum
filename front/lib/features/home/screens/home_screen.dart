import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/icons.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/features/home/widgets/daily_task_card.dart';
import 'package:trajectory/features/home/widgets/streak_card.dart';
import 'package:trajectory/models/task.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/providers/progress_provider.dart';
import 'package:trajectory/providers/task_provider.dart';

/// Home Screen - Main daily view
/// Redesigned with "Thoughtful Clarity" design system
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(todayTaskProvider.notifier).loadTodayTask();
      ref.read(streakProvider.notifier).loadStreak();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final todayTask = ref.watch(todayTaskProvider);
    final streak = ref.watch(streakProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(authStateProvider.notifier).initialize();
            await ref.read(todayTaskProvider.notifier).loadTodayTask();
            await ref.read(streakProvider.notifier).loadStreak();
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                title: Row(
                  children: [
                    PhosphorIcon(
                      AppIcons.chartUp,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Trajectory'),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () => _showLogoutDialog(),
                    icon: PhosphorIcon(AppIcons.logout),
                  ),
                ],
              ),
              
              // Content
              SliverPadding(
                padding: AppSpacing.screenInsets,
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Greeting - Calm, welcoming tone
                    Text(
                      _getGreeting(),
                      style: AppTypography.body.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.fullName.split(' ').first ?? 'there',
                      style: GoogleFonts.getFont(
                        'Lobster',
                        fontSize: 36,
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    
                    AppSpacing.vGapLg,
                    
                    // Streak Card
                    StreakCard(
                      currentStreak: streak.currentStreak,
                      longestStreak: streak.longestStreak,
                    ),
                    
                    AppSpacing.vGapLg,
                    
                    // Today's Task Section
                    Text(
                      'Today\'s Focus',
                      style: AppTypography.h2,
                    ),
                    AppSpacing.vGapBase,
                    
                    // Daily Task Card
                    DailyTaskCard(
                      hasTask: todayTask.hasTask,
                      task: todayTask.task,
                      onStartTimer: todayTask.hasTask ? () {
                        context.push(AppRoutes.timer);
                      } : null,
                      onComplete: todayTask.hasTask ? () async {
                        await ref.read(todayTaskProvider.notifier).completeTask();
                      } : null,
                      onUncomplete: (todayTask.task?.status == TaskStatus.completed) ? () async {
                        await ref.read(todayTaskProvider.notifier).uncompleteTask();
                      } : null,
                    ),
                    
                    AppSpacing.vGapLg,
                    
                    // Quick Actions - 2x2 grid, no duplicate Focus Timer
                    Text(
                      'Quick Actions',
                      style: AppTypography.h2,
                    ),
                    AppSpacing.vGapBase,
                    
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            icon: AppIcons.goals,
                            label: 'Manage Goals',
                            onTap: () => context.push(AppRoutes.goals),
                          ),
                        ),
                        AppSpacing.hGapBase,
                        Expanded(
                          child: _QuickActionCard(
                            icon: AppIcons.checkCircle,
                            label: 'Daily Check-in',
                            onTap: () => _showCheckInDialog(),
                          ),
                        ),
                      ],
                    ),
                    
                    AppSpacing.vGapBase,
                    
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            icon: AppIcons.tasks,
                            label: 'Weekly Tasks',
                            onTap: () => context.push(AppRoutes.tasks),
                          ),
                        ),
                        AppSpacing.hGapBase,
                        Expanded(
                          child: _QuickActionCard(
                            icon: AppIcons.chart,
                            label: 'View Progress',
                            onTap: () => context.push(AppRoutes.goals),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 120), // Bottom padding
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      
      // Floating Action Button for timer - subtle, accessible
      floatingActionButton: todayTask.hasTask ? FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.timer),
        backgroundColor: AppColors.warmIndigo,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: PhosphorIcon(AppIcons.playFill),
        label: const Text('Start Focus'),
      ) : null,
      
      // Bottom Navigation - 4 items
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              // Already on home
              break;
            case 1:
              context.push(AppRoutes.tasks);
              break;
            case 2:
              context.push(AppRoutes.goals);
              break;
            case 3:
              context.push(AppRoutes.profile);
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

  void _showCheckInDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Text('Daily Check-in', style: AppTypography.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Did you work on your goal today?',
              style: AppTypography.body.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSpacing.vGapLg,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _CheckInOption(
                  icon: AppIcons.happyFaceFill,
                  label: 'Yes',
                  color: AppColors.forestGreen,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(streakProvider.notifier).checkIn(response: 'yes');
                  },
                ),
                _CheckInOption(
                  icon: AppIcons.neutralFace,
                  label: 'A little',
                  color: AppColors.warmAmber,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(streakProvider.notifier).checkIn(response: 'a_little');
                  },
                ),
                _CheckInOption(
                  icon: AppIcons.sadFace,
                  label: 'No',
                  color: AppColors.coralRed,
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(streakProvider.notifier).checkIn(response: 'no');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Text('Logout', style: AppTypography.h2),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authStateProvider.notifier).logout();
              if (mounted) {
                this.context.go(AppRoutes.login);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning,';
    } else if (hour < 17) {
      return 'Good afternoon,';
    } else {
      return 'Good evening,';
    }
  }
}

class _CheckInOption extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CheckInOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            children: [
              PhosphorIcon(icon, size: 44, color: color),
              AppSpacing.vGapSm,
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick Action Card - Redesigned with calm, subtle styling
class _QuickActionCard extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : Colors.white,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: AppSpacing.cardInsets,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  decoration: BoxDecoration(
                    color: AppColors.warmIndigo.withOpacity(0.1),
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: PhosphorIcon(
                    icon,
                    size: 28,
                    color: AppColors.warmIndigo,
                  ),
                ),
                AppSpacing.vGapBase,
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
