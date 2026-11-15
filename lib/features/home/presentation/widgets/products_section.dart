import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../content/home_content.dart';

/// Homepage Products section: the supplied product categories as cards.
/// Data comes from the catalogue (no product content in this widget).
class ProductsSection extends ConsumerWidget {
  const ProductsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(featuredProductsProvider);
    final items = products.value ?? const [];
    final notice = items.any((p) => p.isDemo)
        ? const PlaceholderNotice.demo()
        : (items.any((p) => p.isContentPending)
              ? const PlaceholderNotice()
              : null);

    return SiteSection(
      tone: SectionTone.grey,
      gradient: AppEffects.lightSurface,
      semanticLabel: 'Products',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: HomeContent.productsEyebrow,
            title: HomeContent.productsTitle,
            intro: HomeContent.productsIntro,
            trailing: notice,
          ),
          const SizedBox(height: AppSpacing.xl),
          switch (products) {
            AsyncData(:final value) when value.isNotEmpty => ResponsiveGrid(
              key: const Key('home-products-grid'),
              columns: const ResponsiveValue(mobile: 1, tablet: 2, laptop: 3),
              minItemWidth: 260,
              // Centre a lone card on its own row (e.g. 3 cards on tablet).
              alignment: WrapAlignment.center,
              children: [for (final p in value) ProductCard(product: p)],
            ),
            AsyncData() => const SizedBox.shrink(),
            AsyncError(:final error) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(productsProvider),
            ),
            _ => const LoadingView(label: 'Loading products'),
          },
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: OutlinedButton(
              onPressed: () => context.go(AppRoutes.products.path),
              child: const Text('View All Products'),
            ),
          ),
        ],
      ),
    );
  }
}
