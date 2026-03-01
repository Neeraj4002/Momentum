import 'package:flutter/material.dart';

/// Trajectory Shadow System
/// 
/// Shadows create depth and hierarchy without the "comic border" look.
/// Subtle shadows for calm interfaces.
class AppShadows {
  AppShadows._();

  // ═══════════════════════════════════════════════════════════════════
  // LIGHT MODE SHADOWS
  // ═══════════════════════════════════════════════════════════════════
  
  /// No shadow - flat elements
  static List<BoxShadow> get none => [];
  
  /// Extra small shadow - subtle lift for chips
  static List<BoxShadow> get xs => [
    BoxShadow(
      color: const Color(0x0A000000),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];
  
  /// Small shadow - default card elevation
  static List<BoxShadow> get sm => [
    BoxShadow(
      color: const Color(0x0A000000),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: const Color(0x0F000000),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];
  
  /// Medium shadow - elevated cards, hover states
  static List<BoxShadow> get md => [
    BoxShadow(
      color: const Color(0x0D000000),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0x0A000000),
      blurRadius: 3,
      offset: const Offset(0, 2),
    ),
  ];
  
  /// Large shadow - modals, hero cards
  static List<BoxShadow> get lg => [
    BoxShadow(
      color: const Color(0x0D000000),
      blurRadius: 6,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0x1A000000),
      blurRadius: 15,
      offset: const Offset(0, 10),
    ),
  ];
  
  /// Extra large shadow - popovers, dropdowns
  static List<BoxShadow> get xl => [
    BoxShadow(
      color: const Color(0x1A000000),
      blurRadius: 25,
      offset: const Offset(0, 20),
    ),
    BoxShadow(
      color: const Color(0x0D000000),
      blurRadius: 10,
      offset: const Offset(0, 8),
    ),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // COLORED SHADOWS (for buttons)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Primary button shadow (indigo tinted)
  static List<BoxShadow> get primaryButton => [
    BoxShadow(
      color: const Color(0x334F46E5), // 20% indigo
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
  
  /// Success shadow (teal tinted)
  static List<BoxShadow> get success => [
    BoxShadow(
      color: const Color(0x3314B8A6), // 20% teal
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
  
  /// Warning shadow (amber tinted)
  static List<BoxShadow> get warning => [
    BoxShadow(
      color: const Color(0x33F59E0B), // 20% amber
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // DARK MODE SHADOWS (subtle glows instead)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Dark small shadow - uses subtle white glow
  static List<BoxShadow> get darkSm => [
    BoxShadow(
      color: const Color(0x0DFFFFFF),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
  
  /// Dark medium shadow
  static List<BoxShadow> get darkMd => [
    BoxShadow(
      color: const Color(0x0DFFFFFF),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  /// Dark large shadow
  static List<BoxShadow> get darkLg => [
    BoxShadow(
      color: const Color(0x0DFFFFFF),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // FOCUS SHADOWS (for accessibility)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Focus ring for interactive elements
  static List<BoxShadow> get focusRing => [
    BoxShadow(
      color: const Color(0x264F46E5), // 15% indigo
      blurRadius: 0,
      spreadRadius: 3,
    ),
  ];
  
  /// Error focus ring
  static List<BoxShadow> get errorFocusRing => [
    BoxShadow(
      color: const Color(0x26EF4444), // 15% red
      blurRadius: 0,
      spreadRadius: 3,
    ),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // INNER SHADOWS (for inputs, wells)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Inner shadow for input fields
  static List<BoxShadow> get innerSm => [
    BoxShadow(
      color: const Color(0x0A000000),
      blurRadius: 2,
      offset: const Offset(0, 1),
      // Note: Flutter BoxShadow doesn't support inset
      // Use Container with gradient for inner shadow effect
    ),
  ];

  // ═══════════════════════════════════════════════════════════════════
  // HELPER METHODS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Get appropriate shadow for brightness
  static List<BoxShadow> getShadow(
    Brightness brightness, {
    ShadowSize size = ShadowSize.sm,
  }) {
    if (brightness == Brightness.dark) {
      switch (size) {
        case ShadowSize.none:
          return none;
        case ShadowSize.xs:
          return darkSm;
        case ShadowSize.sm:
          return darkSm;
        case ShadowSize.md:
          return darkMd;
        case ShadowSize.lg:
          return darkLg;
        case ShadowSize.xl:
          return darkLg;
      }
    } else {
      switch (size) {
        case ShadowSize.none:
          return none;
        case ShadowSize.xs:
          return xs;
        case ShadowSize.sm:
          return sm;
        case ShadowSize.md:
          return md;
        case ShadowSize.lg:
          return lg;
        case ShadowSize.xl:
          return xl;
      }
    }
  }

  /// Create a combined BoxDecoration with shadow
  static BoxDecoration cardDecoration({
    Color? color,
    BorderRadius? borderRadius,
    ShadowSize shadowSize = ShadowSize.sm,
    Brightness brightness = Brightness.light,
    Border? border,
    Gradient? gradient,
  }) {
    return BoxDecoration(
      color: gradient == null ? (color ?? Colors.white) : null,
      gradient: gradient,
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      border: border,
      boxShadow: getShadow(brightness, size: shadowSize),
    );
  }
}

/// Shadow size enum for type-safe shadow selection
enum ShadowSize {
  none,
  xs,
  sm,
  md,
  lg,
  xl,
}
