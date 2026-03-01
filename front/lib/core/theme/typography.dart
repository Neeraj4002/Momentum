import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// Trajectory Typography System
/// 
/// Typography should feel like a well-written letter from a wise mentor—
/// clear, confident, but never cold.
/// 
/// Font: Inter (primary) - Designed for screens, excellent readability
/// Scale: Golden ratio based (1.25 factor between sizes)
class AppTypography {
  AppTypography._();

  // ═══════════════════════════════════════════════════════════════════
  // FONT FAMILY
  // ═══════════════════════════════════════════════════════════════════
  
  /// Primary font family - Inter for excellent screen readability
  static String get fontFamily => GoogleFonts.inter().fontFamily!;
  
  /// Display font family - Manrope for hero/emotional moments
  static String get displayFontFamily => GoogleFonts.manrope().fontFamily!;

  // ═══════════════════════════════════════════════════════════════════
  // DISPLAY STYLES - Hero moments, onboarding
  // ═══════════════════════════════════════════════════════════════════
  
  /// Display 1 - Largest display text (48px)
  /// Use for: Onboarding hero statements, celebration screens
  static TextStyle get display1 => GoogleFonts.manrope(
    fontSize: 48, // 3rem
    fontWeight: FontWeight.w600,
    letterSpacing: -1.5,
    height: 1.1,
  );
  
  /// Display 2 - Secondary display text (36px)
  /// Use for: Page heroes, emotional statements
  static TextStyle get display2 => GoogleFonts.manrope(
    fontSize: 36, // 2.25rem
    fontWeight: FontWeight.w600,
    letterSpacing: -1.0,
    height: 1.2,
  );
  
  /// Display 3 - Tertiary display text (30px)
  /// Use for: Section heroes, feature introductions
  static TextStyle get display3 => GoogleFonts.manrope(
    fontSize: 30, // 1.875rem
    fontWeight: FontWeight.w600,
    letterSpacing: -0.75,
    height: 1.2,
  );
  
  /// Display - Alias for display2 (commonly used)
  static TextStyle get display => display2;

  // ═══════════════════════════════════════════════════════════════════
  // HEADING STYLES - Page structure
  // ═══════════════════════════════════════════════════════════════════
  
  /// Heading 1 - Page titles (24px)
  /// Use for: Main screen titles, primary headings
  static TextStyle get h1 => GoogleFonts.inter(
    fontSize: 24, // 1.5rem
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.25,
  );
  
  /// Heading 2 - Section headers (20px)
  /// Use for: Section titles, card headers
  static TextStyle get h2 => GoogleFonts.inter(
    fontSize: 20, // 1.25rem
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.3,
  );
  
  /// Heading 3 - Subsection headers (18px)
  /// Use for: Subsections, list group headers
  static TextStyle get h3 => GoogleFonts.inter(
    fontSize: 18, // 1.125rem
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.35,
  );
  
  /// Heading 4 - Minor headers (16px semibold)
  /// Use for: Card titles, inline headers
  static TextStyle get h4 => GoogleFonts.inter(
    fontSize: 16, // 1rem
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
  );

  // ═══════════════════════════════════════════════════════════════════
  // BODY STYLES - Content text
  // ═══════════════════════════════════════════════════════════════════
  
