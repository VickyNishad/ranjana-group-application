import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/home_content.dart';

/// Process strip: 5 columns on desktop, 2–3 on tablet, a vertical
/// numbered timeline on phones.
class CapabilitiesSection extends StatelessWidget {
  const CapabilitiesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Manufacturing capabilities',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.processEyebrow,
            title: HomeContent.processTitle,
            intro: HomeContent.processIntro,
          ),
          const SizedBox(height: AppSpacing.xl),
          Builder(
            builder: (context) {
              final bp = context.breakpoint;
              const steps = HomeContent.processSteps;
              if (bp.isMobile) {
                return Column(
                  children: [
                    for (var i = 0; i < steps.length; i++)
                      _TimelineStep(
                        number: i + 1,
                        icon: steps[i].icon,
                        title: steps[i].title,
                        body: steps[i].body,
                        isLast: i == steps.length - 1,
                      ),
                  ],
                );
              }
              return ResponsiveGrid(
                columns: const ResponsiveValue(mobile: 1, tablet: 3, laptop: 5),
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xl,
                children: [
                  for (var i = 0; i < steps.length; i++)
                    _ColumnStep(
                      number: i + 1,
                      icon: steps[i].icon,
                      title: steps[i].title,
                      body: steps[i].body,
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          ArrowLink(
            label: 'Manufacturing & Infrastructure',
            path: AppRoutes.manufacturing.path,
          ),
        ],
      ),
    );
  }
}

class _StepNumber extends StatelessWidget {
  const _StepNumber(this.number);
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      color: AppColors.navy,
      child: Text(
        number.toString().padLeft(2, '0'),
        style: const TextStyle(
          fontFamily: AppTypography.headingFamily,
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: AppColors.gold,
        ),
      ),
    );
  }
}

class _ColumnStep extends StatelessWidget {
  const _ColumnStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final int number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: 'Step $number',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StepNumber(number),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Icon(icon, color: AppColors.goldText, size: 28),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: text.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(body, style: text.bodySmall?.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
    required this.isLast,
  });

  final int number;
  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: 'Step $number',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                _StepNumber(number),
                if (!isLast)
                  const Expanded(
                    child: VerticalDivider(color: AppColors.border, width: 40),
                  ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: AppColors.goldText, size: 22),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text(title, style: text.titleLarge)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(body, style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
