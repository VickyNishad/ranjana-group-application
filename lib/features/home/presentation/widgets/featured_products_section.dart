import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/image_placeholder.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/home_content.dart';

/// Featured products (DEMO DATA until the Phase 4 catalogue provides them).
class FeaturedProductsSection extends StatelessWidget {
  const FeaturedProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      tone: SectionTone.grey,
      semanticLabel: 'Featured products',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.productsEyebrow,
            title: HomeContent.productsTitle,
            intro: HomeContent.productsIntro,
            trailing: PlaceholderNotice.demo(),
          ),
          const SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            columns: GridPresets.features,
            children: [
              for (final p in HomeContent.demoFeatured)
                _ProductTeaserCard(
                  name: p.name,
                  category: p.category,
                  summary: p.summary,
                  path: AppRoutes.productPath(p.slug),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton(
            onPressed: () => context.go(AppRoutes.products.path),
            child: const Text('View All Products'),
          ),
        ],
      ),
    );
  }
}

class _ProductTeaserCard extends StatelessWidget {
  const _ProductTeaserCard({
    required this.name,
    required this.category,
    required this.summary,
    required this.path,
  });

  final String name;
  final String category;
  final String summary;
  final String path;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(path),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ImagePlaceholder(
              semanticLabel: '$name product image',
              icon: Icons.oil_barrel_outlined,
              aspectRatio: 16 / 10,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.toUpperCase(), style: text.labelSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    header: true,
                    child: Text(name, style: text.titleLarge),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(summary, style: text.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'View Details',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.goldText,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppColors.goldText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
