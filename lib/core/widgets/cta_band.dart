import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';
import 'site_section.dart';

/// Navy call-to-action band: headline + body + one or two buttons.
/// Side by side on desktop, stacked below.
class CtaBand extends StatelessWidget {
  const CtaBand({
    super.key,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.primaryPath,
    this.secondaryLabel,
    this.secondaryPath,
    this.semanticLabel = 'Business enquiry',
  });

  final String title;
  final String body;
  final String primaryLabel;
  final String primaryPath;
  final String? secondaryLabel;
  final String? secondaryPath;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text(
            title,
            style: text.headlineMedium?.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          body,
          style: text.bodyLarge?.copyWith(color: AppColors.onPrimaryMuted),
        ),
      ],
    );

    final buttons = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        FilledButton(
          onPressed: () => context.go(primaryPath),
          child: Text(primaryLabel),
        ),
        if (secondaryLabel != null && secondaryPath != null)
          OutlinedButton(
            onPressed: () => context.go(secondaryPath!),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.white,
              side: BorderSide(color: AppColors.white.withValues(alpha: 0.7)),
            ),
            child: Text(secondaryLabel!),
          ),
      ],
    );

    return SiteSection(
      tone: SectionTone.navy,
      verticalScale: 0.8,
      semanticLabel: semanticLabel,
      child: Container(
        padding: const EdgeInsets.only(left: AppSpacing.lg),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.accent, width: 3)),
        ),
        child: context.breakpoint.isDesktop
            ? Row(
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: AppSpacing.xxl),
                  Flexible(child: buttons),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  copy,
                  const SizedBox(height: AppSpacing.lg),
                  buttons,
                ],
              ),
      ),
    );
  }
}
