import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/industries_content.dart';
import '../widgets/industry_tile.dart';

class IndustriesPage extends StatelessWidget {
  const IndustriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.lubricants,
          eyebrow: 'Markets',
          title: AppRoutes.industries.title,
          intro: IndustriesContent.intro,
        ),
        SiteSection(
          semanticLabel: 'Industrial sectors',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Sectors',
                title: IndustriesContent.sectorsTitle,
                intro: IndustriesContent.sectorsIntro,
                trailing: PlaceholderNotice(),
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: const ResponsiveValue(mobile: 1, tablet: 2, laptop: 3),
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (var i = 0; i < IndustriesContent.sectors.length; i++)
                    IndustryTile(
                      sector: IndustriesContent.sectors[i],
                      index: i + 1,
                    ),
                ],
              ),
            ],
          ),
        ),
        SiteSection(
          tone: SectionTone.grey,
          semanticLabel: 'Product applications',
          child: SplitLayout(
            startFlex: 6,
            endFlex: 5,
            start: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                  eyebrow: 'Applications',
                  title: IndustriesContent.applicationsTitle,
                  intro: IndustriesContent.applicationsBody,
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.products.path),
                  child: const Text('Browse Products'),
                ),
              ],
            ),
            end: const SiteImageView(
              semanticLabel: 'Refined oil products in industrial use',
              image: SiteImages.productionLine,
              icon: Icons.settings_suggest_outlined,
            ),
          ),
        ),
        SiteSection(
          semanticLabel: 'Customer segments',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Customers',
                title: IndustriesContent.segmentsTitle,
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: GridPresets.features,
                children: [
                  for (final s in IndustriesContent.segments)
                    FeatureCard(icon: s.icon, title: s.title, body: s.body),
                ],
              ),
            ],
          ),
        ),
        CtaBand(
          title: 'Supplying your industry?',
          body:
              'Tell us your application, grade and quantity and we will '
              'suggest a suitable product.',
          primaryLabel: 'Request a Quote',
          primaryPath: AppRoutes.contactPath(),
          secondaryLabel: 'View Products',
          secondaryPath: AppRoutes.products.path,
        ),
      ],
    );
  }
}
