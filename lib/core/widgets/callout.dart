import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Tinted notice panel with rounded corners and a slim accent bar on the
/// leading edge (placeholder / demo / draft / status notices).
///
/// Flutter cannot round a box whose border is only on one side, so the
/// accent bar is painted inside the clipped panel instead.
class Callout extends StatelessWidget {
  const Callout({
    super.key,
    required this.child,
    this.accent = AppColors.accent,
    this.background = AppColors.noticeBg,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.radius = AppSpacing.radiusSm,
    this.barWidth = 3,
  });

  final Widget child;
  final Color accent;
  final Color background;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double barWidth;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      child: ColoredBox(
        color: background,
        child: Stack(
          children: [
            Padding(
              padding: padding.add(EdgeInsetsDirectional.only(start: barWidth)),
              child: child,
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: barWidth,
              child: ColoredBox(color: accent),
            ),
          ],
        ),
      ),
    );
  }
}
