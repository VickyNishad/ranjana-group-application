import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Whether marquees move on their own. Overridden to `false` by the test
/// harness so `pumpAndSettle` can settle; marquee tests turn it back on.
final marqueeAutoplayProvider = Provider<bool>((ref) => true);

/// News-ticker style strip: [items] move continuously right-to-left in a
/// seamless infinite loop.
///
/// * Loop: the item set is repeated; when one full set has scrolled past,
///   the offset is moved back by exactly one set width — the content at
///   that point is identical, so there is no jump, gap or flicker.
/// * Pauses while hovered (desktop), while keyboard focus is inside, while
///   touched/dragged (mobile; the strip can be swiped by hand), and via the
///   visible pause button (WCAG 2.2.2). Speed eases in and out.
/// * Reduced motion (or autoplay off): a still, swipeable row with
///   previous/next buttons and a single copy of the items.
/// * All items share the tallest item's height.
class AutoScrollMarquee extends ConsumerStatefulWidget {
  const AutoScrollMarquee({
    super.key,
    required this.items,
    required this.itemWidth,
    this.spacing = AppSpacing.lg,
    this.speed = 40,
    this.semanticLabel,
  });

  final List<Widget> items;
  final double itemWidth;
  final double spacing;

  /// Pixels per second at full speed.
  final double speed;
  final String? semanticLabel;

  @override
  ConsumerState<AutoScrollMarquee> createState() => AutoScrollMarqueeState();
}

class AutoScrollMarqueeState extends ConsumerState<AutoScrollMarquee>
    with SingleTickerProviderStateMixin {
  static const _resumeAfterTouch = Duration(milliseconds: 1500);
  static const _easeSeconds = 0.35;

  final _controller = ScrollController();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _velocity = 0;

  bool _hovered = false;
  bool _focused = false;
  bool _touching = false;
  bool _userPaused = false;
  bool _touchCooldown = false;
  bool _isAnimated = false;
  Timer? _resumeTimer;

  /// Width of one complete set of items (item + gap each).
  double get setWidth =>
      widget.items.length * (widget.itemWidth + widget.spacing);

  bool get isPaused =>
      _hovered || _focused || _touching || _userPaused || _touchCooldown;

  /// Whether the strip currently animates (for tests).
  bool get isAnimating => _ticker.isActive;

  /// Current scroll offset (for tests).
  double get offset => _controller.hasClients ? _controller.offset : 0;

  bool _animated(BuildContext context) =>
      ref.watch(marqueeAutoplayProvider) &&
      !MediaQuery.disableAnimationsOf(context) &&
      widget.items.length > 1;

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!_controller.hasClients || dt <= 0) return;
    final target = isPaused ? 0.0 : widget.speed;
    // Exponential ease towards the target speed (smooth pause/resume).
    final k = 1 - math.exp(-dt / _easeSeconds);
    _velocity += (target - _velocity) * k;
    if (_velocity.abs() < 0.5 && target == 0) _velocity = 0;
    if (_velocity == 0 || _touching) return;
    _controller.jumpTo(_wrap(_controller.offset + _velocity * dt));
  }

  /// Keeps the offset within [setWidth, 2 × setWidth): the middle copy, so
  /// the user can also swipe backwards without reaching an edge.
  double _wrap(double o) {
    final w = setWidth;
    if (w <= 0) return o;
    while (o >= 2 * w) {
      o -= w;
    }
    while (o < w) {
      o += w;
    }
    return o;
  }

  void _syncTicker(bool animated) {
    if (animated && !_ticker.isActive) {
      _last = Duration.zero;
      _velocity = 0;
      _ticker.start();
    } else if (!animated && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _togglePause() => setState(() => _userPaused = !_userPaused);

  void _step(int direction) {
    if (!_controller.hasClients) return;
    final p = _controller.position;
    final target = (p.pixels + direction * (widget.itemWidth + widget.spacing))
        .clamp(p.minScrollExtent, p.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final animated = _isAnimated = _animated(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncTicker(animated);
      if (animated && _controller.hasClients && _controller.offset < setWidth) {
        _controller.jumpTo(_wrap(_controller.offset));
      }
    });

    final copies = animated
        ? math.max(3, (MediaQuery.sizeOf(context).width / setWidth).ceil() + 2)
        : 1;

    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var copy = 0; copy < copies; copy++)
            for (var i = 0; i < widget.items.length; i++)
              _slot(
                // Only the first copy is reachable by screen readers and
                // keyboard; the repeats are purely visual.
                copy == 0
                    ? widget.items[i]
                    : ExcludeFocus(
                        child: ExcludeSemantics(child: widget.items[i]),
                      ),
                key: ValueKey('marquee-$copy-$i'),
                last: !animated && i == widget.items.length - 1,
              ),
        ],
      ),
    );

    final strip = Listener(
      onPointerDown: (e) {
        if (e.kind != PointerDeviceKind.mouse) {
          setState(() => _touching = true);
        }
      },
      onPointerUp: (_) => _endTouch(),
      onPointerCancel: (_) => _endTouch(),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (f) => setState(() => _focused = f),
          child: SingleChildScrollView(
            key: const Key('marquee-scroll'),
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: row,
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          animated ? _EdgeFade(child: strip) : strip,
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: animated
                ? [
                    _ControlButton(
                      key: const Key('marquee-pause'),
                      icon: _userPaused ? Icons.play_arrow : Icons.pause,
                      tooltip: _userPaused
                          ? 'Resume scrolling'
                          : 'Pause scrolling',
                      onPressed: _togglePause,
                    ),
                  ]
                : [
                    _ControlButton(
                      key: const Key('marquee-prev'),
                      icon: Icons.chevron_left,
                      tooltip: 'Previous',
                      onPressed: () => _step(-1),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _ControlButton(
                      key: const Key('marquee-next'),
                      icon: Icons.chevron_right,
                      tooltip: 'Next',
                      onPressed: () => _step(1),
                    ),
                  ],
          ),
        ],
      ),
    );
  }

  void _endTouch() {
    if (!_touching) return;
    setState(() {
      _touching = false;
      _touchCooldown = true;
    });
    // Re-normalise once any fling has settled.
    _resumeTimer?.cancel();
    _resumeTimer = Timer(_resumeAfterTouch, () {
      if (!mounted || !_controller.hasClients || _touching) return;
      if (_isAnimated) _controller.jumpTo(_wrap(_controller.offset));
      setState(() => _touchCooldown = false);
    });
  }

  Widget _slot(Widget child, {required Key key, required bool last}) => Padding(
    key: key,
    padding: EdgeInsets.only(right: last ? 0 : widget.spacing),
    child: SizedBox(width: widget.itemWidth, child: child),
  );
}

/// Soft fade at both edges so cards glide in and out.
class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        colors: [
          Color(0x00000000),
          Color(0xFF000000),
          Color(0xFF000000),
          Color(0x00000000),
        ],
        stops: [0, 0.04, 0.96, 1],
      ).createShader(rect),
      child: child,
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        shape: const RoundedRectangleBorder(),
        minimumSize: const Size(44, 44),
      ),
    );
  }
}
