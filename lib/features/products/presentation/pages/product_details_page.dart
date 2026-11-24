import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/seo/page_meta.dart';
import '../../../../core/seo/seo_page.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/breadcrumbs.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../enquiry/domain/enquiry_request.dart';
import '../../../enquiry/presentation/widgets/enquiry_dialog.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/catalogue_rules.dart';
import '../providers/product_providers.dart';
import '../widgets/grade_chips.dart';
import '../widgets/product_card.dart';
import '../widgets/product_documents.dart';
import '../widgets/product_image.dart';
import '../widgets/specifications_table.dart';

/// `/products/<slug>` — loads the product and shows loading, not-found,
/// error or the full detail view.
class ProductDetailsPage extends ConsumerWidget {
  const ProductDetailsPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productBySlugProvider(slug));
    return switch (product) {
      AsyncData(:final value) => _ProductView(product: value),
      AsyncError(:final error) when error is NotFoundFailure =>
        _ProductNotFound(slug: slug),
      AsyncError(:final error) => SitePage(
        sections: [
          ErrorView(
            error: error,
            onRetry: () => ref.invalidate(productsProvider),
          ),
        ],
      ),
      _ => const SitePage(sections: [LoadingView(label: 'Loading product')]),
    };
  }
}

class _ProductNotFound extends StatelessWidget {
  const _ProductNotFound({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return SeoPage(
      meta: PageMeta(
        title: 'Product Not Found',
        description:
            'The requested product could not be found in the '
            'Ranjana Group product catalogue.',
        path: AppRoutes.productPath(slug),
        noIndex: true,
      ),
      child: SitePage(
        sections: [
          SiteSection(
            reveal: false,
            child: EmptyView(
              title: 'Product not found',
              message:
                  'This product does not exist or may have been renamed. '
                  'Browse the catalogue to find what you need.',
              action: FilledButton(
                onPressed: () => context.go(AppRoutes.products.path),
                child: const Text('View All Products'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductView extends ConsumerWidget {
  const _ProductView({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedProductsProvider(product)).value ?? [];

    return SeoPage(
      meta: PageMeta(
        title: product.name,
        description: product.shortDescription,
        path: AppRoutes.productPath(product.slug),
      ),
      child: SitePage(
        sections: [
          _ProductHero(product: product),
          SiteSection(
            semanticLabel: 'Product overview',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                  eyebrow: 'Overview',
                  title: 'Product description',
                ),
                const SizedBox(height: AppSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.readingWidth,
                  ),
                  child: Text(
                    product.fullDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
          SiteSection(
            tone: SectionTone.grey,
            semanticLabel: 'Technical specifications',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(
                  eyebrow: 'Technical Data',
                  title: 'Technical specifications',
                  // Only explain "Pending" when a table is actually shown.
                  intro: product.specifications.isEmpty
                      ? null
                      : '"${SpecificationsTable.pending}" marks values '
                            'awaiting verified data sheets.',
                  trailing: product.isDemo
                      ? const PlaceholderNotice.demo()
                      : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                SpecificationsTable(rows: product.specifications),
              ],
            ),
          ),
          SiteSection(
            semanticLabel: 'Applications and packaging',
            child: ResponsiveGrid(
              columns: const ResponsiveValue(mobile: 1, tablet: 2),
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.xl,
              children: [
                _ListBlock(
                  title: 'Applications',
                  icon: Icons.settings_suggest_outlined,
                  items: product.applications,
                ),
                _ListBlock(
                  title: 'Packaging options',
                  icon: Icons.inventory_2_outlined,
                  items: product.packaging,
                ),
              ],
            ),
          ),
          SiteSection(
            tone: SectionTone.grey,
            semanticLabel: 'Documents',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                  eyebrow: 'Downloads',
                  title: 'TDS & SDS documents',
                ),
                const SizedBox(height: AppSpacing.lg),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ProductDocuments(documents: product.documents),
                ),
              ],
            ),
          ),
          if (related.isNotEmpty)
            SiteSection(
              semanticLabel: 'Related products',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(
                    eyebrow: 'Explore More',
                    title: 'Related products',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ResponsiveGrid(
                    columns: GridPresets.features,
                    minItemWidth: 260,
                    children: [
                      for (final p in related) ProductCard(product: p),
                    ],
                  ),
                ],
              ),
            ),
          CtaBand(
            title: 'Interested in ${product.name}?',
            body:
                'Tell us the grade, quantity, packaging and delivery location '
                'you need, and our team will respond with a quotation.',
            primaryLabel: 'Request a Quote',
            primaryPath: AppRoutes.contactPath(product: product.slug),
            secondaryLabel: 'View All Products',
            secondaryPath: AppRoutes.products.path,
            semanticLabel: 'Product enquiry',
          ),
        ],
      ),
    );
  }
}

class _ProductHero extends ConsumerWidget {
  const _ProductHero({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final category = CatalogueRules.distinctCategoryLabel(
      product,
      ref.watch(categoryNameProvider(product.categorySlug)),
    );
    final tds = product.documents
        .where((d) => d.type == DocumentType.tds)
        .firstOrNull;

    return SiteSection(
      tone: SectionTone.grey,
      reveal: false,
      verticalScale: 0.75,
      semanticLabel: 'Product summary',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Breadcrumbs(
            crumbs: [
              Crumb('Home', AppRoutes.home.path),
              Crumb('Products', AppRoutes.products.path),
              // Skip the category crumb when it would repeat the name.
              if (category != null)
                Crumb(
                  category,
                  AppRoutes.productsPath({'category': product.categorySlug}),
                ),
              Crumb(product.name),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SplitLayout(
            startFlex: 5,
            endFlex: 6,
            crossAxisAlignment: CrossAxisAlignment.start,
            endFirstWhenStacked: true,
            start: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(AppSpacing.radiusMd),
              ),
              child: ProductImage(product: product, aspectRatio: 4 / 3),
            ),
            end: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      (category ?? 'Product category').toUpperCase(),
                      style: text.labelSmall,
                    ),
                    if (product.isDemo) const PlaceholderNotice.demo(),
                    if (product.isContentPending) const PlaceholderNotice(),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  container: true,
                  header: true,
                  child: Text(product.name, style: text.headlineLarge),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(product.shortDescription, style: text.bodyLarge),
                if (product.grades.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('AVAILABLE GRADES', style: text.labelSmall),
                  const SizedBox(height: AppSpacing.xs),
                  GradeChips(grades: product.grades),
                ] else if (product.isContentPending) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('AVAILABLE GRADES', style: text.labelSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Grades to be supplied by Ranjana Group.',
                    key: const Key('grades-pending'),
                    style: text.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    FilledButton(
                      onPressed: () => showEnquiryDialog(
                        context,
                        type: RequestType.quote,
                        productSlug: product.slug,
                      ),
                      child: const Text('Request a Quote'),
                    ),
                    if (tds != null)
                      OutlinedButton.icon(
                        onPressed: tds.isAvailable
                            ? () => openExternalUrl(tds.url!)
                            : null,
                        icon: const Icon(Icons.download),
                        label: Text(
                          tds.isAvailable ? 'Download TDS' : 'TDS pending',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ListBlock extends StatelessWidget {
  const _ListBlock({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.accentText),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                container: true,
                header: true,
                child: Text(title, style: text.headlineSmall),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          Text('To be confirmed.', style: text.bodyMedium)
        else
          for (final item in items)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 9),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(width: 6, height: 6),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(item, style: text.bodyMedium)),
                ],
              ),
            ),
      ],
    );
  }
}
