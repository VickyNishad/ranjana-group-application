import 'package:flutter/material.dart';

import '../core/constants/company_info.dart';
import '../core/responsive/responsive.dart';
import '../core/widgets/placeholder_notice.dart';
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';

/// TEMPORARY Phase 1 page: renders the design system (colours, type scale,
/// buttons, grid) so tokens can be reviewed at every breakpoint.
/// Removed in Phase 2 when the routed site shell replaces it.
class FoundationPreviewPage extends StatelessWidget {
  const FoundationPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;
    final sectionPad = AppSpacing.sectionVertical.resolve(bp);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dark hero band
            ColoredBox(
              color: AppColors.navy,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: sectionPad),
                child: ContentContainer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DESIGN SYSTEM PREVIEW · ${bp.name.toUpperCase()}',
                        style: text.labelSmall?.copyWith(color: AppColors.gold),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Transforming Used Oil Into Refined Value.',
                        style: text.displayLarge?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        CompanyInfo.tagline,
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
                            onPressed: () {},
                            child: const Text('Primary CTA'),
                          ),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.white,
                              side: const BorderSide(
                                color: AppColors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Text('Secondary on navy'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: sectionPad),
              child: ContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TYPE SCALE', style: text.labelSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Page title H1', style: text.headlineLarge),
                    Text('Section title H2', style: text.headlineMedium),
                    Text('Card title H3', style: text.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Lead paragraph in Inter. Delivering quality-focused refined oil '
                      'products through responsible processing and reliable manufacturing.',
                      style: text.bodyLarge,
                    ),
                    Text(
                      'Body text in Inter at 16px with 1.6 line height.',
                      style: text.bodyMedium,
                    ),
                    Text('Caption / meta text', style: text.bodySmall),
                    const SizedBox(height: AppSpacing.lg),
                    const PlaceholderNotice(),
                    const SizedBox(height: AppSpacing.xs),
                    const PlaceholderNotice.demo(),
                    const SizedBox(height: AppSpacing.xxl),
                    Text('PALETTE', style: text.labelSmall),
                    const SizedBox(height: AppSpacing.md),
                    const ResponsiveGrid(
                      columns: ResponsiveValue(mobile: 2, tablet: 3, laptop: 6),
                      children: [
                        _Swatch('Navy', AppColors.navy),
                        _Swatch('Gold', AppColors.gold),
                        _Swatch('Gold text', AppColors.goldText),
                        _Swatch('Light grey', AppColors.lightGrey),
                        _Swatch('Ink', AppColors.ink),
                        _Swatch('Muted', AppColors.inkMuted),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text('FORM CONTROLS', style: text.labelSmall),
                    const SizedBox(height: AppSpacing.md),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: const TextField(
                        decoration: InputDecoration(
                          labelText: 'Business Email',
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        ElevatedButton(
                          onPressed: () {},
                          child: const Text('Navy button'),
                        ),
                        OutlinedButton(
                          onPressed: () {},
                          child: const Text('Outlined'),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('Text button'),
                        ),
                      ],
                    ),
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

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.border),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(name, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
