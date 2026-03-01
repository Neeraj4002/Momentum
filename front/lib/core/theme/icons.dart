/// Trajectory App Icons
/// Using Phosphor Icons for a consistent, refined look
/// 
/// Phosphor provides elegant, versatile icons that align with
/// the "Thoughtful Clarity" design philosophy.

import 'package:phosphor_flutter/phosphor_flutter.dart';

/// App Icons - Centralized icon definitions using Phosphor
/// 
/// Usage: AppIcons.home (regular weight) or AppIcons.homeFill (filled)
class AppIcons {
  AppIcons._();
  
  // ═══════════════════════════════════════════════════════════════════════════
  // NAVIGATION
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Home/Today
  static PhosphorIconData get home => PhosphorIcons.house();
  static PhosphorIconData get homeFill => PhosphorIcons.house(PhosphorIconsStyle.fill);
  
  /// Tasks/Calendar
  static PhosphorIconData get tasks => PhosphorIcons.calendarCheck();
  static PhosphorIconData get tasksFill => PhosphorIcons.calendarCheck(PhosphorIconsStyle.fill);
  
  /// Focus/Timer
  static PhosphorIconData get timer => PhosphorIcons.timer();
  static PhosphorIconData get timerFill => PhosphorIcons.timer(PhosphorIconsStyle.fill);
  
  /// Goals/Flag
  static PhosphorIconData get goals => PhosphorIcons.target();
  static PhosphorIconData get goalsFill => PhosphorIcons.target(PhosphorIconsStyle.fill);
  
  /// Profile/User
  static PhosphorIconData get profile => PhosphorIcons.user();
  static PhosphorIconData get profileFill => PhosphorIcons.user(PhosphorIconsStyle.fill);
  
  // ═══════════════════════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Play
  static PhosphorIconData get play => PhosphorIcons.play();
  static PhosphorIconData get playFill => PhosphorIcons.play(PhosphorIconsStyle.fill);
  static PhosphorIconData get playCircle => PhosphorIcons.playCircle();
  static PhosphorIconData get playCircleFill => PhosphorIcons.playCircle(PhosphorIconsStyle.fill);
  
  /// Pause
  static PhosphorIconData get pause => PhosphorIcons.pause();
  static PhosphorIconData get pauseFill => PhosphorIcons.pause(PhosphorIconsStyle.fill);
  static PhosphorIconData get pauseCircle => PhosphorIcons.pauseCircle();
  
  /// Stop
  static PhosphorIconData get stop => PhosphorIcons.stop();
  static PhosphorIconData get stopFill => PhosphorIcons.stop(PhosphorIconsStyle.fill);
  
  /// Skip
  static PhosphorIconData get skip => PhosphorIcons.skipForward();
  static PhosphorIconData get skipBack => PhosphorIcons.skipBack();
  
  /// Check/Complete
  static PhosphorIconData get check => PhosphorIcons.check();
  static PhosphorIconData get checkCircle => PhosphorIcons.checkCircle();
  static PhosphorIconData get checkCircleFill => PhosphorIcons.checkCircle(PhosphorIconsStyle.fill);
  
  /// Add
  static PhosphorIconData get add => PhosphorIcons.plus();
  static PhosphorIconData get addCircle => PhosphorIcons.plusCircle();
  static PhosphorIconData get addCircleFill => PhosphorIcons.plusCircle(PhosphorIconsStyle.fill);
  
  /// Edit
  static PhosphorIconData get edit => PhosphorIcons.pencilSimple();
  static PhosphorIconData get editFill => PhosphorIcons.pencilSimple(PhosphorIconsStyle.fill);
  
  /// Delete
  static PhosphorIconData get delete => PhosphorIcons.trash();
  static PhosphorIconData get deleteFill => PhosphorIcons.trash(PhosphorIconsStyle.fill);
  
  /// Close
  static PhosphorIconData get close => PhosphorIcons.x();
  static PhosphorIconData get closeCircle => PhosphorIcons.xCircle();
  
