import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/usecases/catalogue_rules.dart';
import '../providers/product_providers.dart';
import '../widgets/catalogue_filters.dart';
import '../widgets/product_card.dart';

/// Catalogue listing. Filter state lives in the URL
/// (`/products?category=…&q=…`) so filtered views are shareable and
/// survive reloads; search filters live as you type and syncs the URL
/// after a short pause.
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, this.query = ProductQuery.empty});

  /// Filter parsed from the current URL.
  final ProductQuery query;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  static const _urlSyncDelay = Duration(milliseconds: 400);

  late final TextEditingController _search = TextEditingController(
    text: widget.query.search,
  );
  Timer? _urlSync;

  @override
  void didUpdateWidget(ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // URL changed externally (back/forward, shared link): reflect it.
    final urlSearch = widget.query.search;
    if (urlSearch != oldWidget.query.search &&
        urlSearch != _search.text.trim()) {
      _search.text = urlSearch;
    }
  }

  @override
  void dispose() {
    _urlSync?.cancel();
    _search.dispose();
    super.dispose();
  }

  ProductQuery get _currentQuery => widget.query.withSearch(_search.text);

  void _goTo(ProductQuery query, {bool addHistory = true}) {
    final path = AppRoutes.productsPath(query.toParameters());
    if (addHistory) {
      context.go(path);
    } else {
      // Typing should not create a browser-history entry per keystroke.
      Router.neglect(context, () => context.go(path));
    }
  }

  void _onSearchChanged(String _) {
    setState(() {}); // live filtering
    _urlSync?.cancel();
    _urlSync = Timer(_urlSyncDelay, () {
      if (mounted) _goTo(_currentQuery, addHistory: false);
    });
  }

  void _onCategory(String? slug) {
    _urlSync?.cancel();
    _goTo(_currentQuery.withCategory(slug));
  }

  void _clearFilters() {
    _urlSync?.cancel();
    _search.clear();
    _goTo(ProductQuery.empty);
  }

  @override
  Widget build(BuildContext context) {
    final query = _currentQuery;
    final results = ref.watch(filteredProductsProvider(query));
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final allProducts = ref.watch(productsProvider).value ?? const <Product>[];
    // Hide the category filter while it would only duplicate the list (each
    // category = one entry), unless a category is already selected via URL.
    final showFilter =
        CatalogueRules.hasMultiProductCategory(allProducts) ||
        query.categorySlug != null;
    final bp = context.breakpoint;

    final searchField = ProductSearchField(
      controller: _search,
      onChanged: _onSearchChanged,
    );
    final resultsView = _Results(
      results: results,
      onClear: _clearFilters,
      onRetry: () => ref.invalidate(productsProvider),
      hasFilters: !query.isEmpty,
    );

    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.storageTanks,
          eyebrow: 'Product Catalogue',
          title: AppRoutes.products.title,
          intro:
              'Refined oil products with grades, technical specifications, '
              'applications, packaging options and TDS/SDS documents.',
        ),
        SiteSection(
          reveal: false,
          verticalScale: 0.75,
          semanticLabel: 'Product catalogue',
          child: bp.isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 260,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          searchField,
                          if (showFilter) ...[
                            const SizedBox(height: AppSpacing.xl),
                            CategoryFilter.sidebar(
                              categories: categories,
                              selected: query.categorySlug,
                              onSelected: _onCategory,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(child: resultsView),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    searchField,
                    if (showFilter) ...[
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: bp.isTablet
                            ? CategoryFilter.chips(
                                categories: categories,
                                selected: query.categorySlug,
                                onSelected: _onCategory,
                              )
                            : CategoryFilter.sheet(
                                categories: categories,
                                selected: query.categorySlug,
                                onSelected: _onCategory,
                              ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    resultsView,
                  ],
                ),
        ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.results,
    required this.onClear,
    required this.onRetry,
    required this.hasFilters,
  });

  final AsyncValue<List<Product>> results;
  final VoidCallback onClear;
  final VoidCallback onRetry;
  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return switch (results) {
      AsyncData(:final value) when value.isEmpty => EmptyView(
        title: 'No products found',
        message: hasFilters
            ? 'No products match your search or category. Try different '
                  'terms or clear the filters.'
            : 'The product catalogue is being prepared.',
        action: hasFilters
            ? OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear filters'),
              )
            : null,
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  'Showing ${value.length} '
                  '${value.length == 1 ? 'result' : 'results'}',
                  style: text.bodyMedium,
                ),
              ),
              if (value.any((p) => p.isDemo)) const PlaceholderNotice.demo(),
              if (value.any((p) => p.isContentPending))
                const PlaceholderNotice(),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ResponsiveGrid(
            columns: GridPresets.products,
            minItemWidth: 260,
            children: [for (final p in value) ProductCard(product: p)],
          ),
        ],
      ),
      AsyncError(:final error) => ErrorView(error: error, onRetry: onRetry),
      _ => const LoadingView(label: 'Loading products'),
    };
  }
}
