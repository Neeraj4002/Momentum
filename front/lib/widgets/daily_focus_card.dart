import 'package:flutter/material.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/core/theme/animations.dart';

/// Daily Focus Card - The hero element of the home screen
/// 
/// Design Philosophy: This is the sacred space of Trajectory.
/// The student opens the app to answer one question: "What should I work on?"
/// This card answers immediately and beautifully.
class DailyFocusCard extends StatefulWidget {
  final String taskTitle;
  final String? timeEstimate;
  final String? connectedGoal;
  final bool isCompleted;
  final VoidCallback? onStartFocus;
  final VoidCallback? onMarkComplete;
  final VoidCallback? onDefer;

  const DailyFocusCard({
    super.key,
    required this.taskTitle,
    this.timeEstimate,
    this.connectedGoal,
    this.isCompleted = false,
    this.onStartFocus,
    this.onMarkComplete,
    this.onDefer,
  });

  @override
  State<DailyFocusCard> createState() => _DailyFocusCardState();
}

class _DailyFocusCardState extends State<DailyFocusCard> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.celebrationDuration,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: AppAnimations.buttonPressDuration,
        curve: AppAnimations.buttonPressCurve,
        child: Container(
          decoration: BoxDecoration(
            gradient: isDark 
                ? AppColors.darkHeroCardGradient 
                : AppColors.heroCardGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(
              color: widget.isCompleted
                  ? AppColors.forestGreen.withOpacity(0.3)
                  : (isDark 
                      ? AppColors.darkIndigo.withOpacity(0.2)
                      : AppColors.warmIndigo.withOpacity(0.1)),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? Colors.black : Colors.black).withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: (isDark ? Colors.black : Colors.black).withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: AppSpacing.cardInsetsLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: "Today's Focus" label
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isCompleted
                            ? AppColors.forestGreen.withOpacity(0.1)
                            : AppColors.warmIndigo.withOpacity(0.1),
                        borderRadius: AppSpacing.borderRadiusFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.isCompleted
                                ? Icons.check_circle
                                : Icons.track_changes,
                            size: 14,
                            color: widget.isCompleted
                                ? AppColors.forestGreen
                                : AppColors.warmIndigo,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.isCompleted ? 'Completed' : "TODAY'S FOCUS",
                            style: AppTypography.overline.copyWith(
                              color: widget.isCompleted
                                  ? AppColors.forestGreen
                                  : AppColors.warmIndigo,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                AppSpacing.vGapLg,
                
                // Task Title - Hero display
                Text(
                  widget.taskTitle,
                  style: AppTypography.h1.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    decoration: widget.isCompleted 
                        ? TextDecoration.lineThrough 
                        : null,
                    decorationColor: AppColors.lightTextTertiary,
                  ),
                ),
                
                AppSpacing.vGapBase,
                
                // Metadata row
                Row(
                  children: [
                    if (widget.timeEstimate != null) ...[
                      Icon(
                        Icons.schedule_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '~${widget.timeEstimate}',
                        style: AppTypography.bodySmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (widget.connectedGoal != null) ...[
                      if (widget.timeEstimate != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      Icon(
                        Icons.flag_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          widget.connectedGoal!,
                          style: AppTypography.bodySmall.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                
                AppSpacing.vGapXl,
                
                // Actions
                if (!widget.isCompleted) ...[
                  // Primary CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onStartFocus,
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text('Start Focus'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warmIndigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md + 2,
                        ),
                      ),
                    ),
                  ),
                  
                  AppSpacing.vGapMd,
                  
                  // Secondary actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: widget.onMarkComplete,
                        child: Text(
                          'Mark complete',
                          style: AppTypography.buttonSmall.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.outlineVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onDefer,
                        child: Text(
                          'Defer',
                          style: AppTypography.buttonSmall.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Completed state
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.base),
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen.withOpacity(0.1),
                      borderRadius: AppSpacing.borderRadiusMd,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.celebration_outlined,
                          color: AppColors.forestGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Great work today!',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.forestGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// No Task Card - Empty state for when there's no task
class NoTaskCard extends StatelessWidget {
  final VoidCallback? onCreateTask;

  const NoTaskCard({
    super.key,
    this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : AppColors.lightSurfaceSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
          style: BorderStyle.solid,
        ),
      ),
      child: Padding(
        padding: AppSpacing.cardInsetsLarge,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.warmIndigo.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_task_rounded,
                size: 32,
                color: AppColors.warmIndigo,
              ),
            ),
            AppSpacing.vGapLg,
            Text(
              'No task for today',
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            AppSpacing.vGapSm,
            Text(
              'Plan your day by setting a goal to work on',
              style: AppTypography.body.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGapXl,
            ElevatedButton.icon(
              onPressed: onCreateTask,
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Set today\'s focus'),
            ),
          ],
        ),
      ),
    );
  }
}
