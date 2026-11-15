import 'package:flutter/material.dart';

import '../../app/theme/app_effects.dart';

/// Gently zooms [child] (usually an image) while [active] or while the
/// pointer hovers it. Clipped, so the zoom never spills over neighbours.
/// No zoom when the user prefers reduced motion.
class HoverZoom extends StatefulWidget {
  const HoverZoom({super.key, required this.child, this.active});

  final Widget child;

  /// Drive the zoom from a parent (e.g. a hovered card). When null the
  /// widget tracks hover itself.
  final bool? active;

  @override
  State<HoverZoom> createState() => _HoverZoomState();
}

class _HoverZoomState extends State<HoverZoom> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.active ?? _hovered;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final zoomed = ClipRect(
      child: AnimatedScale(
        scale: on && !reduce ? AppEffects.hoverZoomScale : 1,
        duration: reduce ? Duration.zero : AppEffects.reveal,
        curve: Curves.easeOutCubic,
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
