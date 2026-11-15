import 'package:flutter/widgets.dart';

import '../../app/theme/app_spacing.dart';
import 'responsive_builder.dart';
import 'responsive_value.dart';

/// A wrapping grid whose column count follows the **viewport** breakpoint
/// (so it matches the site-wide breakpoint table), with item widths
/// computed from the actual available width.
///
/// If the grid sits in a narrow container (e.g. half of a split layout),
/// columns are reduced until each item is at least [minItemWidth] wide.
///
/// Uses [Wrap] (not a fixed-height GridView) so items with variable content
/// height never clip text, and it never overflows horizontally.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.columns = GridPresets.products,
    this.spacing,
    this.runSpacing,
    this.minItemWidth = 140,
    this.alignment = WrapAlignment.start,
  });

  final List<Widget> children;
  final ResponsiveValue<int> columns;

  /// Gaps between items; default to [AppSpacing.gridGap] (16 px on
  /// phones, 24 px from tablet up).
  final double? spacing;
  final double? runSpacing;
  final double minItemWidth;

  /// Horizontal alignment of rows (e.g. centre a lone card in the last row).
  final WrapAlignment alignment;

  /// Width of one item for [maxWidth] and [columnCount], accounting for gaps.
  @visibleForTesting
  static double itemWidth(double maxWidth, int columnCount, double spacing) {
    final cols = columnCount < 1 ? 1 : columnCount;
    final w = (maxWidth - spacing * (cols - 1)) / cols;
    // Floor to avoid sub-pixel rounding pushing the last item to a new row.
    return w.floorToDouble().clamp(0, maxWidth);
  }

  /// Largest column count ≤ [wanted] whose items are ≥ [minItemWidth].
  @visibleForTesting
  static int fitColumns(
    double maxWidth,
    int wanted,
    double spacing,
    double minItemWidth,
  ) {
    var cols = wanted < 1 ? 1 : wanted;
    while (cols > 1 && itemWidth(maxWidth, cols, spacing) < minItemWidth) {
      cols--;
    }
    return cols;
  }

  @override
  Widget build(BuildContext context) {
    final wanted = columns.resolve(context.breakpoint);
    final gap = AppSpacing.gridGap.resolve(context.breakpoint);
    final spacing = this.spacing ?? gap;
    final runSpacing = this.runSpacing ?? gap;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = fitColumns(
          constraints.maxWidth,
          wanted,
          spacing,
          minItemWidth,
        );
        final width = itemWidth(constraints.maxWidth, cols, spacing);
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          alignment: alignment,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Column-count presets shared across features, so similar content uses
/// the same grid everywhere. Keys are viewport breakpoints.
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
