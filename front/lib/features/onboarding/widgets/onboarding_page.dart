import 'package:flutter/material.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';

/// Base onboarding page layout - Redesigned with "Thoughtful Clarity"
/// 
/// Creates a calm, welcoming first impression that sets the tone
/// for the entire app experience.
class OnboardingPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? description;
  final Widget child;

  const OnboardingPage({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.screenInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapLg,
          Text(
            title,
            style: AppTypography.display.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          if (subtitle != null) ...[
            AppSpacing.vGapSm,
            Text(
              subtitle!,
              style: AppTypography.display.copyWith(
                color: AppColors.warmIndigo,
              ),
            ),
          ],
          if (description != null) ...[
            AppSpacing.vGapBase,
            Text(
              description!,
              style: AppTypography.body.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ],
          AppSpacing.vGapBase,
          Expanded(child: child),
        ],
      ),
    );
  }
}
