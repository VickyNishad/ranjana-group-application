import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

/// Phase 2 stub: hero copy from the brief + planned sections.
/// Full homepage is built in Phase 3.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;

    return SitePage(
      sections: [
        ColoredBox(
          color: AppColors.navy,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.sectionVertical.resolve(bp),
            ),
            child: ContentContainer(
              // Align lets the hero copy keep a comfortable reading width.
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Transforming Used Oil Into Refined Value.',
                          style: text.displayLarge?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Delivering quality-focused refined oil products through '
                        'responsible processing and reliable manufacturing.',
                        style: text.bodyLarge?.copyWith(
                          color: AppColors.onNavyMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          FilledButton(
                            onPressed: () =>
                                context.go(AppRoutes.products.path),
                            child: const Text('Explore Our Products'),
                          ),
                          OutlinedButton(
                            onPressed: () => context.go(AppRoutes.contact.path),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: const BorderSide(
                                color: AppColors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Text('Get a Quote'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const PlannedContentSection(
          phase: 'Phase 3',
          sections: [
            'Company Introduction',
            'Featured Products',
            'Manufacturing Capabilities',
            'Infrastructure Overview',
            'Quality Assurance',
            'Industries We Serve',
            'Sustainability',
            'Business Enquiry CTA',
          ],
        ),
      ],
    );
  }
}
