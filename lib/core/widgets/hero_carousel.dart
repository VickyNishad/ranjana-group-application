import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_buttons.dart';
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

/// Full-width cinematic hero slider.
///
/// * Backgrounds cross-fade ([AppMotion.hero]); only the outgoing and the
///   incoming photo are mounted, and the next photo is preloaded while the
///   current one is shown.
/// * Text is sequenced: the outgoing text fades out first, then the accent
///   line, headline, paragraph and buttons rise in one after another — two
///   headlines are never visible at the same time.
/// * Stable height: all slide texts share one [Stack], so the hero never
///   changes height while rotating, and is at least [targetHeight].
/// * Auto-advances every [interval]; pauses on hover, keyboard focus or via
///   the pause button (WCAG 2.2.2); manual navigation restarts the
///   countdown. No auto-advance and no motion with reduced motion.
/// * Controls: progress segments (one per slide, clickable), counter,
///   pause, previous/next (tablet and up), swipe, ←/→ keys.
/// * Only the visible slide is focusable, tappable and announced.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.slides,
    this.interval = AppMotion.heroInterval,
    this.transition = AppMotion.hero,
    this.semanticLabel = 'Highlights',
    this.topInset = 0,
    this.ambientMotion = false,
  });

  /// Space reserved at the top for a header floating over the hero.
  final double topInset;

  /// Continuous motion: slow photo zoom and the filling progress bar
  /// (never with reduced motion).
  final bool ambientMotion;

  final List<HeroSlide> slides;
  final Duration interval;
  final Duration transition;
  final String semanticLabel;

  /// Share of the viewport height the hero fills: full screen on tablets
  /// and desktops, 85 % on phones (a hint of the next section shows).
  static const viewportFraction = ResponsiveValue<double>(
    xs: 0.85,
    mobile: 0.85,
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
class HeroCarouselState extends State<HeroCarousel>
    with TickerProviderStateMixin {
  int _index = 0;

  /// Slide fading out underneath the incoming one (null when idle).
  int? _previous;

  Timer? _timer;
  bool _pausedByUser = false;
  bool _hovered = false;
  bool _focused = false;
  bool _reduceMotion = false;

  /// Incoming background opacity (0 → 1).
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: widget.transition,
    value: 1,
  )..addStatusListener(_onFadeStatus);

  /// Progress of the current slide's countdown (ambient motion only).
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.interval,
  );

  int get index => _index;
  bool get isPausedByUser => _pausedByUser;

  /// Whether slides are currently advancing automatically.
  bool get isAutoplaying => _timer?.isActive ?? false;

  int get _count => widget.slides.length;

  bool get _shouldAutoplay =>
      _count > 1 && !_reduceMotion && !_pausedByUser && !_hovered && !_focused;

  bool get _animateProgress => widget.ambientMotion && !_reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncTimer();
    _precacheNext();
  }

  @override
  void didUpdateWidget(HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= _count) _index = 0;
    _fade.duration = widget.transition;
    _progress.duration = widget.interval;
    if (oldWidget.interval != widget.interval ||
        oldWidget.ambientMotion != widget.ambientMotion) {
      _syncTimer(restart: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _onFadeStatus(AnimationStatus s) {
    if (s == AnimationStatus.completed && _previous != null && mounted) {
      setState(() => _previous = null);
    }
  }

  void _syncTimer({bool restart = false}) {
    if (!_shouldAutoplay) {
      _timer?.cancel();
      _timer = null;
      _progress.stop();
      return;
    }
    if (restart || _timer == null || !_timer!.isActive) {
      _timer?.cancel();
      _timer = Timer.periodic(widget.interval, (_) => _goTo(_index + 1));
      _restartProgress();
    } else if (_animateProgress && !_progress.isAnimating) {
      _progress.forward();
    }
  }

  void _restartProgress() {
    if (_animateProgress && _shouldAutoplay) {
      _progress.forward(from: 0);
    } else {
      _progress.value = 0;
    }
  }

  /// Loads the next slide's photo (at the size it will be shown) so the
  /// cross-fade never waits for the network.
  void _precacheNext() {
    if (_count < 2) return;
    final image = widget.slides[(_index + 1) % _count].image;
    final physicalWidth =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    final src = image.assetFor(physicalWidth);
    final provider = src.startsWith('http')
        ? NetworkImage(src) as ImageProvider
        : AssetImage(src);
    unawaited(precacheImage(provider, context, onError: (_, _) {}));
  }

  void _goTo(int target, {bool manual = false}) {
    if (_count == 0) return;
    final next = target % _count;
    if (next == _index) return;
    setState(() {
      _previous = _index;
      _index = next;
    });
    _fade.forward(from: _reduceMotion ? 1 : 0);
    if (manual) {
      _syncTimer(restart: true);
    } else {
      _restartProgress();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _precacheNext();
    });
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

  late final Animation<double> _fadeIn = CurvedAnimation(
    parent: _fade,
    curve: AppMotion.crossFade,
  );

  /// Same widget structure for incoming and outgoing photos, so a slide's
  /// element (and its running zoom) survives the hand-over.
  Widget _background(int i, Animation<double> opacity) {
    final zoom =
        widget.ambientMotion &&
        !_reduceMotion &&
        (i == _index || i == _previous);
    return Positioned.fill(
      key: ValueKey('hero-bg-$i'),
      child: FadeTransition(
        opacity: opacity,
        child: ExcludeSemantics(
          excluding: i != _index,
          // Own node: keeps the alt text separate from the carousel's
          // gesture/focus semantics.
          child: Semantics(
            container: true,
            child: _Background(
              slide: widget.slides[i],
              zoom: zoom,
              zoomDuration: widget.interval + widget.transition,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final bp = context.breakpoint;
    final screenH = MediaQuery.sizeOf(context).height;
    final minH = HeroCarousel.targetHeight(bp, screenH);
    final vPad = AppSpacing.sectionVertical.resolve(bp) * 0.6;
    final outgoing = _previous;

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
                  // Backgrounds: the outgoing photo stays fully visible
                  // while the incoming one fades in on top of it (no dip
                  // to dark between slides).
                  if (outgoing != null)
                    _background(outgoing, kAlwaysCompleteAnimation),
                  _background(_index, _fadeIn),
                  // Content: all slides in normal flow → stable height;
                  // vertically centred below the floating header.
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minH),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: widget.topInset + vPad,
                        bottom: vPad + 64,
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
                                  reduceMotion: _reduceMotion,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Controls pinned to the bottom-left (the bottom-right
                  // corner is reserved for the floating WhatsApp button).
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
                        progress: _progress,
                        animateProgress: _animateProgress,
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
  const _Background({
    required this.slide,
    required this.zoom,
    required this.zoomDuration,
  });

  static const _tagAt = Alignment(1, -0.78);

  final HeroSlide slide;

  /// Slow, subtle zoom (1.00 → 1.04) while this slide is shown.
  final bool zoom;
  final Duration zoomDuration;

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
                  duration: zoomDuration,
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

/// One slide's text. Enters in sequence (accent line, headline, paragraph,
/// buttons) after the outgoing text has faded out.
class _SlideContent extends StatefulWidget {
  const _SlideContent({
    super.key,
    required this.slide,
    required this.active,
    required this.position,
    required this.count,
    required this.reduceMotion,
  });

  final HeroSlide slide;
  final bool active;
  final int position;
  final int count;
  final bool reduceMotion;

  @override
  State<_SlideContent> createState() => _SlideContentState();
}

class _SlideContentState extends State<_SlideContent>
    with SingleTickerProviderStateMixin {
  static const _parts = 4;

  /// Wait for the outgoing text, then stagger the parts in.
  static final _total =
      AppMotion.heroTextOut +
      AppMotion.stagger * (_parts - 1) +
      AppMotion.reveal;

  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: _total,
    value: widget.active ? (widget.reduceMotion ? 1 : 0) : 0,
  );

  late final List<Animation<double>> _steps = [
    for (var k = 0; k < _parts; k++)
      CurvedAnimation(
        parent: _enter,
        curve: Interval(
          _ms(AppMotion.heroTextOut + AppMotion.stagger * k) / _ms(_total),
          _ms(
                AppMotion.heroTextOut +
                    AppMotion.stagger * k +
                    AppMotion.reveal,
              ) /
              _ms(_total),
          curve: AppMotion.standard,
        ),
      ),
  ];

  static double _ms(Duration d) => d.inMicroseconds / 1000;

  @override
  void initState() {
    super.initState();
    if (widget.active && !widget.reduceMotion) _enter.forward();
  }

  @override
  void didUpdateWidget(_SlideContent old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      if (widget.reduceMotion) {
        _enter.value = 1;
      } else {
        _enter.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Widget _step(int k, Widget child) {
    final a = _steps[k];
    return AnimatedBuilder(
      animation: a,
      builder: (_, c) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, (1 - a.value) * AppMotion.heroTextOffset),
          child: c,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final tabletUp = !context.breakpoint.isMobile;
    // Full-width stacked buttons only on the narrowest phones.
    final stacked = width < 360;
    final slide = widget.slide;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _step(0, Container(width: 40, height: 3, color: AppColors.accent)),
          const SizedBox(height: AppSpacing.lg),
          _step(
            1,
            Semantics(
              container: true,
              header: true,
              child: Text.rich(
                _headlineSpan(slide),
                style: text.displayLarge?.copyWith(color: AppColors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _step(
            2,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                slide.body,
                style: text.bodyLarge?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.88),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _step(
            3,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _ActionButton(
                  action: slide.primary,
                  primary: true,
                  large: tabletUp,
                  full: stacked,
                ),
                if (slide.secondary != null)
                  _ActionButton(
                    action: slide.secondary!,
                    primary: false,
                    large: tabletUp,
                    full: stacked,
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return IgnorePointer(
      ignoring: !widget.active,
      child: ExcludeFocus(
        excluding: !widget.active,
        child: ExcludeSemantics(
          excluding: !widget.active,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Slide ${widget.position} of ${widget.count}',
            // Outgoing text fades out quickly before the next one enters.
            child: AnimatedOpacity(
              opacity: widget.active ? 1 : 0,
              duration: widget.active || widget.reduceMotion
                  ? Duration.zero
                  : AppMotion.heroTextOut,
              curve: AppMotion.exit,
              child: content,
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
    required this.large,
    required this.full,
  });

  final SlideAction action;
  final bool primary;

  /// 48 px on tablet and up; 44 px (theme default) on phones.
  final bool large;

  /// Full-width on the narrowest phones (no ragged wrapping).
  final bool full;

  /// Secondary CTA on dark imagery: transparent, thin white border.
  static final _onImage = ButtonStyle(
    foregroundColor: const WidgetStatePropertyAll(AppColors.white),
    backgroundColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
          ? AppColors.white.withValues(alpha: 0.10)
          : Colors.transparent,
    ),
    side: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.focused)
          ? const BorderSide(color: AppColors.accent, width: 2)
          : BorderSide(color: AppColors.white.withValues(alpha: 0.7)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final size = large ? AppButtons.large : AppButtons.medium;
    final button = primary
        ? FilledButton(
            onPressed: () => context.go(action.path),
            style: size,
            child: Text(action.label),
          )
        : OutlinedButton(
            onPressed: () => context.go(action.path),
            style: size.merge(_onImage),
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
    required this.progress,
    required this.animateProgress,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
    required this.onTogglePause,
  });

  final int count;
  final int index;
  final bool paused;
  final bool autoplayAvailable;
  final Animation<double> progress;
  final bool animateProgress;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onSelect;
  final VoidCallback onTogglePause;

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    if (count < 2) return const SizedBox.shrink();
    final bp = context.breakpoint;
    final phone = bp.isMobile;
    final text = Theme.of(context).textTheme;

    final iconStyle = IconButton.styleFrom(
      foregroundColor: AppColors.white,
      backgroundColor: Colors.transparent,
      hoverColor: AppColors.white.withValues(alpha: 0.10),
      minimumSize: const Size(40, 40),
      iconSize: 20,
      side: BorderSide(color: AppColors.white.withValues(alpha: 0.3)),
    );

    return Row(
      children: [
        // Counter: "01 / 03" (dropped on the smallest phones for room).
        if (bp != Breakpoint.xs) ...[
          ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _two(index + 1),
                    style: const TextStyle(color: AppColors.white),
                  ),
                  TextSpan(text: ' / ${_two(count)}'),
                ],
              ),
              key: const Key('hero-counter'),
              style: text.labelMedium?.copyWith(
                color: AppColors.white.withValues(alpha: 0.6),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        // Progress segments, one per slide (also slide buttons).
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: 'Go to slide ${i + 1} of $count',
            excludeSemantics: true,
            child: InkWell(
              key: Key('hero-dot-$i'),
              onTap: () => onSelect(i),
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              child: SizedBox(
                // ≥ 24 px wide hit area (WCAG 2.5.8), 44 px tall.
                width: phone ? 32 : 48,
                height: 44,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Center(
                    child: _Segment(
                      fill: i == index
                          ? (animateProgress ? progress : null)
                          : null,
                      full: i == index,
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: AppSpacing.sm),
        if (autoplayAvailable) ...[
          IconButton(
            key: const Key('hero-pause'),
            tooltip: paused ? 'Play slideshow' : 'Pause slideshow',
            onPressed: onTogglePause,
            style: iconStyle.copyWith(
              minimumSize: const WidgetStatePropertyAll(Size(36, 36)),
              iconSize: const WidgetStatePropertyAll(18),
            ),
            icon: Icon(paused ? Icons.play_arrow : Icons.pause),
          ),
        ],
        // Phones: no arrows (swipe and the labelled segments navigate).
        if (!phone) ...[
          const SizedBox(width: AppSpacing.sm),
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

/// 2 px progress track. The active segment fills over the slide's
/// duration (when [fill] is given) or is shown full.
class _Segment extends StatelessWidget {
  const _Segment({required this.fill, required this.full});

  final Animation<double>? fill;
  final bool full;

  @override
  Widget build(BuildContext context) {
    Widget bar(double f) => ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(1)),
      child: SizedBox(
        height: 2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: AppColors.white.withValues(alpha: 0.3)),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: f,
              child: const ColoredBox(color: AppColors.accent),
            ),
          ],
        ),
      ),
    );

    final f = fill;
    if (f == null) return bar(full ? 1 : 0);
    return AnimatedBuilder(animation: f, builder: (_, _) => bar(f.value));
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
