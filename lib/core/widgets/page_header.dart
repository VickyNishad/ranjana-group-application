import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_effects.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/site_images.dart';
import '../responsive/responsive.dart';
import 'header_scope.dart';
import 'site_image_view.dart';
import 'site_section.dart';

/// Cinematic page banner at the top of inner pages: full-bleed industrial
/// photo (or deep navy gradient when [image] is null) under a navy overlay,
/// with eyebrow, H1 and optional intro in white. Runs underneath the
/// floating header and insets its content by the header height.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.intro,
    this.image,
  });

  final String title;
  final String? eyebrow;
  final String? intro;

  /// Background photo (sample images are tagged SAMPLE IMAGE).
  final SiteImage? image;

  /// Minimum banner height below the header, per breakpoint.
  static const minContentHeight = ResponsiveValue<double>(
    xs: 220,
    mobile: 240,
    tablet: 300,
    laptop: 340,
    xl: 400,
  );

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;
    final pad = AppSpacing.sectionVertical.resolve(bp) * 0.75;
    final img = image;

    final content = ContentContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (eyebrow != null) ...[
            Row(
              children: [
                Container(width: 32, height: 2, color: AppColors.accent),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    eyebrow!.toUpperCase(),
                    style: text.labelSmall?.copyWith(color: AppColors.accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Semantics(
            container: true,
            header: true,
            child: Text(
              title,
              style: text.headlineLarge?.copyWith(color: AppColors.white),
            ),
          ),
          if (intro != null) ...[
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.readingWidth,
              ),
              child: Text(
                intro!,
                style: text.bodyLarge?.copyWith(
                  color: AppColors.onPrimaryMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return SectionToneScope(
      tone: SectionTone.navy,
      child: HeaderInsetBuilder(
        builder: (context, inset) => Stack(
          key: const Key('page-banner'),
          children: [
            Positioned.fill(
              child: img == null
                  ? const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppEffects.navySurface,
                      ),
                    )
                  : ExcludeSemantics(
                      child: SiteImageView.fill(
                        image: img,
                        semanticLabel: img.alt,
                        sampleTagAlignment: Alignment.bottomRight,
                      ),
                    ),
            ),
            if (img != null)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: bp.isDesktop
                        ? AppEffects.heroOverlayWide
                        : AppEffects.heroOverlayNarrow,
                  ),
                ),
              ),
            // Orange accent line along the bottom edge.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: AppEffects.accentBar),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: inset + minContentHeight.resolve(bp),
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.only(top: inset + pad, bottom: pad),
                child: Align(alignment: Alignment.centerLeft, child: content),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
