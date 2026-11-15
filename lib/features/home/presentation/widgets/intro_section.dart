import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/hover_zoom.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/home_content.dart';

/// Company introduction. (Key figures live in the Achievements section.)
class IntroSection extends StatelessWidget {
  const IntroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Company introduction',
      child: SplitLayout(
        startFlex: 6,
        endFlex: 5,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.introEyebrow,
              title: HomeContent.introTitle,
              intro: HomeContent.introBody,
            ),
            const SizedBox(height: AppSpacing.xs),
            ArrowLink(label: 'About Ranjana Group', path: AppRoutes.about.path),
          ],
        ),
        end: const _FramedImage(),
      ),
    );
  }
}

/// Editorial photo: 12 px rounded frame, soft shadow, subtle zoom on hover.
class _FramedImage extends StatelessWidget {
  const _FramedImage();

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: AppEffects.cardShadowRaised,
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: HoverZoom(
          imageOnly: true,
          child: SiteImageView(
            semanticLabel: 'Ranjana Group facility',
            image: SiteImages.steelTanks,
            icon: Icons.apartment_outlined,
          ),
        ),
      ),
    );
  }
}
