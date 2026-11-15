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
    tablet: 64,
    laptop: 80,
    desktop: 88,
    xl: 96,
  );

  /// Gap between a section intro and its content.
  static const sectionContentGap = ResponsiveValue<double>(
    mobile: 32,
    laptop: 40,
  );

  /// Gap between cards in a grid.
  static const gridGap = ResponsiveValue<double>(mobile: 16, tablet: 24);

  /// Inner padding of standard cards.
  static const cardPadding = ResponsiveValue<double>(mobile: 16, tablet: 20);

  /// Header bar height at the top of the page.
  static const headerHeight = ResponsiveValue<double>(mobile: 56, laptop: 72);

  /// Header bar height once the page has scrolled.
  static const headerHeightCondensed = ResponsiveValue<double>(
    mobile: 56,
    laptop: 60,
  );

  // ---- Shape ---------------------------------------------------------------
  /// Tags, chips, tooltips.
  static const double radiusXs = 4;

  /// Buttons, inputs, icon buttons.
  static const double radiusSm = 8;

  /// Compact cards, client cards, image frames, menus.
  static const double radiusMd = 12;

  /// Product / feature / news cards, form panels.
  static const double radiusLg = 16;

  // ---- Controls --------------------------------------------------------------
  /// Visual heights of buttons (small / default / large CTA).
  static const double buttonHeightSm = 36;
  static const double buttonHeight = 44;
  static const double buttonHeightLg = 48;

  /// Visual height of single-line text inputs.
  static const double inputHeight = 46;

  /// Icon sizes inside buttons.
  static const double iconSm = 16;
  static const double icon = 18;

  // ---- Accessibility -------------------------------------------------------
  /// Minimum interactive target size (WCAG 2.5.5 / Material guidance).
  static const double minTouchTarget = 48;
}
