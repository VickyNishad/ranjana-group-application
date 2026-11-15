import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../manufacturing/presentation/widgets/process_steps_view.dart';
import '../content/home_content.dart';

/// Homepage "Manufacturing & Quality": the (to-be-confirmed) re-refining
/// process followed by the quality pillars, linking to both full pages.
class ManufacturingQualitySection extends StatelessWidget {
  const ManufacturingQualitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SiteSection(
      key: const Key('manufacturing-quality-section'),
      semanticLabel: 'Manufacturing and quality',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.manufacturingQualityEyebrow,
            title: HomeContent.processTitle,
            intro: HomeContent.processIntro,
          ),
          SizedBox(
            height: AppSpacing.sectionContentGap.resolve(context.breakpoint),
          ),
          const ProcessStepsView(steps: HomeContent.processSteps),
          const SizedBox(height: AppSpacing.xxl),
          Semantics(
            container: true,
            header: true,
            child: Text(HomeContent.qualityTitle, style: text.headlineSmall),
          ),
          const SizedBox(height: AppSpacing.md),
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
                size: 18,
                color: AppColors.textMuted,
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
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xl,
            children: [
              ArrowLink(
                label: 'Manufacturing & Infrastructure',
                path: AppRoutes.manufacturing.path,
              ),
              ArrowLink(
                label: 'Quality & Certifications',
                path: AppRoutes.quality.path,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
