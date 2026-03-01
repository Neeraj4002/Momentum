import 'package:flutter/material.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';

/// Streak display card - Redesigned with "Thoughtful Clarity" design system
/// 
/// A calmer approach to streak visualization that celebrates progress
/// without creating anxiety about maintaining streaks.
class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: AppSpacing.cardInsets,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : Colors.white,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Fire icon
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.warmAmber.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: Text(
              currentStreak > 0 ? '🔥' : '✨',
              style: const TextStyle(fontSize: 28),
            ),
          ),
          
          AppSpacing.hGapBase,
          
          // Current streak
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentStreak > 0 ? 'Current streak' : 'Start your streak',
                  style: AppTypography.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$currentStreak',
                      style: AppTypography.statNumber.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentStreak == 1 ? 'day' : 'days',
                      style: AppTypography.body.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Divider
          Container(
            width: 1,
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          
          // Best streak
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Best',
                style: AppTypography.caption.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '$longestStreak',
                    style: AppTypography.h2.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (currentStreak >= longestStreak && currentStreak > 0)
                    Icon(
                      Icons.emoji_events,
                      color: AppColors.warmAmber,
                      size: 20,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
