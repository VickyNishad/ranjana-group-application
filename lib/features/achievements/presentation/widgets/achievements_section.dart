import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/hover_zoom.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/award_content.dart';

/// Homepage "Awards & Recognition": award text on the left, ceremony photo
/// with the certificate on the right, on a deep navy band.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  static const _background = RadialGradient(
    center: Alignment(0.6, -0.4),
    radius: 1.3,
    colors: [AppColors.secondary, AppColors.primary, AppColors.primaryDark],
    stops: [0, 0.45, 1],
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SiteSection(
      key: const Key('achievements-section'),
      tone: SectionTone.navy,
      gradient: _background,
      semanticLabel: 'Awards and recognition',
      child: Column(
        children: [
          SplitLayout(
            startFlex: 5,
            endFlex: 6,
            start: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                  eyebrow: AwardContent.eyebrow,
                  title: AwardContent.title,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.highlight.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(
                      color: AppColors.highlight.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        color: AppColors.highlight,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          AwardContent.awardName,
                          style: text.titleSmall?.copyWith(
                            color: AppColors.highlight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AwardContent.description,
                  style: text.bodyLarge?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.92),
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final f in AwardContent.facts)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: AppColors.white.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(
                            f.label,
                            style: text.bodySmall?.copyWith(
                              color: AppColors.onPrimaryMuted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            f.value,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            end: const _AwardVisual(),
          ),
          SizedBox(
            height: AppSpacing.sectionContentGap.resolve(context.breakpoint),
          ),
          const _AwardGallery(),
        ],
      ),
    );
  }
}

/// Ceremony photo with the certificate overlapping its lower-left corner.
class _AwardVisual extends StatelessWidget {
  const _AwardVisual();

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));

  @override
  Widget build(BuildContext context) {
    final mobile = context.breakpoint.isMobile;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        // Photo is ~2.1:1; certificate ~0.72:1 and about a third as wide.
        final photoH = w / 2.1;
        final certW = w * (mobile ? 0.36 : 0.32);
        final certH = certW / 0.72;
        final overlap = certH * 0.5;
        return SizedBox(
          height: photoH + overlap + AppSpacing.md,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: w,
                height: photoH,
                child: _framed(
                  AwardContent.ceremonyImage,
                  'The President of India, Smt. Droupadi Murmu, presenting '
                  'the National Award 2022 to Mr. Jaisingh Krushnaraoji '
                  'Chavhan',
                  BoxFit.cover,
                ),
              ),
              Positioned(
                // Bottom-left, so the award recipient (right) stays visible.
                left: AppSpacing.md,
                top: photoH - (certH - overlap),
                width: certW,
                height: certH,
                child: _framed(
                  AwardContent.certificateImage,
                  'National Award for the Empowerment of Persons with '
                  'Disabilities (Divyangjan) 2022 certificate',
                  BoxFit.contain,
                  white: true,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _framed(String asset, String alt, BoxFit fit, {bool white = false}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        color: white ? AppColors.white : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: HoverZoom(
          imageOnly: true,
          child: Image.asset(
            asset,
            fit: fit,
            semanticLabel: alt,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

/// "Award Gallery": the other award ceremonies, as a grid of photos that
/// open full size when tapped.
class _AwardGallery extends StatelessWidget {
  const _AwardGallery();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final bp = context.breakpoint;
    final columns = bp.isMobile ? 2 : 3;
    final gap = bp.isMobile ? AppSpacing.sm : AppSpacing.md;
    final photos = AwardContent.gallery;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.photo_library_outlined,
              color: AppColors.highlight,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                AwardContent.galleryTitle,
                style: text.titleLarge?.copyWith(color: AppColors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Justified rows: each row fills the full width, and every photo
        // keeps its own aspect ratio, so nothing is cropped.
        LayoutBuilder(
          builder: (context, c) {
            const ratios = AwardContent.galleryAspectRatios;
            return Column(
              children: [
                for (var start = 0; start < photos.length; start += columns)
                  Padding(
                    padding: EdgeInsets.only(top: start == 0 ? 0 : gap),
                    child: Builder(
                      builder: (context) {
                        final end = math.min(start + columns, photos.length);
                        final rowRatio = [
                          for (var i = start; i < end; i++) ratios[i],
                        ].reduce((a, b) => a + b);
                        final height =
                            (c.maxWidth - gap * (end - start - 1) - 0.5) /
                            rowRatio;
                        return Row(
                          children: [
                            for (var i = start; i < end; i++) ...[
                              if (i > start) SizedBox(width: gap),
                              SizedBox(
                                width: height * ratios[i],
                                height: height,
                                child: _GalleryTile(index: i, photos: photos),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.index, required this.photos});

  final int index;
  final List<String> photos;

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));

  @override
  Widget build(BuildContext context) {
    final label = 'Award ceremony photo ${index + 1} of ${photos.length}';
    return Semantics(
      button: true,
      label: '$label, open full size',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: HoverZoom(
            imageOnly: true,
            child: Image.asset(
              photos[index],
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: _radius,
              child: InteractiveViewer(
                child: Image.asset(
                  photos[index],
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  semanticLabel:
                      'Award ceremony photo ${index + 1} of ${photos.length}',
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.xs,
              child: IconButton.filled(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.55),
                  foregroundColor: AppColors.white,
                ),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
