import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/state/motion_providers.dart';
import '../../../../core/widgets/hover_zoom.dart';
import '../../../../core/widgets/site_image_view.dart';

/// Asymmetric four-photo grid for the "Who We Are" section.
///
/// Left column: large (1) over small (2). Right column, pushed down: small
/// (3) over large (4). Photos rise in one after another when the section is
/// built, float gently (tablet/desktop, ambient motion on) and zoom slightly
/// on hover. All motion is off with reduced motion.
class WhoWeAreGallery extends ConsumerStatefulWidget {
  const WhoWeAreGallery({
    super.key,
    this.images = defaultImages,
    this.semanticLabel = 'Photos of the Ranjana Group facility',
  });

  /// Order: top-left (large), bottom-left, top-right, bottom-right (large).
  final List<SiteImage> images;
  final String semanticLabel;

  static const defaultImages = [
    SiteImages.whoWeAre1,
    SiteImages.whoWeAre2,
    SiteImages.whoWeAre3,
    SiteImages.whoWeAre4,
  ];

  @override
  ConsumerState<WhoWeAreGallery> createState() => _WhoWeAreGalleryState();
}

class _WhoWeAreGalleryState extends ConsumerState<WhoWeAreGallery>
    with TickerProviderStateMixin {
  static const _revealEach = Duration(milliseconds: 700);
  static const _revealStagger = Duration(milliseconds: 140);

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: _revealEach + _revealStagger * 3,
  );

  /// One slow loop drives all floats; each photo uses its own phase/speed.
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      reduce ? _reveal.value = 1 : _reveal.forward();
    }
    final floatOn =
        !reduce &&
        ref.read(ambientMotionProvider) &&
        !context.breakpoint.isMobile;
    if (floatOn && !_float.isAnimating) {
      _float.repeat();
    } else if (!floatOn && _float.isAnimating) {
      _float
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    _float.dispose();
    super.dispose();
  }

  Animation<double> _revealFor(int i) {
    final total = _reveal.duration!.inMilliseconds;
    final start = (_revealStagger * i).inMilliseconds / total;
    final end = start + _revealEach.inMilliseconds / total;
    return CurvedAnimation(
      parent: _reveal,
      curve: Interval(start, math.min(end, 1), curve: AppMotion.emphasized),
    );
  }

  Widget _tile(int i, double aspectRatio, {double amp = 0, int cycles = 1}) {
    final reveal = _revealFor(i);
    return AnimatedBuilder(
      animation: Listenable.merge([reveal, _float]),
      builder: (_, child) {
        final float =
            amp * math.sin(_float.value * 2 * math.pi * cycles + i * 1.7);
        return Opacity(
          opacity: reveal.value,
          child: Transform.translate(
            offset: Offset(0, (1 - reveal.value) * 28 + float),
            child: child,
          ),
        );
      },
      child: _Photo(image: widget.images[i], aspectRatio: aspectRatio),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = context.breakpoint.isMobile;
    final gap = mobile ? AppSpacing.sm : AppSpacing.md;
    // Right column starts lower for the staggered look.
    final offset = mobile ? AppSpacing.lg : AppSpacing.xxl;

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                _tile(0, 4 / 5, amp: 5, cycles: 1),
                SizedBox(height: gap),
                _tile(1, 4 / 3),
              ],
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: offset),
              child: Column(
                children: [
                  _tile(2, 4 / 3, amp: 4, cycles: 2),
                  SizedBox(height: gap),
                  _tile(3, 4 / 5, amp: 6, cycles: 1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.image, required this.aspectRatio});

  final SiteImage image;
  final double aspectRatio;

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: _radius,
      child: HoverZoom(
        imageOnly: true,
        child: SiteImageView(
          semanticLabel: image.alt,
          image: image,
          aspectRatio: aspectRatio,
          icon: Icons.apartment_outlined,
        ),
      ),
    );
  }
}
