import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/image_placeholder.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../content/home_content.dart';

/// Dark section: facility image beside a list of facility areas.
class InfrastructureSection extends StatelessWidget {
  const InfrastructureSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      tone: SectionTone.navy,
      semanticLabel: 'Infrastructure overview',
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        endFirstWhenStacked: true,
        start: const ImagePlaceholder(
          semanticLabel: 'Ranjana Group production and storage facilities',
          icon: Icons.warehouse_outlined,
        ),
        end: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.infraEyebrow,
              title: HomeContent.infraTitle,
              intro: HomeContent.infraIntro,
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final item in HomeContent.infraItems)
              _FacilityRow(
                icon: item.icon,
                label: item.label,
                detail: item.detail,
              ),
            const SizedBox(height: AppSpacing.md),
            ArrowLink(
              label: 'Explore our infrastructure',
              path: AppRoutes.manufacturing.path,
            ),
          ],
        ),
      ),
    );
  }
}

class _FacilityRow extends StatelessWidget {
  const _FacilityRow({required this.icon, required this.label, this.detail});

  final IconData icon;
  final String label;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.navyLight)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.titleMedium?.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  CompanyInfo.display(detail),
                  style: detail == null
                      ? text.labelMedium?.copyWith(color: AppColors.gold)
                      : text.bodySmall?.copyWith(color: AppColors.onNavyMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
