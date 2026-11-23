import 'package:flutter/widgets.dart';

/// Motion tokens: every duration and easing curve on the site comes from
/// here, so transitions feel consistent and restrained.
///
/// Rules: no bounce, small distances, one entrance curve, one exit curve.
/// Widgets resolve durations through [of] so reduced-motion requests turn
/// animations into instant changes.
abstract final class AppMotion {
  // ---- Durations -------------------------------------------------------------
  /// Colour changes (button / link hover).
  static const fast = Duration(milliseconds: 150);

  /// Card hover, navigation indicator, small state changes.
  static const base = Duration(milliseconds: 220);

  /// Drawer, menus, expanding panels.
  static const medium = Duration(milliseconds: 320);

  /// Section entry (fade + rise).
  static const reveal = Duration(milliseconds: 500);

  /// Hero carousel cross-fade.
  static const hero = Duration(milliseconds: 900);

  /// Outgoing hero text fade.
  static const heroTextOut = Duration(milliseconds: 250);

  /// Delay between staggered hero text elements.
  static const stagger = Duration(milliseconds: 60);

  /// Time each hero slide stays on screen.
  static const heroInterval = Duration(seconds: 5);

  /// Number count-up on statistic cards.
  static const countUp = Duration(milliseconds: 900);

  /// Page-to-page route transition.
  static const page = Duration(milliseconds: 220);
  static const pageReverse = Duration(milliseconds: 150);

  // ---- Curves ----------------------------------------------------------------
  /// Entrances and most state changes: smooth deceleration.
  static const Curve standard = Curves.easeOutCubic;

  /// Larger movements (drawer, hero): emphasised deceleration.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Exits: gentle acceleration.
  static const Curve exit = Curves.easeInCubic;

  /// Cross-fades between two states.
  static const Curve crossFade = Curves.easeInOutCubic;

  // ---- Distances -------------------------------------------------------------
  /// Section entry rise, in logical pixels.
  static const double revealOffset = 16;

  /// Hero text rise, in logical pixels.
  static const double heroTextOffset = 12;

  /// Card lift on hover / focus, in logical pixels.
  static const double hoverLift = 3;

  /// Image zoom on card hover.
  static const double hoverZoomScale = 1.04;

  /// Hero background zoom over one slide (1.0 → this).
  static const double heroZoomScale = 1.04;

  /// [d], or zero when the user asked for reduced motion.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;
}
