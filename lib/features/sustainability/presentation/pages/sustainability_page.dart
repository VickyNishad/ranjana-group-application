import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/sustainability_content.dart';

class SustainabilityPage extends StatelessWidget {
  const SustainabilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.sustainability,
          eyebrow: 'Responsibility',
          title: AppRoutes.sustainability.title,
          intro: SustainabilityContent.intro,
        ),
        const SiteSection(
          semanticLabel: 'Used oil re-refining',
          child: SplitLayout(
            startFlex: 6,
            endFlex: 5,
            start: SectionHeading(
              eyebrow: 'Re-refining',
              title: SustainabilityContent.introTitle,
              intro: SustainabilityContent.introBody,
            ),
            end: SiteImageView(
              semanticLabel: 'Used oil re-refining at Ranjana Group',
              image: SiteImages.usedOilDrums,
              icon: Icons.recycling,
            ),
          ),
        ),
        SiteSection(
          tone: SectionTone.grey,
          semanticLabel: 'Sustainability focus',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Focus Areas',
                title: SustainabilityContent.pillarsTitle,
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: const ResponsiveValue(mobile: 1, tablet: 2, laptop: 4),
                minItemWidth: 200,
                children: [
                  for (final p in SustainabilityContent.pillars)
                    FeatureCard(icon: p.icon, title: p.title, body: p.body),
                ],
              ),
            ],
          ),
        ),
        // Shown once verified impact figures are supplied (no placeholder
        // section on the live site).
        if (SustainabilityContent.impactFigures.any((f) => f.value != null))
          const SiteSection(
            tone: SectionTone.navy,
            semanticLabel: 'Impact figures',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(
                  eyebrow: 'Impact',
                  title: SustainabilityContent.impactTitle,
                  intro: SustainabilityContent.impactIntro,
                ),
                SizedBox(height: AppSpacing.xl),
                KeyFigures(figures: SustainabilityContent.impactFigures),
              ],
            ),
          ),
        const SiteSection(
          semanticLabel: 'Environmental responsibility',
          child: SectionHeading(
            eyebrow: 'Compliance',
            title: SustainabilityContent.complianceTitle,
            intro: SustainabilityContent.complianceBody,
            trailing: PlaceholderNotice(),
          ),
        ),
        CtaBand(
          title: 'Partner with a re-refiner',
          body:
              'Talk to us about refined oil products for your business in '
              'India or international markets.',
          primaryLabel: 'Contact Us',
          primaryPath: AppRoutes.contactPath(),
          secondaryLabel: 'View Products',
          secondaryPath: AppRoutes.products.path,
        ),
      ],
    );
  }
}
