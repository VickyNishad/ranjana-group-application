import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/home_content.dart';

/// Closing call-to-action band leading to the enquiry form.
class EnquiryCtaSection extends StatelessWidget {
  const EnquiryCtaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            HomeContent.ctaTitle,
            style: text.headlineMedium?.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          HomeContent.ctaBody,
          style: text.bodyLarge?.copyWith(color: AppColors.onNavyMuted),
        ),
      ],
    );

    final buttons = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.contact.path),
          child: const Text(HomeContent.ctaPrimary),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.products.path),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.white, width: 1.5),
          ),
          child: const Text(HomeContent.ctaSecondary),
        ),
      ],
    );

    return SiteSection(
      tone: SectionTone.navy,
      verticalScale: 0.8,
      semanticLabel: 'Business enquiry',
      child: Container(
        padding: const EdgeInsets.only(left: AppSpacing.lg),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.gold, width: 4)),
        ),
        child: Builder(
          builder: (context) => context.breakpoint.isDesktop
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
      ),
    );
  }
}