  /// Body Large - Emphasized body text (18px)
  /// Use for: Important descriptions, hero subtitles
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 18, // 1.125rem
    fontWeight: FontWeight.w400,
    height: 1.6,
  );
  
  /// Body - Default body text (16px)
  /// Use for: Primary content, descriptions
  static TextStyle get body => GoogleFonts.inter(
    fontSize: 16, // 1rem
    fontWeight: FontWeight.w400,
    height: 1.6,
  );
  
  /// Body Medium - Emphasized default (16px medium)
  /// Use for: Slightly emphasized content
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 16, // 1rem
    fontWeight: FontWeight.w500,
    height: 1.6,
  );
  
  /// Body Small - Secondary text (14px)
  /// Use for: Secondary descriptions, supporting text
  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 14, // 0.875rem
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  // ═══════════════════════════════════════════════════════════════════
  // UI ELEMENT STYLES
  // ═══════════════════════════════════════════════════════════════════
  
  /// Button text style
  /// Use for: All button labels
  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.0,
  );
  
  /// Button small text style
  /// Use for: Secondary/small buttons
  static TextStyle get buttonSmall => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.0,
  );
  
  /// Label text style (14px medium)
  /// Use for: Form labels, chip text
  static TextStyle get label => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.4,
  );
  
  /// Caption text style (12px)
  /// Use for: Timestamps, hints, metadata
  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12, // 0.75rem
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.4,
  );
  
  /// Caption medium style (12px medium)
  /// Use for: Emphasized captions
  static TextStyle get captionMedium => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
    height: 1.4,
  );
  
  /// Overline text style (11px)
  /// Use for: Section labels, category tags
  static TextStyle get overline => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    height: 1.5,
  );

  // ═══════════════════════════════════════════════════════════════════
  // SPECIAL STYLES
  // ═══════════════════════════════════════════════════════════════════
  
  /// Timer display - Large numbers for focus mode
  static TextStyle get timerDisplay => GoogleFonts.inter(
    fontSize: 64,
    fontWeight: FontWeight.w300, // Light for calm appearance
    letterSpacing: -2,
    height: 1.0,
  );
  
  /// Stat number - For statistics and counts
  static TextStyle get statNumber => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -1,
    height: 1.2,
  );
  
  /// Streak number - For streak display
  static TextStyle get streakNumber => GoogleFonts.inter(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.5,
    height: 1.0,
  );

  // ═══════════════════════════════════════════════════════════════════
  // COLOR VARIANTS - Convenience methods
  // ═══════════════════════════════════════════════════════════════════
  
  /// Apply primary text color (light mode)
  static TextStyle withPrimaryColor(TextStyle style) =>
      style.copyWith(color: AppColors.lightTextPrimary);
  
  /// Apply secondary text color (light mode)
  static TextStyle withSecondaryColor(TextStyle style) =>
      style.copyWith(color: AppColors.lightTextSecondary);
  
  /// Apply tertiary text color (light mode)
  static TextStyle withTertiaryColor(TextStyle style) =>
      style.copyWith(color: AppColors.lightTextTertiary);
  
  /// Apply brand color (indigo)
  static TextStyle withBrandColor(TextStyle style) =>
      style.copyWith(color: AppColors.warmIndigo);
  
  /// Apply success color
  static TextStyle withSuccessColor(TextStyle style) =>
      style.copyWith(color: AppColors.forestGreen);
  
  /// Apply white color (for dark backgrounds)
  static TextStyle withWhiteColor(TextStyle style) =>
      style.copyWith(color: Colors.white);

  // ═══════════════════════════════════════════════════════════════════
  // FLUTTER TEXT THEME - For ThemeData integration
  // ═══════════════════════════════════════════════════════════════════
  
  /// Generate Flutter TextTheme for light mode
  static TextTheme get lightTextTheme => TextTheme(
    // Display styles
    displayLarge: display1.copyWith(color: AppColors.lightTextPrimary),
    displayMedium: display2.copyWith(color: AppColors.lightTextPrimary),
    displaySmall: display3.copyWith(color: AppColors.lightTextPrimary),
    
    // Headline styles (mapped to h1-h3)
    headlineLarge: h1.copyWith(color: AppColors.lightTextPrimary),
    headlineMedium: h2.copyWith(color: AppColors.lightTextPrimary),
    headlineSmall: h3.copyWith(color: AppColors.lightTextPrimary),
    
    // Title styles (h4 and labels)
    titleLarge: h4.copyWith(color: AppColors.lightTextPrimary),
    titleMedium: label.copyWith(color: AppColors.lightTextPrimary),
    titleSmall: captionMedium.copyWith(color: AppColors.lightTextSecondary),
    
    // Body styles
    bodyLarge: bodyLarge.copyWith(color: AppColors.lightTextPrimary),
    bodyMedium: body.copyWith(color: AppColors.lightTextPrimary),
    bodySmall: bodySmall.copyWith(color: AppColors.lightTextSecondary),
    
    // Label styles
    labelLarge: button.copyWith(color: AppColors.lightTextPrimary),
    labelMedium: label.copyWith(color: AppColors.lightTextSecondary),
    labelSmall: caption.copyWith(color: AppColors.lightTextTertiary),
  );
  
  /// Generate Flutter TextTheme for dark mode
  static TextTheme get darkTextTheme => TextTheme(
    // Display styles
    displayLarge: display1.copyWith(color: AppColors.darkTextPrimary),
    displayMedium: display2.copyWith(color: AppColors.darkTextPrimary),
    displaySmall: display3.copyWith(color: AppColors.darkTextPrimary),
    
    // Headline styles
    headlineLarge: h1.copyWith(color: AppColors.darkTextPrimary),
    headlineMedium: h2.copyWith(color: AppColors.darkTextPrimary),
    headlineSmall: h3.copyWith(color: AppColors.darkTextPrimary),
    
    // Title styles
    titleLarge: h4.copyWith(color: AppColors.darkTextPrimary),
    titleMedium: label.copyWith(color: AppColors.darkTextPrimary),
    titleSmall: captionMedium.copyWith(color: AppColors.darkTextSecondary),
    
    // Body styles
    bodyLarge: bodyLarge.copyWith(color: AppColors.darkTextPrimary),
    bodyMedium: body.copyWith(color: AppColors.darkTextPrimary),
    bodySmall: bodySmall.copyWith(color: AppColors.darkTextSecondary),
    
    // Label styles
    labelLarge: button.copyWith(color: AppColors.darkTextPrimary),
    labelMedium: label.copyWith(color: AppColors.darkTextSecondary),
    labelSmall: caption.copyWith(color: AppColors.darkTextTertiary),
  );
}
