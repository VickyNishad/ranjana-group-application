import 'package:flutter/material.dart';

import '../../app/theme/app_motion.dart';

/// Gently zooms [child] (usually an image) while [active] or while the
/// pointer hovers it. Clipped, so the zoom never spills over neighbours.
/// No zoom when the user prefers reduced motion.
///
/// With [imageOnly], the zoom is handed down through a [HoverZoomScope]
/// and a descendant `SiteImageView` zooms only its photo, so overlays such
/// as the SAMPLE IMAGE tag stay fixed and are never clipped.
class HoverZoom extends StatefulWidget {
  const HoverZoom({
    super.key,
    required this.child,
    this.active,
    this.imageOnly = false,
  });

  final Widget child;

  /// Drive the zoom from a parent (e.g. a hovered card). When null the
  /// widget tracks hover itself.
  final bool? active;

  /// Zoom only the photo layer of a descendant image view.
  final bool imageOnly;

  @override
  State<HoverZoom> createState() => _HoverZoomState();
}

class _HoverZoomState extends State<HoverZoom> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.active ?? _hovered;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final scale = on && !reduce ? AppMotion.hoverZoomScale : 1.0;
    final duration = reduce ? Duration.zero : AppMotion.reveal;
    final Widget zoomed = widget.imageOnly
        ? HoverZoomScope(scale: scale, duration: duration, child: widget.child)
        : ClipRect(
            child: AnimatedScale(
              scale: scale,
              duration: duration,
              curve: AppMotion.standard,
              child: widget.child,
            ),
          );
    if (widget.active != null) return zoomed;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: zoomed,
    );
  }
}

/// Zoom state handed to a descendant image (see [HoverZoom.imageOnly]).
class HoverZoomScope extends InheritedWidget {
  const HoverZoomScope({
    super.key,
    required this.scale,
    required this.duration,
    required super.child,
  });

  final double scale;
  final Duration duration;

  static HoverZoomScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HoverZoomScope>();

  /// Applies the inherited zoom (if any) to [child].
  static Widget apply(BuildContext context, Widget child) {
    final zoom = maybeOf(context);
    if (zoom == null) return child;
    return ClipRect(
      child: AnimatedScale(
        scale: zoom.scale,
        duration: zoom.duration,
        curve: AppMotion.standard,
        child: child,
      ),
    );
  }

  @override
  bool updateShouldNotify(HoverZoomScope old) =>
      scale != old.scale || duration != old.duration;
}
