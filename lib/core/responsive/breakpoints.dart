/// Width-based breakpoints for the Ranjana Group website.
///
/// Breakpoints are resolved from the **available layout width** (not device
/// type), so browser zoom, split-screen and resized windows behave correctly.
///
/// | Breakpoint | Width range   |
/// |------------|---------------|
/// | xs         | < 375         |
/// | mobile     | 375 – 599     |
/// | tablet     | 600 – 1023    |
/// | laptop     | 1024 – 1439   |
/// | desktop    | 1440 – 1919   |
/// | xl         | >= 1920       |
enum Breakpoint {
  xs(0),
  mobile(375),
  tablet(600),
  laptop(1024),
  desktop(1440),
  xl(1920);

  const Breakpoint(this.minWidth);

  /// Inclusive lower bound of this breakpoint, in logical pixels.
  final double minWidth;

  /// Resolves the breakpoint for a given [width] in logical pixels.
  static Breakpoint fromWidth(double width) {
    for (final bp in Breakpoint.values.reversed) {
      if (width >= bp.minWidth) return bp;
    }
    return Breakpoint.xs;
  }

  /// Phones (xs + mobile): single-column layouts, drawer navigation.
  bool get isMobile => index <= Breakpoint.mobile.index;

  /// Tablets: two-column layouts, drawer navigation.
  bool get isTablet => this == Breakpoint.tablet;

  /// Laptop and larger: multi-column layouts, full horizontal navigation.
  bool get isDesktop => index >= Breakpoint.laptop.index;

  /// Whether the full horizontal navigation bar fits.
  bool get usesFullNavigation => isDesktop;

  bool operator >=(Breakpoint other) => index >= other.index;
  bool operator <=(Breakpoint other) => index <= other.index;
  bool operator >(Breakpoint other) => index > other.index;
  bool operator <(Breakpoint other) => index < other.index;
}