  /// Back
  static PhosphorIconData get back => PhosphorIcons.arrowLeft();
  static PhosphorIconData get backCircle => PhosphorIcons.arrowCircleLeft();
  
  /// Forward/Next
  static PhosphorIconData get forward => PhosphorIcons.arrowRight();
  static PhosphorIconData get chevronRight => PhosphorIcons.caretRight();
  static PhosphorIconData get chevronDown => PhosphorIcons.caretDown();
  
  /// Refresh
  static PhosphorIconData get refresh => PhosphorIcons.arrowClockwise();
  
  /// Settings
  static PhosphorIconData get settings => PhosphorIcons.gear();
  static PhosphorIconData get settingsFill => PhosphorIcons.gear(PhosphorIconsStyle.fill);
  
  /// Logout
  static PhosphorIconData get logout => PhosphorIcons.signOut();
  
  // ═══════════════════════════════════════════════════════════════════════════
  // STATUS & FEEDBACK
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Success
  static PhosphorIconData get success => PhosphorIcons.checkCircle(PhosphorIconsStyle.fill);
  
  /// Warning
  static PhosphorIconData get warning => PhosphorIcons.sealWarning();
  static PhosphorIconData get warningFill => PhosphorIcons.sealWarning(PhosphorIconsStyle.fill);
  
  /// Error
  static PhosphorIconData get error => PhosphorIcons.xCircle();
  static PhosphorIconData get errorFill => PhosphorIcons.xCircle(PhosphorIconsStyle.fill);
  
  /// Info
  static PhosphorIconData get info => PhosphorIcons.info();
  static PhosphorIconData get infoFill => PhosphorIcons.info(PhosphorIconsStyle.fill);
  
  // ═══════════════════════════════════════════════════════════════════════════
  // CONTENT & DATA
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Streak/Fire
  static PhosphorIconData get streak => PhosphorIcons.fire();
  static PhosphorIconData get streakFill => PhosphorIcons.fire(PhosphorIconsStyle.fill);
  
  /// Trophy
  static PhosphorIconData get trophy => PhosphorIcons.trophy();
  static PhosphorIconData get trophyFill => PhosphorIcons.trophy(PhosphorIconsStyle.fill);
  
  /// Star
  static PhosphorIconData get star => PhosphorIcons.star();
  static PhosphorIconData get starFill => PhosphorIcons.star(PhosphorIconsStyle.fill);
  
  /// Clock/Time
  static PhosphorIconData get clock => PhosphorIcons.clock();
  static PhosphorIconData get clockFill => PhosphorIcons.clock(PhosphorIconsStyle.fill);
  
  /// Calendar
  static PhosphorIconData get calendar => PhosphorIcons.calendar();
  static PhosphorIconData get calendarFill => PhosphorIcons.calendar(PhosphorIconsStyle.fill);
  static PhosphorIconData get calendarBlank => PhosphorIcons.calendarBlank();
  
  /// Chart/Progress
  static PhosphorIconData get chart => PhosphorIcons.chartLine();
  static PhosphorIconData get chartUp => PhosphorIcons.trendUp();
  static PhosphorIconData get chartDown => PhosphorIcons.trendDown();
  
  /// Book/Study
  static PhosphorIconData get book => PhosphorIcons.book();
  static PhosphorIconData get bookFill => PhosphorIcons.book(PhosphorIconsStyle.fill);
  static PhosphorIconData get bookOpen => PhosphorIcons.bookOpen();
  
  /// Note/Document
  static PhosphorIconData get note => PhosphorIcons.note();
  static PhosphorIconData get noteFill => PhosphorIcons.note(PhosphorIconsStyle.fill);
  
  /// Tag
  static PhosphorIconData get tag => PhosphorIcons.tag();
  static PhosphorIconData get tagFill => PhosphorIcons.tag(PhosphorIconsStyle.fill);
  
