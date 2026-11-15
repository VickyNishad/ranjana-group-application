import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_effects.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/site_images.dart';
import '../responsive/responsive.dart';
import 'site_image_view.dart';

/// A call-to-action button on a slide.
class SlideAction {
  const SlideAction(this.label, this.path);
  final String label;
  final String path;
}

/// One carousel slide (content supplied from a feature content file).
class HeroSlide {
  const HeroSlide({
    required this.headline,
    required this.body,
    required this.image,
    required this.primary,
    this.secondary,
    this.highlight,
  });

  final String headline;

  /// Part of [headline] shown in the accent colour (styling only).
  final String? highlight;
  final String body;
  final SiteImage image;
  final SlideAction primary;
  final SlideAction? secondary;
}

/// Full-width hero carousel.
///
/// * Edge-to-edge background photo with a navy overlay for readable text.
/// * Stable height: every slide is laid out in one [Stack], so the
///   carousel is always as tall as its tallest slide (never shifts while
///   rotating) and at least [minHeights] for the current breakpoint.
/// * Auto-advances every [interval]; pauses on hover, keyboard focus or via
///   the pause button (WCAG 2.2.2); manual navigation restarts the
///   countdown. No auto-advance when the user prefers reduced motion.
/// * Controls: previous/next, pagination dots, swipe, ←/→ keys.
/// * Only the visible slide is focusable, tappable and announced.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.slides,
    this.interval = const Duration(seconds: 6),
    this.transition = const Duration(milliseconds: 700),
    this.semanticLabel = 'Highlights',
    this.topInset = 0,
    this.ambientMotion = false,
  });

  /// Space reserved at the top for a header floating over the hero.
  final double topInset;

  /// Slow zoom on the active photo (never with reduced motion).
  final bool ambientMotion;

  final List<HeroSlide> slides;
  final Duration interval;
  final Duration transition;
  final String semanticLabel;

  /// Share of the viewport height the hero fills: full screen on tablets
  /// and desktops, nearly full on phones (a hint of the next section shows).
  static const viewportFraction = ResponsiveValue<double>(
    xs: 0.92,
    mobile: 0.92,
    tablet: 1,
  );

  /// Upper bound for very tall viewports. Content may always make the hero
  /// taller (large text, landscape phones) — it is never clipped.
  static const double maxHeight = 1600;

  /// Target height for a viewport of [screenHeight] at breakpoint [bp].
  static double targetHeight(Breakpoint bp, double screenHeight) =>
      (screenHeight * viewportFraction.resolve(bp)).clamp(0.0, maxHeight);

  @override
  State<HeroCarousel> createState() => HeroCarouselState();
}

@visibleForTesting
class HeroCarouselState extends State<HeroCarousel> {
  int _index = 0;
  Timer? _timer;
  bool _pausedByUser = false;
  bool _hovered = false;
  bool _focused = false;
  bool _reduceMotion = false;

  int get index => _index;
  bool get isPausedByUser => _pausedByUser;

  /// Whether slides are currently advancing automatically.
  bool get isAutoplaying => _timer?.isActive ?? false;

  int get _count => widget.slides.length;

