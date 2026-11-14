import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/catalogue_rules.dart';
import '../providers/product_providers.dart';
import 'grade_chips.dart';
import 'product_image.dart';

/// Catalogue card: image, category, name, summary, grades, and two actions
/// (View Details, Request Quote). Used on the listing, home and related.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  /// Shown on real products whose details are not yet supplied.
  static const pendingTag = 'DETAILS PENDING';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final category = CatalogueRules.distinctCategoryLabel(
      product,
      ref.watch(categoryNameProvider(product.categorySlug)),
    );
    final detailsPath = AppRoutes.productPath(product.slug);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => context.go(detailsPath),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProductImage(product: product),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            (category ?? 'Product category').toUpperCase(),
                            style: text.labelSmall,
                          ),
                          if (product.isDemo) const _Tag(kDemoDataLabel),
                          if (product.isContentPending)
                            const _Tag(ProductCard.pendingTag),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Semantics(
                        header: true,
                        child: Text(product.name, style: text.titleLarge),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(product.shortDescription, style: text.bodyMedium),
                      if (product.grades.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        GradeChips(grades: product.grades, compact: true),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg - 4,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () => context.go(detailsPath),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(
                    'View Details',
                    semanticsLabel: 'View details of ${product.name}',
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.goldText,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ),
                OutlinedButton(
                  onPressed: () =>
                      context.go(AppRoutes.contactPath(product: product.slug)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(
                    'Request Quote',
                    semanticsLabel: 'Request a quote for ${product.name}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      color: AppColors.noticeBg,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.noticeText,
          letterSpacing: 0.8,
          fontSize: 11,
        ),
      ),
    );
  }
}
