import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/features/home/widgets/daily_task_card.dart';
import 'package:trajectory/features/home/widgets/streak_card.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/providers/progress_provider.dart';
import 'package:trajectory/providers/task_provider.dart';

/// Home Content - Main daily view content (used inside AppShell)
/// Redesigned with "Thoughtful Clarity" design system
class HomeContent extends ConsumerStatefulWidget {
  const HomeContent({super.key});

  @override
  ConsumerState<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends ConsumerState<HomeContent> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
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
            await ref.read(todayTaskProvider.notifier).loadTodayTask();
            await ref.read(streakProvider.notifier).loadStreak();
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                automaticallyImplyLeading: false,
                title: Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Text('Trajectory'),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () => context.go(AppRoutes.profile),
                    icon: const Icon(Icons.person_outline),
                    tooltip: 'Profile',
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
                      style: AppTypography.display.copyWith(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today\'s Focus',
                          style: AppTypography.h2.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        if (todayTask.isLoading)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.warmIndigo,
                            ),
                          ),
                      ],
                    ),
                    AppSpacing.vGapBase,
                    
                    // Daily Task Card
                    if (todayTask.error != null)
                      _buildErrorCard(todayTask.error!)
                    else
                      DailyTaskCard(
                        hasTask: todayTask.hasTask,
                        task: todayTask.task,
                        onStartTimer: todayTask.hasTask ? () {
                          context.go(AppRoutes.timer);
                        } : null,
                        onComplete: todayTask.hasTask ? () async {
                          await ref.read(todayTaskProvider.notifier).completeTask();
                        } : null,
                      ),
                    
                    const SizedBox(height: 24),
                    
                    // Quick Action - Check In
                    if (!streak.isStreakActive)
                      _buildCheckInPrompt(),
                    
                    const SizedBox(height: 120), // Bottom padding for nav bar
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      
      // Floating Action Button for timer - subtle but accessible
      floatingActionButton: todayTask.hasTask ? FloatingActionButton.extended(
        onPressed: () => context.go(AppRoutes.timer),
        backgroundColor: AppColors.warmIndigo,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('Start Focus'),
      ) : null,
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: AppSpacing.cardInsets,
      decoration: BoxDecoration(
        color: AppColors.coralRed.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(
          color: AppColors.coralRed.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.coralRed,
            size: 48,
          ),
          AppSpacing.vGapBase,
          Text(
            'Failed to load today\'s task',
            style: AppTypography.h3.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          AppSpacing.vGapSm,
          Text(
            error,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGapBase,
          ElevatedButton(
            onPressed: () => ref.read(todayTaskProvider.notifier).loadTodayTask(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warmIndigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckInPrompt() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : AppColors.warmIndigo.withOpacity(0.08),
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(
          color: AppColors.warmIndigo.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showCheckInDialog(),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: AppSpacing.cardInsets,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.warmIndigo.withOpacity(0.1),
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.warmIndigo,
                    size: 28,
                  ),
                ),
                AppSpacing.hGapBase,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Check-in',
                        style: AppTypography.h4.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Did you work on your goal today?',
                        style: AppTypography.body.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.warmIndigo,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  void _showCheckInDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Text(
          'Daily Check-in',
          style: AppTypography.h2,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Did you work on your goal today?',
              style: AppTypography.body.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSpacing.vGapLg,
            _buildCheckInOption('Yes', Icons.check_circle_rounded, AppColors.forestGreen),
            AppSpacing.vGapSm,
            _buildCheckInOption('A little', Icons.remove_circle_rounded, AppColors.warmAmber),
            AppSpacing.vGapSm,
            _buildCheckInOption('No', Icons.cancel_rounded, AppColors.coralRed),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInOption(String label, IconData icon, Color color) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          Navigator.pop(context);
          await ref.read(streakProvider.notifier).checkIn(
            response: label.toLowerCase().replaceAll(' ', '_'),
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Check-in recorded: $label'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(AppSpacing.base),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.base,
            horizontal: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.3)),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              AppSpacing.hGapBase,
              Text(
                label,
                style: AppTypography.body.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
