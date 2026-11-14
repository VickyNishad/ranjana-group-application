import 'package:flutter/widgets.dart';

import 'breakpoints.dart';
import 'responsive_value.dart';

/// Builds based on the breakpoint of the **parent constraints**.
///
/// Prefer this inside sections/components so they adapt to the space they
/// are actually given (e.g. a card in a sidebar), not the whole window.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    Breakpoint breakpoint,
    BoxConstraints constraints,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return builder(context, Breakpoint.fromWidth(width), constraints);
      },
    );
  }
}

/// Page-level (viewport) breakpoint helpers.
extension ResponsiveContext on BuildContext {
  /// Breakpoint of the current viewport width.
  Breakpoint get breakpoint =>
      Breakpoint.fromWidth(MediaQuery.sizeOf(this).width);

  /// Resolves a [ResponsiveValue] for the current viewport.
  T responsive<T>(ResponsiveValue<T> value) => value.resolve(breakpoint);
}
