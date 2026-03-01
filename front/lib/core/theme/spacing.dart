import 'package:flutter/material.dart';

/// Trajectory Spacing System
/// 
/// Based on an 8px grid with golden ratio influences.
/// Generous spacing creates visual calm for overwhelmed students.
class AppSpacing {
  AppSpacing._();

  // ═══════════════════════════════════════════════════════════════════
  // BASE SPACING VALUES (8px grid)
  // ═══════════════════════════════════════════════════════════════════
  
  /// 4px - Micro adjustments, icon padding
  static const double xs = 4.0;
  
  /// 8px - Related elements, tight groupings
  static const double sm = 8.0;
  
  /// 12px - Button internal padding, chip spacing
  static const double md = 12.0;
  
  /// 16px - Default card padding, standard gaps
  static const double base = 16.0;
  
  /// 20px - Comfortable card padding
  static const double lg = 20.0;
  
  /// 24px - Section spacing within cards
  static const double xl = 24.0;
  
  /// 32px - Component group spacing
  static const double xxl = 32.0;
  
  /// 48px - Page section spacing
  static const double xxxl = 48.0;
  
  /// 64px - Major divisions, large gaps
  static const double huge = 64.0;
  
  /// 96px - Hero spacing, onboarding gaps
  static const double hero = 96.0;

  // ═══════════════════════════════════════════════════════════════════
  // SEMANTIC SPACING
  // ═══════════════════════════════════════════════════════════════════
  
  /// Screen edge padding (horizontal)
  static const double screenPaddingHorizontal = 20.0;
  
  /// Screen edge padding (vertical)
  static const double screenPaddingVertical = 24.0;
  
  /// Card internal padding
  static const double cardPadding = 20.0;
  
  /// Card internal padding large (for hero cards)
  static const double cardPaddingLarge = 24.0;
  
  /// Gap between cards in a list
  static const double cardGap = 16.0;
  
  /// Gap between sections on a screen
  static const double sectionGap = 32.0;
  
  /// Gap between a header and its content
  static const double headerContentGap = 12.0;
  
  /// Gap between form fields
  static const double formFieldGap = 16.0;
  
  /// Gap between buttons in a group
  static const double buttonGap = 12.0;

  // ═══════════════════════════════════════════════════════════════════
  // TOUCH TARGETS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Minimum touch target size (iOS guideline)
  static const double minTouchTarget = 44.0;
  
  /// Recommended touch target size (Android guideline)
  static const double touchTarget = 48.0;
  
  /// Large touch target (for primary actions)
  static const double largeTouchTarget = 56.0;

  // ═══════════════════════════════════════════════════════════════════
  // BORDER RADIUS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Small radius - chips, tags (8px)
  static const double radiusSm = 8.0;
  
  /// Medium radius - buttons, inputs (12px)
  static const double radiusMd = 12.0;
  
  /// Large radius - cards, sheets (16px)
  static const double radiusLg = 16.0;
  
  /// Extra large radius - hero cards, modals (20px)
  static const double radiusXl = 20.0;
  
  /// Full radius - pills, circular progress (9999px)
  static const double radiusFull = 9999.0;

  // ═══════════════════════════════════════════════════════════════════
  // CONVENIENCE BORDER RADIUS
  // ═══════════════════════════════════════════════════════════════════
  
  static BorderRadius get borderRadiusSm => BorderRadius.circular(radiusSm);
  static BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);
  static BorderRadius get borderRadiusXl => BorderRadius.circular(radiusXl);
  static BorderRadius get borderRadiusFull => BorderRadius.circular(radiusFull);

  // ═══════════════════════════════════════════════════════════════════
  // EDGE INSETS PRESETS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Standard screen padding
  static EdgeInsets get screenPadding => const EdgeInsets.symmetric(
    horizontal: screenPaddingHorizontal,
    vertical: screenPaddingVertical,
  );
  
  /// Screen insets - alias for screenPadding
  static EdgeInsets get screenInsets => const EdgeInsets.all(screenPaddingHorizontal);
  
  /// Horizontal only screen padding
  static EdgeInsets get screenPaddingHorizontalOnly => const EdgeInsets.symmetric(
    horizontal: screenPaddingHorizontal,
  );
  
  /// Card padding
  static EdgeInsets get cardInsets => const EdgeInsets.all(cardPadding);
  
  /// Large card padding
  static EdgeInsets get cardInsetsLarge => const EdgeInsets.all(cardPaddingLarge);
  
  /// Button padding
  static EdgeInsets get buttonPadding => const EdgeInsets.symmetric(
    horizontal: xl,
    vertical: md + 2, // 14px
  );
  
  /// Small button padding
  static EdgeInsets get buttonPaddingSmall => const EdgeInsets.symmetric(
    horizontal: base,
    vertical: sm + 2, // 10px
  );
  
  /// Input field padding
  static EdgeInsets get inputPadding => const EdgeInsets.all(base);
  
  /// Chip padding
  static EdgeInsets get chipPadding => const EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
  
  /// List item padding
  static EdgeInsets get listItemPadding => const EdgeInsets.symmetric(
    horizontal: base,
    vertical: md,
  );

  // ═══════════════════════════════════════════════════════════════════
  // SIZED BOX PRESETS (for gaps)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Vertical gap - xs (4px)
  static SizedBox get vGapXs => const SizedBox(height: xs);
  
  /// Vertical gap - sm (8px)
  static SizedBox get vGapSm => const SizedBox(height: sm);
  
  /// Vertical gap - md (12px)
  static SizedBox get vGapMd => const SizedBox(height: md);
  
  /// Vertical gap - base (16px)
  static SizedBox get vGapBase => const SizedBox(height: base);
  
  /// Vertical gap - lg (20px)
  static SizedBox get vGapLg => const SizedBox(height: lg);
  
  /// Vertical gap - xl (24px)
  static SizedBox get vGapXl => const SizedBox(height: xl);
  
  /// Vertical gap - xxl (32px)
  static SizedBox get vGapXxl => const SizedBox(height: xxl);
  
  /// Vertical gap - xxxl (48px)
  static SizedBox get vGapXxxl => const SizedBox(height: xxxl);
  
  /// Horizontal gap - xs (4px)
  static SizedBox get hGapXs => const SizedBox(width: xs);
  
  /// Horizontal gap - sm (8px)
  static SizedBox get hGapSm => const SizedBox(width: sm);
  
  /// Horizontal gap - md (12px)
  static SizedBox get hGapMd => const SizedBox(width: md);
  
  /// Horizontal gap - base (16px)
  static SizedBox get hGapBase => const SizedBox(width: base);
  
  /// Horizontal gap - lg (20px)
  static SizedBox get hGapLg => const SizedBox(width: lg);
  
  /// Horizontal gap - xl (24px)
  static SizedBox get hGapXl => const SizedBox(width: xl);

  // ═══════════════════════════════════════════════════════════════════
  // CONTENT CONSTRAINTS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Maximum content width for readability
  static const double maxContentWidth = 720.0;
  
  /// Maximum card width
  static const double maxCardWidth = 400.0;
  
  /// Minimum card height for touch
  static const double minCardHeight = 80.0;
}

/// Extension for easier SizedBox creation
extension SpacingExtension on num {
  SizedBox get vGap => SizedBox(height: toDouble());
  SizedBox get hGap => SizedBox(width: toDouble());
}
