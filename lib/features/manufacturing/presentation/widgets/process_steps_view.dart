import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/responsive/responsive.dart';
import '../content/manufacturing_content.dart';

/// Numbered process steps: a row of columns on tablet/desktop and a
/// vertical timeline on phones. Shared by the home page and the
/// Manufacturing page.
class ProcessStepsView extends StatelessWidget {
  const ProcessStepsView({super.key, required this.steps});

  final List<ProcessStep> steps;

  @override
  Widget build(BuildContext context) {
    if (context.breakpoint.isMobile) {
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
      columns: ResponsiveValue(
        mobile: 1,
        tablet: 3,
        laptop: steps.length.clamp(1, 5),
      ),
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
  }
}

class _StepNumber extends StatelessWidget {
  const _StepNumber(this.number);
  final int number;

  @override
  Widget build(BuildContext context) {
    // Compact rounded badge: light tint, accessible orange numerals.
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.10),
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusSm),
        ),
      ),
      child: Text(
        number.toString().padLeft(2, '0'),
        style: const TextStyle(
          fontFamily: AppTypography.headingFamily,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: AppColors.accentText,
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
          Icon(icon, color: AppColors.accentText, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: text.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            body,
            style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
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
                    child: VerticalDivider(color: AppColors.border, width: 32),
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
                        Icon(icon, color: AppColors.accentText, size: 20),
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
