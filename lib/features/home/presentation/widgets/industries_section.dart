import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../industries/presentation/content/industries_content.dart';
import '../../../industries/presentation/widgets/industry_tile.dart';
import '../content/home_content.dart';

/// Industry tiles. Sector names have not been supplied, so tiles are
/// placeholders rather than guessed customer sectors.
class IndustriesSection extends StatelessWidget {
  const IndustriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      tone: SectionTone.grey,
      semanticLabel: 'Industries we serve',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.industriesEyebrow,
            title: HomeContent.industriesTitle,
            intro: HomeContent.industriesIntro,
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
          const SizedBox(height: AppSpacing.lg),
          ArrowLink(
            label: 'Industries We Serve',
            path: AppRoutes.industries.path,
          ),
        ],
      ),
    );
  }
}
