import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/icons.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/core/theme/animations.dart';
import 'package:trajectory/models/task.dart';

/// Daily task card widget - Redesigned with "Thoughtful Clarity" design system
/// 
/// This is the hero element of the home screen. It answers the question:
/// "What should I work on today?" immediately and beautifully.
class DailyTaskCard extends StatefulWidget {
  final bool hasTask;
  final Task? task;
  final VoidCallback? onStartTimer;
  final VoidCallback? onComplete;
  final VoidCallback? onUncomplete; // Allow marking completed as uncompleted

  const DailyTaskCard({
    super.key,
    this.hasTask = false,
    this.task,
    this.onStartTimer,
    this.onComplete,
    this.onUncomplete,
  });

  @override
  State<DailyTaskCard> createState() => _DailyTaskCardState();
}

class _DailyTaskCardState extends State<DailyTaskCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.hasTask || widget.task == null) {
      return _buildEmptyState(context);
    }

    return _buildTaskCard(context);
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: double.infinity,
      padding: AppSpacing.cardInsetsLarge,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : AppColors.lightSurfaceSecondary,
        borderRadius: AppSpacing.borderRadiusXl,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.forestGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: PhosphorIcon(
              AppIcons.checkCircle,
              size: 40,
              color: AppColors.forestGreen,
            ),
          ),
          AppSpacing.vGapLg,
          Text(
            'All caught up!',
            style: AppTypography.h3.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          AppSpacing.vGapSm,
          Text(
            'No pending tasks for today.\nSchedule new tasks from the Tasks tab.',
            style: AppTypography.body.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context) {
    final currentTask = widget.task!;
    final isCompleted = currentTask.status == TaskStatus.completed;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: AppAnimations.buttonPressDuration,
        curve: AppAnimations.buttonPressCurve,
        child: Container(
          decoration: BoxDecoration(
            gradient: isDark 
                ? AppColors.darkHeroCardGradient 
                : AppColors.heroCardGradient,
            borderRadius: AppSpacing.borderRadiusXl,
            border: Border.all(
              color: isCompleted
                  ? AppColors.forestGreen.withOpacity(0.3)
                  : (isDark 
                      ? AppColors.darkIndigo.withOpacity(0.2)
                      : AppColors.warmIndigo.withOpacity(0.1)),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: AppSpacing.cardInsetsLarge,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(context, currentTask.status).withOpacity(0.1),
                            borderRadius: AppSpacing.borderRadiusFull,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PhosphorIcon(
                                _getStatusIcon(currentTask.status),
                                size: 14,
                                color: _getStatusColor(context, currentTask.status),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                currentTask.status == TaskStatus.pending 
                                    ? "TODAY'S FOCUS" 
                                    : currentTask.status.displayName.toUpperCase(),
                                style: AppTypography.overline.copyWith(
                                  color: _getStatusColor(context, currentTask.status),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (currentTask.estimatedMinutes > 0) ...[
                          PhosphorIcon(
                            AppIcons.clock,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '~${currentTask.estimatedMinutes} min',
                            style: AppTypography.caption.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    AppSpacing.vGapLg,
                    
                    // Task title - Hero display
                    Text(
                      currentTask.title,
                      style: AppTypography.h1.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        decoration: isCompleted 
                            ? TextDecoration.lineThrough 
                            : null,
                        decorationColor: AppColors.lightTextTertiary,
                      ),
                    ),
                    
                    if (currentTask.description != null && 
                        currentTask.description!.isNotEmpty) ...[
                      AppSpacing.vGapSm,
                      Text(
                        currentTask.description!,
                        style: AppTypography.body.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    
                    AppSpacing.vGapXl,
                    
                    // Actions
                    if (!isCompleted) ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: widget.onStartTimer,
                          icon: PhosphorIcon(AppIcons.playFill, size: 20),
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
                      Center(
                        child: TextButton(
                          onPressed: widget.onComplete,
                          child: Text(
                            'Mark as complete',
                            style: AppTypography.buttonSmall.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      // Completed state with undo option
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.base),
                        decoration: BoxDecoration(
                          color: AppColors.forestGreen.withOpacity(0.1),
                          borderRadius: AppSpacing.borderRadiusMd,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PhosphorIcon(
                              AppIcons.checkCircleFill,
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
                      // Undo button for accidental completion
                      if (widget.onUncomplete != null) ...[
                        AppSpacing.vGapSm,
                        Center(
                          child: TextButton.icon(
                            onPressed: widget.onUncomplete,
                            icon: PhosphorIcon(
                              AppIcons.refresh,
                              size: 16,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            label: Text(
                              'Marked by mistake? Undo',
                              style: AppTypography.caption.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(BuildContext context, TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return AppColors.forestGreen;
      case TaskStatus.inProgress:
        return AppColors.warmIndigo;
      case TaskStatus.pending:
        return AppColors.warmIndigo;
      case TaskStatus.skipped:
        return AppColors.warmAmber;
    }
  }

  PhosphorIconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return AppIcons.checkCircleFill;
      case TaskStatus.inProgress:
        return AppIcons.playCircle;
      case TaskStatus.pending:
        return AppIcons.circle;
      case TaskStatus.skipped:
        return AppIcons.skip;
    }
  }
}
