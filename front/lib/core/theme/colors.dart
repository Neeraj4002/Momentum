import 'package:flutter/material.dart';

/// Trajectory Color System - "Thoughtful Depth"
/// 
/// Colors guide attention, create hierarchy, and evoke calm confidence.
/// Based on principles of Calm Technology and intentional minimalism.
class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════════════
  // BRAND COLORS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Deep Navy - Trust, focus, depth, intelligence
  /// Use for: Primary brand, headers, important text
  static const deepNavy = Color(0xFF1E3A5F);
  
  /// Warm Indigo - Creativity, wisdom, ambition
  /// Use for: Primary actions, progress indicators, CTAs
  static const warmIndigo = Color(0xFF4F46E5);
  
  /// Soft Teal - Growth, balance, clarity
  /// Use for: Success states, achievement markers
  static const softTeal = Color(0xFF14B8A6);
  
  /// Warm Amber - Energy, optimism, attention
  /// Use for: Warnings, time-sensitive elements
  static const warmAmber = Color(0xFFF59E0B);
  
  /// Forest Green - Progress, nature, health
  /// Use for: Completion states, positive feedback
  static const forestGreen = Color(0xFF059669);
  
  /// Soft Coral - Urgency without panic
  /// Use for: Gentle alerts, reset reminders (sparingly)
  static const softCoral = Color(0xFFF87171);
  
  /// Coral Red - Alias for softCoral (error states)
  static const coralRed = softCoral;
  
  /// Deep Charcoal - Grounding, sophistication
  /// Use for: Body text, secondary elements
  static const deepCharcoal = Color(0xFF1F2937);

  // ═══════════════════════════════════════════════════════════════════
  // LIGHT MODE PALETTE
  // ═══════════════════════════════════════════════════════════════════
  
  // Background Hierarchy
  /// Primary background - Warm off-white (not clinical)
  static const lightBackground = Color(0xFFFAFBFC);
  
  /// Secondary background - Subtle depth for cards
  static const lightSurfacePrimary = Color(0xFFFFFFFF);
  
  /// Tertiary background - Elevated surfaces
  static const lightSurfaceSecondary = Color(0xFFF3F4F6);
  
  /// Borders and dividers
  static const lightSurfaceTertiary = Color(0xFFE5E7EB);
  
  /// Subtle borders
  static const lightBorder = Color(0xFFE5E7EB);
  
  /// Focus borders
  static const lightBorderFocus = warmIndigo;

  // Text Hierarchy
  /// Primary text - Rich black for main content
  static const lightTextPrimary = Color(0xFF111827);
  
  /// Secondary text - Muted gray for explanations
  static const lightTextSecondary = Color(0xFF4B5563);
  
  /// Tertiary text - Hints, timestamps, captions
  static const lightTextTertiary = Color(0xFF9CA3AF);
  
  /// Disabled text
  static const lightTextDisabled = Color(0xFFD1D5DB);

  // ═══════════════════════════════════════════════════════════════════
  // DARK MODE PALETTE (Evening Study Mode)
  // ═══════════════════════════════════════════════════════════════════
  
  // Surface Hierarchy - Rich navy-blacks for depth
  /// Base background - Primary dark surface
  static const darkBackground = Color(0xFF0F172A);
  
  /// Surface 1 - Elevated cards
  static const darkSurface1 = Color(0xFF1E293B);
  
  /// Surface 2 - Interactive elements
  static const darkSurface2 = Color(0xFF334155);
  
  /// Surface 3 - Hover states
  static const darkSurface3 = Color(0xFF475569);
  
  /// Dark borders
  static const darkBorder = Color(0xFF334155);
  
  /// Dark focus border
  static const darkBorderFocus = Color(0xFF818CF8);

  // Text on Dark - Proper opacity hierarchy
  /// Primary text - 87% white
  static const darkTextPrimary = Color(0xDEFFFFFF);
  
  /// Secondary text - 60% white
  static const darkTextSecondary = Color(0x99FFFFFF);
  
  /// Tertiary text - 38% white
  static const darkTextTertiary = Color(0x61FFFFFF);
  
  /// Disabled text - 25% white
  static const darkTextDisabled = Color(0x40FFFFFF);

  // Adjusted accent colors for dark mode (slightly desaturated)
  static const darkIndigo = Color(0xFF818CF8);
  static const darkTeal = Color(0xFF2DD4BF);
  static const darkAmber = Color(0xFFFBBF24);
  static const darkGreen = Color(0xFF34D399);
  static const darkCoral = Color(0xFFFCA5A5);

  // ═══════════════════════════════════════════════════════════════════
  // SEMANTIC COLORS
  // ═══════════════════════════════════════════════════════════════════
  
  // Success states
  static const success = forestGreen;
  static const successLight = Color(0xFFD1FAE5);
  static const successDark = Color(0xFF065F46);
  
  // Warning states
  static const warning = warmAmber;
  static const warningLight = Color(0xFFFEF3C7);
  static const warningDark = Color(0xFF92400E);
  
  // Error states
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);
  static const errorDark = Color(0xFFDC2626);
  
  // Info states
  static const info = Color(0xFF3B82F6);
  static const infoLight = Color(0xFFDBEAFE);
  static const infoDark = Color(0xFF1D4ED8);

  // ═══════════════════════════════════════════════════════════════════
  // GRADIENT DEFINITIONS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Primary gradient for progress indicators
  static const progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [warmIndigo, softTeal],
  );
  
  /// Hero card gradient (subtle)
  static const heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFF)],
  );
  
  /// Dark hero card gradient
  static const darkHeroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkSurface1, Color(0xFF243247)],
  );
  
  /// Primary gradient for buttons/splash
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmIndigo, Color(0xFF6366F1)],
  );
  
  /// Morning greeting gradient
  static const morningGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFBEB), lightBackground],
  );
  
  /// Evening greeting gradient
  static const eveningGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEDE9FE), lightBackground],
  );

  // ═══════════════════════════════════════════════════════════════════
  // HELPER METHODS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Get appropriate indigo color based on brightness
  static Color getIndigo(Brightness brightness) =>
      brightness == Brightness.light ? warmIndigo : darkIndigo;
  
  /// Get appropriate teal color based on brightness
  static Color getTeal(Brightness brightness) =>
      brightness == Brightness.light ? softTeal : darkTeal;
  
  /// Get appropriate text color based on brightness
  static Color getTextPrimary(Brightness brightness) =>
      brightness == Brightness.light ? lightTextPrimary : darkTextPrimary;
  
  /// Get appropriate surface color based on brightness
  static Color getSurface(Brightness brightness) =>
      brightness == Brightness.light ? lightSurfacePrimary : darkSurface1;
  
  /// Get time-of-day adaptive greeting gradient
  static LinearGradient getGreetingGradient() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return morningGradient; // Morning: warm yellow tint
    } else if (hour >= 12 && hour < 17) {
      return const LinearGradient(
        colors: [Color(0xFFF0FDF4), lightBackground], // Afternoon: fresh green
      );
    } else if (hour >= 17 && hour < 21) {
      return eveningGradient; // Evening: calming purple
    } else {
      return const LinearGradient(
        colors: [Color(0xFFF1F5F9), lightBackground], // Night: cool gray
      );
    }
  }
}
