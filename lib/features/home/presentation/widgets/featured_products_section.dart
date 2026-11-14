import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../content/home_content.dart';

/// Featured products from the catalogue (DEMO DATA until real products
/// are supplied).
class FeaturedProductsSection extends ConsumerWidget {
  const FeaturedProductsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final featured = ref.watch(featuredProductsProvider);
    final items = featured.value ?? const [];
    final isDemo = items.any((p) => p.isDemo);
    final isPending = items.any((p) => p.isContentPending);

    return SiteSection(
      tone: SectionTone.grey,
      semanticLabel: 'Featured products',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: HomeContent.productsEyebrow,
            title: HomeContent.productsTitle,
            intro: HomeContent.productsIntro,
            trailing: isDemo
                ? const PlaceholderNotice.demo()
                : (isPending ? const PlaceholderNotice() : null),
          ),
          const SizedBox(height: AppSpacing.xl),
          switch (featured) {
            AsyncData(:final value) when value.isNotEmpty => ResponsiveGrid(
              columns: GridPresets.features,
              minItemWidth: 260,
              children: [for (final p in value) ProductCard(product: p)],
            ),
            AsyncData() => const SizedBox.shrink(),
            AsyncError(:final error) => ErrorView(
              error: error,
              onRetry: () => ref.invalidate(productsProvider),
            ),
            _ => const LoadingView(label: 'Loading featured products'),
          },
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
