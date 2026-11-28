import 'dart:async';
import 'dart:math' as math;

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
  const SlideAction(this.label, this.path, {this.icon});
  final String label;
  final String path;

  /// Optional icon (trailing on the primary button, leading otherwise).
  final IconData? icon;
}

/// A feature badge on a slide.
class SlideFeature {
  const SlideFeature(this.icon, this.label, {this.detail});
  final IconData icon;
  final String label;

  /// Optional one-line description under the label.
  final String? detail;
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
    this.eyebrow,
    this.tagline,
    this.taglineHighlights = const [],
    this.features = const [],
    this.imageFocus = Alignment.center,
    this.showFullImage = false,
    this.light = false,
    this.canvas,
    this.canvasSize,
    this.featuresBeside = false,
    this.mobileImage,
    this.mobileImageAspect,
    this.imageOnly = false,
  });

  /// Finished banner artwork (text is part of the image): shown whole on
  /// every screen size, with no slide text or buttons on top.
  final bool imageOnly;

  /// Optional picture for the phone band (e.g. a crop of designed artwork
  /// that leaves out its empty text boxes), with its width / height.
  final SiteImage? mobileImage;
  final double? mobileImageAspect;

  /// Show [features] as a column of cards on the right (laptop and up),
  /// also on dark slides.
  final bool featuresBeside;

  /// Designed-artwork slide (laptop and up, landscape): [canvas] is a text
  /// layer laid out in the artwork's own pixel space ([canvasSize]); artwork
  /// and text are scaled together so labels stay on their boxes. The
  /// regular headline / body / buttons are used on smaller screens.
  final Widget? canvas;
  final Size? canvasSize;

  /// Whether the designed-artwork layout applies on the current screen.
  bool canvasOn(Size screen) =>
      (imageOnly && canvasSize != null) ||
      canvas != null &&
          canvasSize != null &&
          screen.width >= 1024 &&
          screen.width / screen.height >= 1.3;

  /// Light layout (wide screens): white wash on the left with navy text,
  /// pill buttons and the feature badges stacked on the right.
  final bool light;

  /// Whether this slide uses the full-image band on the current screen.
  bool fullImageOn(Size screen) =>
      showFullImage && screen.width / screen.height < 1.3;

  /// Height of the full-image band: artwork keeps its own proportions,
  /// photos use a fixed banner shape.
  double bandHeight(Size screen) => mobileImageAspect != null
      ? screen.width / mobileImageAspect!
      : canvasSize == null
      ? screen.width / 2.6
      : screen.width * canvasSize!.height / canvasSize!.width;

  /// Whether the light layout applies on the current screen.
  bool lightOn(Size screen) => light && !fullImageOn(screen);

  /// On portrait / narrow screens, show the whole photo as a band at the top
  /// (fit to width) instead of cropping it to fill the hero.
  final bool showFullImage;

  /// Part of the photo kept in view when cropped (e.g. the product group).
  final Alignment imageFocus;

  /// Small lead-in above the headline (e.g. "Introducing").
  final String? eyebrow;

  /// Secondary line under the headline.
  final String? tagline;

  /// Words in [tagline] shown in the accent colour.
  final List<String> taglineHighlights;

  /// Short feature badges shown with the slide.
  final List<SlideFeature> features;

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
    this.showControls = true,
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

  /// Banner carousels (text is part of the artwork) are always full width.
  /// When the window is too short for the whole banner, at most this share
  /// of its height is cropped; beyond that the hero grows taller than the
  /// viewport instead, so no banner text is cut. 14 % keeps every current
  /// banner's text and product boxes (between about 13 % and 94 % of the
  /// height) visible with [bannerFocus].
  static const double bannerMaxCrop = 0.14;

  /// Where a cropped banner is anchored: about 70 % of the crop comes off
  /// the top (sky, ceiling, swoosh) and 30 % off the bottom wave.
  static const Alignment bannerFocus = Alignment(0, 0.4);

  /// Height of a banner hero: header inset plus the visible artwork, which
  /// is the whole banner when it fits, else the space left below the header
  /// but never less than (1 - [bannerMaxCrop]) of the banner.
  static double bannerHeight({
    required double screenWidth,
    required double screenHeight,
    required double topInset,
    required double artRatio,
  }) {
    final art = screenWidth * artRatio;
    final available = screenHeight - topInset;
    final visible = art <= available
        ? art
        : math.max(available, art * (1 - bannerMaxCrop));
    return topInset + visible;
  }

  /// Target height for a viewport of [screenHeight] at breakpoint [bp].
  /// Show the counter, progress bars, pause and arrow buttons.
  final bool showControls;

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

  // Keeps rotating under the mouse and after clicking a control; only the
  // pause button (or the reduced-motion setting) stops it.
  bool get _shouldAutoplay => _count > 1 && !_reduceMotion && !_pausedByUser;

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
              topInset: widget.topInset,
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
    final screenW = MediaQuery.sizeOf(context).width;
    // Laptop and up, landscape: a 16:9 picture area below the header (so
    // 16:9 artwork fills it exactly), as long as it fits on the screen.
    final allImageOnly = widget.slides.every(
      (s) => s.imageOnly && s.canvasSize != null,
    );
    final artRatio = allImageOnly
        ? widget.slides.first.canvasSize!.height /
              widget.slides.first.canvasSize!.width
        : 9 / 16;
    // Banner-image carousel: exactly the artwork's shape below the header
    // on every screen. Otherwise laptop and up get a 16:9 picture area.
    final minH = allImageOnly
        // Full width; fits the viewport below the header with at most a
        // small crop (see bannerHeight).
        ? HeroCarousel.bannerHeight(
            screenWidth: screenW,
            screenHeight: screenH,
            topInset: widget.topInset,
            artRatio: artRatio,
          )
        : bp >= Breakpoint.laptop && screenW / screenH >= 1.3
        ? math.min(screenH, widget.topInset + screenW * 9 / 16)
        : HeroCarousel.targetHeight(bp, screenH);
    final vPad = AppSpacing.sectionVertical.resolve(bp) * 0.6;
    final outgoing = _previous;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: '${widget.semanticLabel} carousel',
      child: Focus(
        onKeyEvent: _onKey,
        child: MouseRegion(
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
                      // Phones: text sits low so the photo subject stays
                      // visible above it.
                      child: Align(
                        alignment: context.breakpoint.isMobile
                            ? Alignment.bottomLeft
                            : Alignment.centerLeft,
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
                  if (widget.showControls)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: AppSpacing.lg,
                      child: ContentContainer(
                        child: _controlsBackdrop(
                          widget.slides[_index].lightOn(
                                MediaQuery.sizeOf(context),
                              ) ||
                              widget.slides[_index].canvasOn(
                                MediaQuery.sizeOf(context),
                              ),
                          _Controls(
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
    required this.topInset,
    required this.slide,
    required this.zoom,
    required this.zoomDuration,
  });

  static const _tagAt = Alignment(1, -0.78);

  final HeroSlide slide;

  /// Height of the floating header over the hero.
  final double topInset;

  /// Slow, subtle zoom (1.00 → 1.04) while this slide is shown.
  final bool zoom;
  final Duration zoomDuration;

  @override
  Widget build(BuildContext context) {
    final wide = context.breakpoint.isDesktop;
    final size = MediaQuery.sizeOf(context);
    // Narrow / portrait viewport: cover-cropping a wide banner would leave
    // only a sliver of it, so show the full photo across the top instead.
    if (slide.canvasOn(size)) {
      final c = slide.canvasSize!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Solid navy strip behind the floating header, so it reads as the
          // header bar rather than empty space above the artwork.
          Container(height: topInset, color: AppColors.primaryDark),
          // Artwork is always shown whole — never cut on any side. Where the
          // screen shape differs from the artwork, the spare space is navy.
          Expanded(
            child: ColoredBox(
              color: AppColors.primaryDark,
              child: FittedBox(
                // Always full width, edge to edge. On short windows the
                // hero height (bannerHeight) limits the crop to
                // bannerMaxCrop, taken mostly off the top (bannerFocus).
                fit: BoxFit.cover,
                alignment: HeroCarousel.bannerFocus,
                child: SizedBox(
                  width: c.width,
                  height: c.height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        // Same variant as _precacheNext: phones get the
                        // smaller file.
                        slide.image.assetFor(
                          MediaQuery.sizeOf(context).width *
                              MediaQuery.devicePixelRatioOf(context),
                        ),
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                        semanticLabel: slide.image.alt,
                      ),
                      ?slide.canvas,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final fullWidth = slide.fullImageOn(size);
    final shown = fullWidth && slide.mobileImage != null
        ? slide.mobileImage!
        : slide.image;
    final image = SiteImageView.fill(
      semanticLabel: shown.alt,
      image: shown,
      // Just below a floating header, clear of the controls.
      sampleTagAlignment: _tagAt,
      imageAlignment: slide.imageFocus,
    );
    if (fullWidth) {
      return ColoredBox(
        color: AppColors.primaryDark,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: topInset),
            // Fixed banner proportion so the band always ends above the
            // slide text, whatever the photo's own aspect ratio.
            child: SizedBox(
              width: double.infinity,
              // Artwork slides keep their own proportions (nothing cut off).
              height: slide.bandHeight(size),
              child: image,
            ),
          ),
        ),
      );
    }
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
            gradient: slide.lightOn(size)
                ? AppEffects.carouselLightWide
                : wide
                ? AppEffects.carouselScrimWide
                : AppEffects.carouselScrimNarrow,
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
    // Create the controller now (not lazily), so dispose() never has to
    // create it while the slide is being torn down.
    final enter = _enter;
    if (widget.active && !widget.reduceMotion) enter.forward();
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
    // Image-only slides carry all their text in the artwork.
    if (widget.slide.imageOnly) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final tabletUp = !context.breakpoint.isMobile;
    // Full-width stacked buttons only on the narrowest phones.
    final stacked = width < 360;
    final slide = widget.slide;
    final light = slide.lightOn(MediaQuery.sizeOf(context));
    // Designed-artwork slides carry their own text in the background.
    final hidden = slide.canvasOn(MediaQuery.sizeOf(context));
    // Artwork slide on a small screen: the image already shows the lead-in
    // and tagline, so only headline, body and buttons are repeated.
    final compactArtwork = slide.canvas != null && !hidden;
    // Full-image band on a small screen: start the text below the band
    // (the content area already begins vPad below the band's top edge).
    final screen = MediaQuery.sizeOf(context);
    final vPad = AppSpacing.sectionVertical.resolve(context.breakpoint) * 0.6;
    final bandPad = slide.fullImageOn(screen)
        ? math.max(0.0, slide.bandHeight(screen) - vPad + AppSpacing.md)
        : 0.0;
    final fg = light ? AppColors.primary : AppColors.white;
    final shadows = light ? null : AppEffects.heroTextShadow;
    final badgesBeside =
        (light || slide.featuresBeside) &&
        slide.features.isNotEmpty &&
        context.breakpoint >= Breakpoint.laptop;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!light) ...[
            _step(0, Container(width: 40, height: 3, color: AppColors.accent)),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (slide.eyebrow != null && !compactArtwork)
            _step(
              1,
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  slide.eyebrow!,
                  style: text.headlineSmall?.copyWith(
                    color: light
                        ? AppColors.primary
                        : AppColors.white.withValues(alpha: 0.95),
                    shadows: shadows,
                    fontStyle: FontStyle.italic,
                    fontWeight: light ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ),
          _step(
            1,
            Semantics(
              container: true,
              header: true,
              child: Text.rich(
                _headlineSpan(slide),
                style: text.displayLarge?.copyWith(color: fg, shadows: shadows),
              ),
            ),
          ),
          if (light)
            _step(
              1,
              Container(
                margin: const EdgeInsets.only(top: AppSpacing.xs),
                width: 120,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
              ),
            ),
          if (slide.tagline != null && !compactArtwork)
            _step(
              1,
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text.rich(
                  _accentSpan(slide.tagline!, slide.taglineHighlights),
                  style: text.headlineSmall?.copyWith(
                    color: fg,
                    shadows: shadows,
                    fontWeight: light ? FontWeight.w700 : null,
                  ),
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
                  color: light
                      ? AppColors.textPrimary
                      : AppColors.white.withValues(alpha: 0.95),
                  shadows: shadows,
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
                  light: light,
                ),
                if (slide.secondary != null)
                  _ActionButton(
                    action: slide.secondary!,
                    primary: false,
                    large: tabletUp,
                    full: stacked,
                    light: light,
                  ),
              ],
            ),
          ),
          if (!light &&
              !slide.featuresBeside &&
              slide.features.isNotEmpty &&
              context.breakpoint >= Breakpoint.xl) ...[
            const SizedBox(height: AppSpacing.lg),
            _step(
              3,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final f in slide.features) _FeatureBadge(feature: f),
                ],
              ),
            ),
          ],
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
              child: hidden
                  ? Visibility(
                      visible: false,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: content,
                    )
                  : badgesBeside
                  ? Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: content,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        _step(
                          3,
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final f in slide.features)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: _FeatureBadge(
                                    feature: f,
                                    light: light,
                                    beside: true,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Padding(
                      padding: EdgeInsets.only(top: bandPad),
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
    required this.large,
    required this.full,
    this.light = false,
  });

  /// Light slide: pill buttons; the secondary one is solid white.
  final bool light;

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
    final base = large ? AppButtons.large : AppButtons.medium;
    final size = light
        ? base.merge(
            const ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
          )
        : base;
    final icon = action.icon == null ? null : Icon(action.icon, size: 20);
    final label = Text(action.label);
    void go() => context.go(action.path);
    final Widget button;
    if (primary) {
      button = icon == null
          ? FilledButton(onPressed: go, style: size, child: label)
          : FilledButton.icon(
              onPressed: go,
              style: size,
              icon: icon,
              label: label,
              iconAlignment: IconAlignment.end,
            );
    } else if (light) {
      final style = size.merge(
        ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.primary),
          backgroundColor: const WidgetStatePropertyAll(AppColors.white),
          side: WidgetStatePropertyAll(
            BorderSide(color: AppColors.primary.withValues(alpha: 0.15)),
          ),
        ),
      );
      button = icon == null
          ? OutlinedButton(onPressed: go, style: style, child: label)
          : OutlinedButton.icon(
              onPressed: go,
              style: style,
              icon: icon,
              label: label,
            );
    } else {
      button = OutlinedButton(
        onPressed: go,
        style: size.merge(_onImage),
        child: label,
      );
    }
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

