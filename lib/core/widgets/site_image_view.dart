import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/site_images.dart';
import 'image_placeholder.dart';

/// Displays a [SiteImage] at a fixed aspect ratio with alt text.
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
  });

  /// Alt text for the placeholder shown when there is no image (describes
  /// the intended photo). A real [image] uses its own [SiteImage.alt].
  final String semanticLabel;
  final SiteImage? image;

  /// Icon for the fallback placeholder.
  final IconData icon;
  final double aspectRatio;

  static const sampleTag = 'SAMPLE IMAGE';

  @override
  Widget build(BuildContext context) {
    final placeholder = ImagePlaceholder(
      semanticLabel: semanticLabel,
      icon: icon,
      aspectRatio: aspectRatio,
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
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: AppColors.placeholderFill,
              child: isNetwork
                  ? Image.network(
                      img.asset,
                      fit: BoxFit.cover,
                      errorBuilder: errorFallback,
                    )
                  : Image.asset(
                      img.asset,
                      fit: BoxFit.cover,
                      errorBuilder: errorFallback,
                    ),
            ),
            if (img.isSample)
              const Positioned(left: 0, bottom: 0, child: _SampleTag()),
          ],
        ),
      ),
    );
  }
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
      color: AppColors.navy.withValues(alpha: 0.85),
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
