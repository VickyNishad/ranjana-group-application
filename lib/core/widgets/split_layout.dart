import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';

/// Two-column layout that stacks vertically below [sideBySideFrom]
/// (viewport breakpoint).
///
/// When stacked, [start] is shown first unless [endFirstWhenStacked] is set
/// (e.g. show an image before its text on phones).
class SplitLayout extends StatelessWidget {
  const SplitLayout({
    super.key,
    required this.start,
    required this.end,
    this.startFlex = 1,
    this.endFlex = 1,
    this.gap,
    this.sideBySideFrom = Breakpoint.laptop,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.endFirstWhenStacked = false,
  });

  final Widget start;
  final Widget end;
  final int startFlex;
  final int endFlex;

  /// Gap between columns/rows. Defaults to xxl (side by side) / xl (stacked).
  final double? gap;
  final Breakpoint sideBySideFrom;
  final CrossAxisAlignment crossAxisAlignment;
  final bool endFirstWhenStacked;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final bp = context.breakpoint;
        if (bp >= sideBySideFrom) {
          return Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              Expanded(flex: startFlex, child: start),
              SizedBox(width: gap ?? AppSpacing.xxl),
              Expanded(flex: endFlex, child: end),
            ],
          );
        }
        final first = endFirstWhenStacked ? end : start;
        final second = endFirstWhenStacked ? start : end;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            SizedBox(height: gap ?? AppSpacing.xl),
            second,
          ],
        );
      },
    );
  }
}