  bool get _shouldAutoplay =>
      _count > 1 && !_reduceMotion && !_pausedByUser && !_hovered && !_focused;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncTimer();
  }

  @override
  void didUpdateWidget(HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= _count) _index = 0;
    if (oldWidget.interval != widget.interval) _syncTimer(restart: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer({bool restart = false}) {
    if (!_shouldAutoplay) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (restart || _timer == null || !_timer!.isActive) {
      _timer?.cancel();
      _timer = Timer.periodic(widget.interval, (_) => _goTo(_index + 1));
    }
  }

  void _goTo(int target, {bool manual = false}) {
    if (_count == 0) return;
    setState(() => _index = target % _count);
    if (manual) _syncTimer(restart: true);
  }

  void next() => _goTo(_index + 1, manual: true);
  void previous() => _goTo(_index - 1 + _count, manual: true);

  void togglePause() {
    setState(() => _pausedByUser = !_pausedByUser);
    _syncTimer(restart: true);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      next();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      previous();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final bp = context.breakpoint;
    final screenH = MediaQuery.sizeOf(context).height;
    final minH = HeroCarousel.targetHeight(bp, screenH);
    final vPad = AppSpacing.sectionVertical.resolve(bp) * 0.6;
    final fade = _reduceMotion ? Duration.zero : widget.transition;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: '${widget.semanticLabel} carousel',
      child: Focus(
        onKeyEvent: _onKey,
        onFocusChange: (f) {
          _focused = f;
          _syncTimer(restart: !f);
        },
        child: MouseRegion(
          onEnter: (_) {
            _hovered = true;
            _syncTimer();
          },
          onExit: (_) {
            _hovered = false;
            _syncTimer(restart: true);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -200) next();
              if (v > 200) previous();
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minH),
              child: Stack(
                children: [
                  // Backgrounds: cross-fade, fill the carousel.
                  for (var i = 0; i < _count; i++)
                    Positioned.fill(
                      child: ExcludeSemantics(
                        excluding: i != _index,
                        child: AnimatedOpacity(
                          opacity: i == _index ? 1 : 0,
                          duration: fade,
                          curve: Curves.easeInOut,
                          // Own node: keeps the alt text separate from the
                          // carousel's gesture/focus semantics.
                          child: Semantics(
                            container: true,
                            child: _Background(
                              slide: widget.slides[i],
                              zoom:
                                  i == _index &&
                                  widget.ambientMotion &&
                                  !_reduceMotion,
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Content: all slides in normal flow → stable height;
                  // vertically centred below the floating header.
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minH),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: widget.topInset + vPad,
                        bottom: vPad + 72,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ContentContainer(
                          child: Stack(
                            children: [
                              for (var i = 0; i < _count; i++)
                                _SlideContent(
                                  key: Key('hero-slide-$i'),
                                  slide: widget.slides[i],
                                  active: i == _index,
                                  position: i + 1,
                                  count: _count,
                                  duration: fade,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Controls pinned to the bottom.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: AppSpacing.lg,
                    child: ContentContainer(
                      child: _Controls(
                        count: _count,
                        index: _index,
                        paused: _pausedByUser,
                        autoplayAvailable: !_reduceMotion && _count > 1,
                        onPrevious: previous,
                        onNext: next,
                        onSelect: (i) => _goTo(i, manual: true),
                        onTogglePause: togglePause,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Background extends StatelessWidget {
  const _Background({required this.slide, required this.zoom});

  static const _tagAt = Alignment(1, -0.78);

  final HeroSlide slide;

  /// Slow "Ken Burns" zoom while this slide is shown.
  final bool zoom;

  @override
  Widget build(BuildContext context) {
    final wide = context.breakpoint.isDesktop;
    final image = SiteImageView.fill(
      semanticLabel: slide.image.alt,
      image: slide.image,
      // Just below a floating header, clear of the controls.
      sampleTagAlignment: _tagAt,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: zoom
              ? TweenAnimationBuilder<double>(
                  key: const ValueKey('hero-zoom'),
                  tween: Tween(begin: 1, end: AppMotion.heroZoomScale),
                  duration: AppMotion.heroInterval,
                  curve: Curves.linear,
                  // Zoom anchored at the SAMPLE IMAGE tag so it never drifts
                  // off-screen.
                  builder: (_, s, child) => Transform.scale(
                    scale: s,
                    alignment: _tagAt,
                    child: child,
                  ),
                  child: image,
                )
              : image,
        ),
        // Readability overlay: strong on the text side, lighter elsewhere.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: wide
                ? AppEffects.heroOverlayWide
                : AppEffects.heroOverlayNarrow,
          ),
        ),
      ],
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({
    super.key,
    required this.slide,
    required this.active,
    required this.position,
    required this.count,
    required this.duration,
  });

  final HeroSlide slide;
  final bool active;
  final int position;
  final int count;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Full-width buttons only on narrow phones; wider screens keep natural
    // button widths.
    final mobile = MediaQuery.sizeOf(context).width < 480;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 56, height: 3, color: AppColors.accent),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            container: true,
            header: true,
            child: Text.rich(
              _headlineSpan(slide),
              style: text.displayLarge?.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            slide.body,
            style: text.bodyLarge?.copyWith(
              color: AppColors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              _ActionButton(action: slide.primary, primary: true, full: mobile),
              if (slide.secondary != null)
                _ActionButton(
                  action: slide.secondary!,
                  primary: false,
                  full: mobile,
                ),
            ],
          ),
        ],
      ),
    );

    return IgnorePointer(
      ignoring: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Slide $position of $count',
            child: AnimatedOpacity(
              opacity: active ? 1 : 0,
              duration: duration,
              child: AnimatedSlide(
                offset: active ? Offset.zero : const Offset(0, 0.04),
                duration: duration,
                curve: Curves.easeOutCubic,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.action,
    required this.primary,
    required this.full,
  });

  final SlideAction action;
  final bool primary;

  /// Full-width on phones (large touch targets, no ragged wrapping).
  final bool full;

  @override
  Widget build(BuildContext context) {
    final button = primary
        ? FilledButton(
            onPressed: () => context.go(action.path),
            child: Text(action.label),
          )
        : OutlinedButton(
            onPressed: () => context.go(action.path),
            // Secondary CTA on dark imagery: transparent, white border.
            style: ButtonStyle(
              foregroundColor: const WidgetStatePropertyAll(AppColors.white),
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) =>
                    s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.pressed)
                    ? AppColors.white.withValues(alpha: 0.12)
                    : Colors.transparent,
              ),
              side: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.focused)
                    ? const BorderSide(color: AppColors.accent, width: 2.5)
                    : const BorderSide(color: AppColors.white, width: 1.5),
              ),
            ),
            child: Text(action.label),
          );
    return full ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.count,
    required this.index,
    required this.paused,
    required this.autoplayAvailable,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
    required this.onTogglePause,
  });

  final int count;
  final int index;
  final bool paused;
  final bool autoplayAvailable;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onSelect;
  final VoidCallback onTogglePause;

  @override
  Widget build(BuildContext context) {
    if (count < 2) return const SizedBox.shrink();
    final compact = context.breakpoint == Breakpoint.xs;
    final iconStyle = IconButton.styleFrom(
      foregroundColor: AppColors.white,
      // Translucent glass (tint only: no blur cost over the moving image).
      backgroundColor: AppEffects.glassNavySoft,
      side: BorderSide(color: AppEffects.glassBorder),
    );

    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: 'Go to slide ${i + 1} of $count',
            excludeSemantics: true,
            child: InkWell(
              key: Key('hero-dot-$i'),
              onTap: () => onSelect(i),
              child: SizedBox(
                // Narrower on phones so the whole control group stays left
                // of the floating button (still ≥ 24 px wide, WCAG 2.5.8).
                width: context.breakpoint.isMobile ? 28 : 36,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: i == index ? 28 : 12,
                    height: 4,
                    color: i == index
                        ? AppColors.accent
                        : AppColors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
        // Grouped on the left: the bottom-right corner is reserved for the
        // floating WhatsApp button, which must never cover these controls.
        const SizedBox(width: AppSpacing.md),
        if (autoplayAvailable) ...[
          IconButton(
            key: const Key('hero-pause'),
            tooltip: paused ? 'Play slideshow' : 'Pause slideshow',
            onPressed: onTogglePause,
            style: iconStyle,
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        // Smallest phones: prev/next are dropped (the dots are labelled
        // slide buttons and swipe works) so nothing sits under the floating
        // button. Pause always stays (WCAG 2.2.2).
        if (!compact) ...[
          IconButton(
            key: const Key('hero-prev'),
            tooltip: 'Previous slide',
            onPressed: onPrevious,
            style: iconStyle,
            icon: const Icon(Icons.chevron_left),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            key: const Key('hero-next'),
            tooltip: 'Next slide',
            onPressed: onNext,
            style: iconStyle,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ],
    );
  }
}

/// Headline with the optional highlight phrase in the accent colour.
TextSpan _headlineSpan(HeroSlide slide) {
  final h = slide.highlight;
  final i = h == null ? -1 : slide.headline.indexOf(h);
  if (h == null || i < 0) return TextSpan(text: slide.headline);
  return TextSpan(
    children: [
      if (i > 0) TextSpan(text: slide.headline.substring(0, i)),
      TextSpan(
        text: h,
        style: const TextStyle(color: AppColors.accent),
      ),
      if (i + h.length < slide.headline.length)
        TextSpan(text: slide.headline.substring(i + h.length)),
    ],
  );
}
