import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../content/home_content.dart';

class IntroSection extends StatelessWidget {
  const IntroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Company introduction',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.introEyebrow,
            title: HomeContent.introTitle,
            intro: HomeContent.introBody,
          ),
          const SizedBox(height: AppSpacing.xs),
          ArrowLink(label: 'About Ranjana Group', path: AppRoutes.about.path),
          const SizedBox(height: AppSpacing.xxl),
          const PlaceholderNotice(),
          const SizedBox(height: AppSpacing.lg),
          ResponsiveGrid(
            columns: GridPresets.stats,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xl,
            children: [
              for (final s in HomeContent.stats)
                StatTile(label: s.label, value: s.value),
            ],
          ),
        ],
      ),
    );
  }
}
