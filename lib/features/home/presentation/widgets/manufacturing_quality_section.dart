import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/hover_zoom.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../manufacturing/presentation/widgets/process_steps_view.dart';
import '../content/home_content.dart';

/// Homepage "Manufacturing & Quality": the five-step re-refining process,
/// then the in-house laboratory and quality highlights beside a lab photo.
class ManufacturingQualitySection extends StatelessWidget {
  const ManufacturingQualitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = AppSpacing.sectionContentGap.resolve(context.breakpoint);
    return SiteSection(
      key: const Key('manufacturing-quality-section'),
      semanticLabel: 'Manufacturing and quality',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Process ---------------------------------------------------
          const SectionHeading(
            eyebrow: HomeContent.manufacturingQualityEyebrow,
            title: HomeContent.processTitle,
            intro: HomeContent.processIntro,
          ),
          SizedBox(height: gap),
          const ProcessStepsView(steps: HomeContent.processSteps),
          SizedBox(height: gap * 1.5),
          // ---- Quality ---------------------------------------------------
          const _QualityPanel(),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: () => context.go(AppRoutes.manufacturing.path),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Manufacturing & Infrastructure'),
              ),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.quality.path),
                child: const Text('Quality & Certifications'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lab photo beside the quality heading, intro and four highlights,
/// inside a soft tinted panel.
class _QualityPanel extends StatelessWidget {
  const _QualityPanel();

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusMd));

  @override
  Widget build(BuildContext context) {
    final mobile = context.breakpoint.isMobile;
    final pad = mobile ? AppSpacing.md : AppSpacing.xl;
    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusMd * 1.5),
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        start: const ClipRRect(
          borderRadius: _radius,
          child: HoverZoom(
            imageOnly: true,
            child: SiteImageView(
              semanticLabel: 'Ranjana Group in-house laboratory',
              image: SiteImages.laboratoryHero,
              icon: Icons.biotech_outlined,
            ),
          ),
        ),
        end: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.qualityEyebrow,
              title: HomeContent.qualityTitle,
              intro: HomeContent.qualityIntro,
            ),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 480 ? 2 : 1;
                const spacing = AppSpacing.md;
                final w = (c.maxWidth - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final q in HomeContent.qualityCards)
                      SizedBox(
                        width: w,
                        child: _Highlight(item: q),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon tile + title + one-line detail.
class _Highlight extends StatelessWidget {
  const _Highlight({required this.item});

  final ({IconData icon, String title, String body}) item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusMd),
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: Icon(item.icon, color: AppColors.accentText, size: 24),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(item.body, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
