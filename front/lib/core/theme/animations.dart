import 'package:flutter/material.dart';

/// Trajectory Animation System
/// 
/// Animations should feel purposeful and confident, like a skilled mentor
/// guiding your attention—not a clown juggling distractions.
class AppAnimations {
  AppAnimations._();

  // ═══════════════════════════════════════════════════════════════════
  // DURATIONS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Instant - 100ms (button feedback)
  static const Duration instant = Duration(milliseconds: 100);
  
  /// Fast - 150ms (small state changes)
  static const Duration fast = Duration(milliseconds: 150);
  
  /// Normal - 200ms (most transitions)
  static const Duration normal = Duration(milliseconds: 200);
  
  /// Slow - 300ms (page transitions)
  static const Duration slow = Duration(milliseconds: 300);
  
  /// Slower - 500ms (celebration moments)
  static const Duration slower = Duration(milliseconds: 500);
  
  /// Slowest - 800ms (complex sequences)
  static const Duration slowest = Duration(milliseconds: 800);

  // ═══════════════════════════════════════════════════════════════════
  // CURVES
  // ═══════════════════════════════════════════════════════════════════
  
  /// Ease out - Elements entering (decelerating)
  static const Curve easeOut = Curves.easeOut;
  
  /// Ease in - Elements exiting (accelerating)
  static const Curve easeIn = Curves.easeIn;
  
  /// Ease in out - Moving elements
  static const Curve easeInOut = Curves.easeInOut;
  
  /// Spring - Playful bounce for celebratory moments
  /// Equivalent to cubic-bezier(0.34, 1.56, 0.64, 1)
  static const Curve spring = Curves.elasticOut;
  
  /// Gentle spring - Subtle bounce
  static const Curve gentleSpring = Curves.easeOutBack;
  
  /// Linear - Constant speed (use sparingly)
  static const Curve linear = Curves.linear;
  
  /// Decelerate - Strong slowdown at end
  static const Curve decelerate = Curves.decelerate;

  // ═══════════════════════════════════════════════════════════════════
  // COMMON ANIMATION PRESETS
  // ═══════════════════════════════════════════════════════════════════
  
  /// Default animation settings
  static const Duration defaultDuration = normal;
  static const Curve defaultCurve = easeOut;
  
  /// Button press animation
  static const Duration buttonPressDuration = instant;
  static const Curve buttonPressCurve = easeOut;
  
  /// Card hover animation
  static const Duration cardHoverDuration = fast;
  static const Curve cardHoverCurve = easeOut;
  
  /// Page transition animation
  static const Duration pageTransitionDuration = slow;
  static const Curve pageTransitionCurve = easeInOut;
  
  /// Modal appearance animation
  static const Duration modalDuration = normal;
  static const Curve modalCurve = easeOut;
  
  /// Fade animation
  static const Duration fadeDuration = fast;
  static const Curve fadeCurve = easeOut;
  
  /// Progress animation
  static const Duration progressDuration = slow;
  static const Curve progressCurve = easeInOut;
  
  /// Celebration animation
  static const Duration celebrationDuration = slower;
  static const Curve celebrationCurve = gentleSpring;

  // ═══════════════════════════════════════════════════════════════════
  // STAGGER DELAYS (for list animations)
  // ═══════════════════════════════════════════════════════════════════
  
  /// Delay between list item appearances
  static const Duration staggerDelay = Duration(milliseconds: 50);
  
  /// Maximum stagger delay (cap for long lists)
  static const Duration maxStaggerDelay = Duration(milliseconds: 300);
  
  /// Calculate stagger delay for item at index
  static Duration getStaggerDelay(int index) {
    final delay = Duration(milliseconds: index * staggerDelay.inMilliseconds);
    return delay > maxStaggerDelay ? maxStaggerDelay : delay;
  }

  // ═══════════════════════════════════════════════════════════════════
  // TASK COMPLETION CELEBRATION SEQUENCE
  // ═══════════════════════════════════════════════════════════════════
  
  /// Checkbox fill
  static const celebrationStep1 = Duration(milliseconds: 150);
  
  /// Card lift and glow
  static const celebrationStep2 = Duration(milliseconds: 200);
  
  /// Confetti burst
  static const celebrationStep3 = Duration(milliseconds: 300);
  
  /// Progress ring update
  static const celebrationStep4 = Duration(milliseconds: 400);
  
  /// Card settle
  static const celebrationStep5 = Duration(milliseconds: 200);

  // ═══════════════════════════════════════════════════════════════════
  // SCALE VALUES
  // ═══════════════════════════════════════════════════════════════════
  
  /// Hover scale (slight lift)
  static const double hoverScale = 1.02;
  
  /// Press scale (slight press)
  static const double pressScale = 0.98;
  
  /// Celebration scale (pulse)
  static const double celebrationScale = 1.05;
  
  /// Subtle pulse scale
  static const double subtlePulseScale = 1.01;
}

/// Helper extension for easier animation creation
extension AnimationExtension on Widget {
  /// Wrap with AnimatedOpacity
  Widget fadeIn({
    required bool visible,
    Duration duration = AppAnimations.fadeDuration,
    Curve curve = AppAnimations.fadeCurve,
  }) {
    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: duration,
      curve: curve,
      child: this,
    );
  }
  
  /// Wrap with AnimatedScale
  Widget animatedScale({
    required double scale,
    Duration duration = AppAnimations.fast,
    Curve curve = AppAnimations.easeOut,
  }) {
    return AnimatedScale(
      scale: scale,
      duration: duration,
      curve: curve,
      child: this,
    );
  }
}

/// Page route with fade transition
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppAnimations.pageTransitionDuration,
          reverseTransitionDuration: AppAnimations.normal,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: AppAnimations.pageTransitionCurve,
              ),
              child: child,
            );
          },
        );
}

/// Page route with slide transition
class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  SlidePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppAnimations.pageTransitionDuration,
          reverseTransitionDuration: AppAnimations.normal,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: AppAnimations.pageTransitionCurve),
            );
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
}
