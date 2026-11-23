import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/site_images.dart';
import 'hover_zoom.dart';
import 'image_placeholder.dart';

/// Displays a [SiteImage] at a fixed aspect ratio (or filling its parent)
/// with alt text.
///
/// * Sample (stock) photos carry a visible "SAMPLE IMAGE" tag.
/// * With no image, or if loading fails, the branded [ImagePlaceholder]
///   is shown instead, so layouts never break.
class SiteImageView extends StatelessWidget {
  const SiteImageView({
    super.key,
    required this.semanticLabel,
    this.image,
    this.icon = Icons.factory_outlined,
    this.aspectRatio = 4 / 3,
    this.sampleTagAlignment = Alignment.bottomLeft,
    this.imageAlignment = Alignment.center,
    this.fit = BoxFit.cover,
  });

  /// Which part of the photo stays in view when it is cropped to cover.
  final AlignmentGeometry imageAlignment;

  /// How the photo fills its box (cover by default).
  final BoxFit fit;

  /// Fills its parent (no aspect ratio), e.g. a full-bleed background.
  const SiteImageView.fill({
    super.key,
    required this.semanticLabel,
    this.image,
    this.icon = Icons.factory_outlined,
    this.sampleTagAlignment = Alignment.topRight,
    this.imageAlignment = Alignment.center,
    this.fit = BoxFit.cover,
  }) : aspectRatio = null;

  /// Alt text for the placeholder shown when there is no image (describes
  /// the intended photo). A real [image] uses its own [SiteImage.alt].
  final String semanticLabel;
  final SiteImage? image;

  /// Icon for the fallback placeholder.
  final IconData icon;

  /// Null = fill the parent's constraints.
  final double? aspectRatio;

  /// Where the SAMPLE IMAGE tag sits (keep clear of overlaid controls).
  final AlignmentGeometry sampleTagAlignment;

  static const sampleTag = 'SAMPLE IMAGE';

  @override
  Widget build(BuildContext context) {
    final placeholder = _Sized(
      aspectRatio: aspectRatio,
      child: ImagePlaceholder(
        semanticLabel: semanticLabel,
        icon: icon,
        aspectRatio: aspectRatio ?? 16 / 9,
      ),
    );
    final img = image;
    if (img == null) return placeholder;

    final label = img.isSample ? '${img.alt} (sample stock image)' : img.alt;
    final isNetwork = img.asset.startsWith('http');
    Widget errorFallback(BuildContext _, Object _, StackTrace? _) =>
        placeholder;

    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: _Sized(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppColors.placeholderFill,
              // Pick the standard or high-resolution variant for the
              // actual rendered size, so large screens stay sharp and
              // phones don't download oversized files.
              child: LayoutBuilder(
                builder: (context, c) {
                  final src = img.assetFor(
                    c.maxWidth * MediaQuery.devicePixelRatioOf(context),
                  );
                  // Only the photo zooms (HoverZoom.imageOnly); the tag
                  // below stays fixed.
                  return HoverZoomScope.apply(
                    context,
                    isNetwork
                        ? Image.network(
                            src,
                            fit: fit,
                            alignment: imageAlignment,
                            filterQuality: FilterQuality.high,
                            errorBuilder: errorFallback,
                          )
                        : Image.asset(
                            src,
                            fit: fit,
                            alignment: imageAlignment,
                            filterQuality: FilterQuality.high,
                            errorBuilder: errorFallback,
                          ),
                  );
                },
              ),
            ),
            if (img.isSample)
              Align(alignment: sampleTagAlignment, child: const _SampleTag()),
          ],
        ),
      ),
    );
  }
}

/// Fixed aspect ratio, or fill the parent when [aspectRatio] is null.
class _Sized extends StatelessWidget {
  const _Sized({required this.aspectRatio, required this.child});

  final double? aspectRatio;
  final Widget child;

  @override
  Widget build(BuildContext context) => aspectRatio == null
      ? SizedBox.expand(child: child)
      : AspectRatio(aspectRatio: aspectRatio!, child: child);
}

class _SampleTag extends StatelessWidget {
  const _SampleTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      color: AppColors.primary.withValues(alpha: 0.85),
      child: Text(
        SiteImageView.sampleTag,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.white,
          fontSize: 11,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
