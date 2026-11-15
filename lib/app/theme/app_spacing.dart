import '../../core/responsive/responsive_value.dart';

/// Spacing, sizing and radius tokens. All layout dimensions come from here.
abstract final class AppSpacing {
  // ---- 4pt scale -----------------------------------------------------------
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
  static const double huge = 96;

  // ---- Responsive layout ---------------------------------------------------
  /// Horizontal page padding on each side.
  static const pageGutter = ResponsiveValue<double>(
    xs: 16,
    mobile: 20,
    tablet: 32,
    laptop: 48,
    desktop: 64,
    xl: 80,
  );

  /// Max width of the content column (excluding gutters).
  static const maxContentWidth = ResponsiveValue<double>(
    mobile: 1280,
    desktop: 1440,
    xl: 1600,
  );

  /// Narrow column for long-form reading (articles, legal pages).
  static const double readingWidth = 760;

  /// Vertical padding at the top and bottom of each page section.
  static const sectionVertical = ResponsiveValue<double>(
    xs: 48,
    mobile: 56,
    tablet: 72,
    laptop: 96,
    desktop: 112,
  );

  /// Header bar height.
  static const headerHeight = ResponsiveValue<double>(mobile: 64, laptop: 80);

  // ---- Shape ---------------------------------------------------------------
  /// Industrial look: crisp, lightly rounded corners. Do not exceed [radiusMd].
  static const double radiusSm = 4;
  static const double radiusMd = 6;

  // ---- Accessibility -------------------------------------------------------
  /// Minimum interactive target size (WCAG 2.5.5 / Material guidance).
  static const double minTouchTarget = 48;
}