/// Text with each of [words] shown in the accent colour.
TextSpan _accentSpan(String text, List<String> words) {
  if (words.isEmpty) return TextSpan(text: text);
  final pattern = RegExp(words.map(RegExp.escape).join('|'));
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
    }
    spans.add(
      TextSpan(
        text: m.group(0),
        style: const TextStyle(
          color: AppColors.accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return TextSpan(children: spans);
}

/// Glass pill with an icon and a short label.
class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({
    required this.feature,
    this.light = false,
    this.beside = false,
  });

  final SlideFeature feature;

  /// Stacked in the right-hand column (fixed width; dark slides get a navy
  /// glass card so white text stays readable over bright photos).
  final bool beside;

  /// Frosted white tile with navy text (light slide, stacked on the right).
  final bool light;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: beside ? (feature.detail != null ? 270 : 200) : null,
      padding: beside
          ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: light
            ? AppColors.white.withValues(alpha: 0.82)
            : beside
            ? AppColors.primaryDark.withValues(alpha: 0.62)
            : AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(light ? 16 : 12),
        border: Border.all(
          color: AppColors.white.withValues(alpha: light ? 0.9 : 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            feature.icon,
            size: light ? 26 : 20,
            color: light ? AppColors.secondary : AppColors.accent,
          ),
          SizedBox(width: light ? 12 : 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  feature.label,
                  style: (beside ? text.titleSmall : text.labelLarge)?.copyWith(
                    color: light ? AppColors.primary : AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (feature.detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    feature.detail!,
                    style: text.bodySmall?.copyWith(
                      color: light
                          ? AppColors.textSecondary
                          : AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// On light slides the white controls sit on a translucent navy pill so
/// they stay visible over bright parts of the photo.
Widget _controlsBackdrop(bool light, Widget controls) => light
    ? Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withValues(alpha: 0.55),
            borderRadius: const BorderRadius.all(Radius.circular(28)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: IntrinsicWidth(child: controls),
          ),
        ),
      )
    : controls;
