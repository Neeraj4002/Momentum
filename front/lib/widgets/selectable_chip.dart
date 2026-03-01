import 'package:flutter/material.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/core/theme/animations.dart';

/// Selectable chip for options - Redesigned for "Thoughtful Clarity"
class SelectableChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const SelectableChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkIndigo : AppColors.warmIndigo;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base, 
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? primaryColor.withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isSelected 
                ? primaryColor 
                : Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: isSelected 
                    ? primaryColor 
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              AppSpacing.hGapSm,
            ],
            Text(
              label,
              style: AppTypography.label.copyWith(
                color: isSelected 
                    ? primaryColor 
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              AppSpacing.hGapSm,
              Icon(
                Icons.check_circle,
                size: 18,
                color: primaryColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Option card for larger selections - Redesigned for "Thoughtful Clarity"
class OptionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const OptionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkIndigo : AppColors.warmIndigo;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        curve: AppAnimations.easeOut,
        padding: AppSpacing.cardInsets,
        decoration: BoxDecoration(
          color: isSelected 
              ? primaryColor.withOpacity(0.08) 
              : Theme.of(context).cardTheme.color,
          borderRadius: AppSpacing.borderRadiusLg,
          border: Border.all(
            color: isSelected 
                ? primaryColor 
                : Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected 
                      ? primaryColor.withOpacity(0.15) 
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Icon(
                  icon,
                  color: isSelected 
                      ? primaryColor 
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            if (icon != null) AppSpacing.hGapBase,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected 
                          ? primaryColor 
                          : Theme.of(context).colorScheme.onSurface,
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
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
