import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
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
              for (var i = 1; i <= HomeContent.industryPlaceholderCount; i++)
                _IndustryTile(index: i),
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

class _IndustryTile extends StatelessWidget {
  const _IndustryTile({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.domain_outlined,
            color: AppColors.goldText,
            size: 28,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Industry sector $index', style: text.titleMedium),
                Text(
                  kBusinessDataPlaceholder,
                  style: text.bodySmall?.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
