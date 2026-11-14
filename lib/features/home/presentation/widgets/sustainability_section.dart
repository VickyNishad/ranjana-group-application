import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/home_content.dart';

/// Sustainability pillars (no figures until verified data is supplied).
class SustainabilitySection extends StatelessWidget {
  const SustainabilitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SiteSection(
      semanticLabel: 'Sustainability',
      child: SplitLayout(
        startFlex: 6,
        endFlex: 5,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.sustainabilityEyebrow,
              title: HomeContent.sustainabilityTitle,
              intro: HomeContent.sustainabilityIntro,
            ),
            const SizedBox(height: AppSpacing.xl),
            ResponsiveGrid(
              columns: const ResponsiveValue(xs: 1, mobile: 2),
              // Long labels ("Environmental Responsibility") must never break
              // mid-word: drop to one column when items get narrow.
              minItemWidth: 220,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final p in HomeContent.sustainabilityPillars)
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        color: AppColors.lightGrey,
                        child: Icon(p.icon, color: AppColors.goldText),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(p.title, style: text.titleMedium)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ArrowLink(
              label: 'Our sustainability approach',
              path: AppRoutes.sustainability.path,
            ),
          ],
        ),
        end: const SiteImageView(
          semanticLabel: 'Used oil re-refining and resource recovery',
          image: SiteImages.sustainability,
          icon: Icons.recycling,
        ),
      ),
    );
  }
}
