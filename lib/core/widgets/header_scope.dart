import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Shares the floating site header's layout with the page below it, so
/// full-bleed top sections (hero, page banners) can run underneath the
/// header and inset their content by its measured height.
class HeaderScope extends InheritedWidget {
  const HeaderScope({
    super.key,
    required this.height,
    required this.extendBehindHeader,
    required super.child,
  });

  /// Measured height of the (expanded) header.
  final ValueListenable<double> height;

  /// The page's first section runs underneath the header.
  final bool extendBehindHeader;

  static HeaderScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HeaderScope>();

  @override
  bool updateShouldNotify(HeaderScope old) =>
      old.extendBehindHeader != extendBehindHeader || old.height != height;
}

/// Rebuilds with the header inset (0 when the page does not run under the
/// header, or outside a site shell).
class HeaderInsetBuilder extends StatelessWidget {
  const HeaderInsetBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, double inset) builder;

  @override
  Widget build(BuildContext context) {
    final scope = HeaderScope.maybeOf(context);
    if (scope == null || !scope.extendBehindHeader) return builder(context, 0);
    return ValueListenableBuilder<double>(
      valueListenable: scope.height,
      builder: (context, h, _) => builder(context, h),
    );
  }
}
