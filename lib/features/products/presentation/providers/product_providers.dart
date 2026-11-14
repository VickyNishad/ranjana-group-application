import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/catalogue_data_source.dart';
import '../../data/datasources/product_data_source.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_query.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/catalogue_rules.dart';

/// Data source binding. Swap `CatalogueProductDataSource` for an API source here
/// (single line) when the backend exists.
final productDataSourceProvider = Provider<ProductDataSource>(
  (ref) => const CatalogueProductDataSource(),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productDataSourceProvider)),
);

/// All products. Errors surface as typed `Failure`s via AsyncValue.error.
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final result = await ref.watch(productRepositoryProvider).getProducts();
  return result.getOrThrow();
});

final categoriesProvider = FutureProvider<List<ProductCategory>>((ref) async {
  final result = await ref.watch(productRepositoryProvider).getCategories();
  return result.getOrThrow();
});

/// One product by slug; errors with `NotFoundFailure` for unknown slugs.
final productBySlugProvider = FutureProvider.family<Product, String>((
  ref,
  slug,
) async {
  final result = await ref
      .watch(productRepositoryProvider)
      .getProductBySlug(slug);
  return result.getOrThrow();
});

/// Products matching a catalogue query.
final filteredProductsProvider =
    Provider.family<AsyncValue<List<Product>>, ProductQuery>(
      (ref, query) => ref
          .watch(productsProvider)
          .whenData((all) => CatalogueRules.filter(all, query)),
    );

final featuredProductsProvider = Provider<AsyncValue<List<Product>>>(
  (ref) => ref.watch(productsProvider).whenData(CatalogueRules.featured),
);

final relatedProductsProvider =
    Provider.family<AsyncValue<List<Product>>, Product>(
      (ref, product) => ref
          .watch(productsProvider)
          .whenData((all) => CatalogueRules.related(all, product)),
    );

/// Category name lookup (falls back to the slug while loading).
final categoryNameProvider = Provider.family<String, String>((ref, slug) {
  final categories = ref.watch(categoriesProvider).value ?? const [];
  for (final c in categories) {
    if (c.slug == slug) return c.name;
  }
  return slug;
});
