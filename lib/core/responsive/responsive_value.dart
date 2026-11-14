import 'breakpoints.dart';

/// A value that varies by [Breakpoint], mobile-first.
///
/// Only [mobile] is required. When a breakpoint has no explicit value, the
/// nearest **smaller** defined value is used (e.g. an undefined `laptop`
/// falls back to `tablet`, then `mobile`). `xs` falls back to `mobile` if
/// not defined.
class ResponsiveValue<T> {
  const ResponsiveValue({
    required this.mobile,
    this.xs,
    this.tablet,
    this.laptop,
    this.desktop,
    this.xl,
  });

  /// Same value on every breakpoint.
  const ResponsiveValue.all(T value) : this(mobile: value);

  final T? xs;
  final T mobile;
  final T? tablet;
  final T? laptop;
  final T? desktop;
  final T? xl;

  T resolve(Breakpoint bp) {
    switch (bp) {
      case Breakpoint.xs:
        return xs ?? mobile;
      case Breakpoint.mobile:
        return mobile;
      case Breakpoint.tablet:
        return tablet ?? mobile;
      case Breakpoint.laptop:
        return laptop ?? tablet ?? mobile;
      case Breakpoint.desktop:
        return desktop ?? laptop ?? tablet ?? mobile;
      case Breakpoint.xl:
        return xl ?? desktop ?? laptop ?? tablet ?? mobile;
    }
  }
}
