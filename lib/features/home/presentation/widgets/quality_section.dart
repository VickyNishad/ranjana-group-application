import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/home_content.dart';

class QualitySection extends StatelessWidget {
  const QualitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SiteSection(
      semanticLabel: 'Quality assurance',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.qualityEyebrow,
            title: HomeContent.qualityTitle,
          ),
          const SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            columns: GridPresets.features,
            children: [
              for (final c in HomeContent.qualityCards)
                FeatureCard(icon: c.icon, title: c.title, body: c.body),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.inkMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  HomeContent.certificationsNote,
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ArrowLink(
            label: 'Quality & Certifications',
            path: AppRoutes.quality.path,
          ),
        ],
      ),
    );
  }
}