  /// Folder
  static PhosphorIconData get folder => PhosphorIcons.folder();
  static PhosphorIconData get folderFill => PhosphorIcons.folder(PhosphorIconsStyle.fill);
  
  // ═══════════════════════════════════════════════════════════════════════════
  // EMOTIONS & CHECK-IN
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Smiley faces for check-ins
  static PhosphorIconData get happyFace => PhosphorIcons.smiley();
  static PhosphorIconData get happyFaceFill => PhosphorIcons.smiley(PhosphorIconsStyle.fill);
  static PhosphorIconData get neutralFace => PhosphorIcons.smileyMeh();
  static PhosphorIconData get sadFace => PhosphorIcons.smileySad();
  
  /// Heart
  static PhosphorIconData get heart => PhosphorIcons.heart();
  static PhosphorIconData get heartFill => PhosphorIcons.heart(PhosphorIconsStyle.fill);
  
  /// Lightning (energy/motivation)
  static PhosphorIconData get lightning => PhosphorIcons.lightning();
  static PhosphorIconData get lightningFill => PhosphorIcons.lightning(PhosphorIconsStyle.fill);
  
  // ═══════════════════════════════════════════════════════════════════════════
  // MISC
  // ═══════════════════════════════════════════════════════════════════════════
  
  /// Eye (visibility)
  static PhosphorIconData get eye => PhosphorIcons.eye();
  static PhosphorIconData get eyeSlash => PhosphorIcons.eyeSlash();
  
  /// Lock
  static PhosphorIconData get lock => PhosphorIcons.lock();
  static PhosphorIconData get lockFill => PhosphorIcons.lock(PhosphorIconsStyle.fill);
  
  /// Email
  static PhosphorIconData get email => PhosphorIcons.envelope();
  static PhosphorIconData get emailFill => PhosphorIcons.envelope(PhosphorIconsStyle.fill);
  
  /// Person/User
  static PhosphorIconData get person => PhosphorIcons.user();
  static PhosphorIconData get personFill => PhosphorIcons.user(PhosphorIconsStyle.fill);
  
  /// Rocket (launch/start)
  static PhosphorIconData get rocket => PhosphorIcons.rocket();
  static PhosphorIconData get rocketFill => PhosphorIcons.rocket(PhosphorIconsStyle.fill);
  
  /// Sun/Moon (theme)
  static PhosphorIconData get sun => PhosphorIcons.sun();
  static PhosphorIconData get moon => PhosphorIcons.moon();
  
  /// Notification/Bell
  static PhosphorIconData get notification => PhosphorIcons.bell();
  static PhosphorIconData get notificationFill => PhosphorIcons.bell(PhosphorIconsStyle.fill);
  
  /// More (dots)
  static PhosphorIconData get more => PhosphorIcons.dotsThree();
  static PhosphorIconData get moreVertical => PhosphorIcons.dotsThreeVertical();
  
  /// Link
  static PhosphorIconData get link => PhosphorIcons.link();
  
  /// Share
  static PhosphorIconData get share => PhosphorIcons.shareNetwork();
  
  /// Copy
  static PhosphorIconData get copy => PhosphorIcons.copy();
  
  /// Empty/circle (unchecked)
  static PhosphorIconData get circle => PhosphorIcons.circle();
  static PhosphorIconData get circleFill => PhosphorIcons.circle(PhosphorIconsStyle.fill);
  
  /// Sparkle (magic/highlight)
  static PhosphorIconData get sparkle => PhosphorIcons.sparkle();
  static PhosphorIconData get sparkleFill => PhosphorIcons.sparkle(PhosphorIconsStyle.fill);
  
  /// Brain (focus/learning)
  static PhosphorIconData get brain => PhosphorIcons.brain();
  
  /// Coffee (break)
  static PhosphorIconData get coffee => PhosphorIcons.coffee();
  
  /// Graduation cap
  static PhosphorIconData get graduation => PhosphorIcons.graduationCap();
}
