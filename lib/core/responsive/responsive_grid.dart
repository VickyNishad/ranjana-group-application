import 'package:flutter/widgets.dart';

import '../../app/theme/app_spacing.dart';
import 'responsive_builder.dart';
import 'responsive_value.dart';

/// A wrapping grid whose column count depends on the available width.
///
/// Uses [Wrap] (not a fixed-height GridView) so items with variable content
/// height never clip text, and it never overflows horizontally.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.columns = GridPresets.products,
    this.spacing = AppSpacing.lg,
    this.runSpacing = AppSpacing.lg,
  });

  final List<Widget> children;
  final ResponsiveValue<int> columns;
  final double spacing;
  final double runSpacing;

  /// Width of one item for [maxWidth] and [columnCount], accounting for gaps.
  @visibleForTesting
  static double itemWidth(double maxWidth, int columnCount, double spacing) {
    final cols = columnCount < 1 ? 1 : columnCount;
    final w = (maxWidth - spacing * (cols - 1)) / cols;
    // Floor to avoid sub-pixel rounding pushing the last item to a new row.
    return w.floorToDouble().clamp(0, maxWidth);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, bp, constraints) {
        final cols = columns.resolve(bp);
        final width = itemWidth(constraints.maxWidth, cols, spacing);
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Column-count presets shared across features, so similar content uses
/// the same grid everywhere.
abstract final class GridPresets {
  static const products = ResponsiveValue(
    mobile: 1,
    tablet: 2,
    laptop: 3,
    desktop: 4,
  );
  static const features = ResponsiveValue(mobile: 1, tablet: 2, laptop: 3);
  static const stats = ResponsiveValue(xs: 1, mobile: 2, laptop: 4);
}
