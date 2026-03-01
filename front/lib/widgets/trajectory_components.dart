import 'package:flutter/material.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/shadows.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/core/theme/animations.dart';

/// Primary Card - Default elevated card with subtle shadow
/// Use for: Task cards, goal cards, general content containers
class TrajectoryCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool isElevated;
  final BorderRadius? borderRadius;

  const TrajectoryCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.isElevated = false,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return AnimatedContainer(
      duration: AppAnimations.cardHoverDuration,
      curve: AppAnimations.cardHoverCurve,
      decoration: BoxDecoration(
        color: backgroundColor ?? 
               (isDark ? AppColors.darkSurface1 : AppColors.lightSurfacePrimary),
        borderRadius: borderRadius ?? AppSpacing.borderRadiusLg,
        boxShadow: isElevated 
            ? AppShadows.getShadow(
                Theme.of(context).brightness, 
                size: ShadowSize.md,
              )
            : AppShadows.getShadow(
                Theme.of(context).brightness, 
                size: ShadowSize.sm,
              ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius ?? AppSpacing.borderRadiusLg,
          child: Padding(
            padding: padding ?? AppSpacing.cardInsets,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Hero Card - Featured card with gradient and larger shadow
/// Use for: Daily focus task, featured content, hero sections
class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const HeroCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.darkHeroCardGradient : AppColors.heroCardGradient,
        borderRadius: AppSpacing.borderRadiusXl,
        border: Border.all(
          color: isDark 
              ? AppColors.darkIndigo.withOpacity(0.2)
              : AppColors.warmIndigo.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: AppShadows.getShadow(
          Theme.of(context).brightness,
          size: ShadowSize.lg,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.borderRadiusXl,
          child: Padding(
            padding: padding ?? AppSpacing.cardInsetsLarge,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Section Header - Consistent section titles
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.h3.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AppTypography.bodySmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Stat Card - For displaying statistics
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? accentColor;

  const StatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.warmIndigo;
    
    return TrajectoryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            AppSpacing.vGapMd,
          ],
          Text(
            value,
            style: AppTypography.statNumber.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress Card - For goal progress display
class ProgressCard extends StatelessWidget {
  final String title;
  final double progress;
  final String? subtitle;
  final VoidCallback? onTap;

  const ProgressCard({
    super.key,
    required this.title,
    required this.progress,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TrajectoryCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.label.copyWith(
                  color: AppColors.warmIndigo,
                ),
              ),
            ],
          ),
          AppSpacing.vGapMd,
          ClipRRect(
            borderRadius: AppSpacing.borderRadiusFull,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Theme.of(context).colorScheme.outlineVariant,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.warmIndigo),
            ),
          ),
          if (subtitle != null) ...[
            AppSpacing.vGapSm,
            Text(
              subtitle!,
              style: AppTypography.caption.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Empty State - For when there's no content
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppSpacing.vGapXl,
            Text(
              title,
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              AppSpacing.vGapSm,
              Text(
                description!,
                style: AppTypography.body.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              AppSpacing.vGapXl,
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Contextual Greeting - Time-aware greeting with user name
class ContextualGreeting extends StatelessWidget {
  final String? userName;

  const ContextualGreeting({
    super.key,
    this.userName,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good morning';
    if (hour >= 12 && hour < 17) return 'Good afternoon';
    if (hour >= 17 && hour < 21) return 'Good evening';
    return 'Good night';
  }

  String _getEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return '☀️';
    if (hour >= 12 && hour < 17) return '🌤️';
    if (hour >= 17 && hour < 21) return '🌅';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_getGreeting()} ${_getEmoji()}',
          style: AppTypography.bodyLarge.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          userName ?? 'there',
          style: AppTypography.display3.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// Streak Display - Visual streak indicator
class StreakDisplay extends StatelessWidget {
  final int currentStreak;
  final int? targetStreak;

  const StreakDisplay({
    super.key,
    required this.currentStreak,
    this.targetStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.warmAmber.withOpacity(0.1),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: const Text(
            '🔥',
            style: TextStyle(fontSize: 20),
          ),
        ),
        AppSpacing.hGapMd,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$currentStreak day${currentStreak == 1 ? '' : 's'}',
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              'Current streak',
              style: AppTypography.caption.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Week Progress Dots - Visual week progress
class WeekProgressDots extends StatelessWidget {
  final List<bool> daysCompleted;

  const WeekProgressDots({
    super.key,
    required this.daysCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final isCompleted = index < daysCompleted.length && daysCompleted[index];
        final isToday = index == DateTime.now().weekday - 1;
        
        return Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted 
                    ? AppColors.forestGreen
                    : (isToday 
                        ? AppColors.warmIndigo.withOpacity(0.1)
                        : Theme.of(context).colorScheme.surfaceContainerHighest),
                shape: BoxShape.circle,
                border: isToday && !isCompleted
                    ? Border.all(color: AppColors.warmIndigo, width: 2)
                    : null,
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weekDays[index],
              style: AppTypography.caption.copyWith(
                color: isToday
                    ? AppColors.warmIndigo
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        );
      }),
    );
  }
}
