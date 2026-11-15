import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../app/theme/app_effects.dart';

/// Frosted-glass panel: backdrop blur + translucent tint + hairline edge.
///
/// PERFORMANCE: backdrop blur is expensive on the web renderer. Use only on
/// small, fixed surfaces (header, drawer, hero controls) — never per item
/// inside scrolling lists. Set [blur] to false for a tint-only version.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.tint,
    this.blur = true,
    this.borderRadius = BorderRadius.zero,
    this.border,
  });

  final Widget child;

  /// Defaults to [AppEffects.glassNavy].
  final Color? tint;
  final bool blur;
  final BorderRadius borderRadius;

  /// Defaults to a hairline [AppEffects.glassBorder] edge.
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        color: tint ?? AppEffects.glassNavy,
        borderRadius: borderRadius,
        border: border ?? Border.all(color: AppEffects.glassBorder),
      ),
      child: child,
    );
    if (!blur) return panel;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppEffects.glassBlur,
          sigmaY: AppEffects.glassBlur,
        ),
        child: panel,
      ),
    );
  }
}
