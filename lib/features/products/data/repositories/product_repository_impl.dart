import '../../../../core/errors/failure.dart';
import '../../../../core/errors/guard.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_data_source.dart';
import '../models/product_models.dart';

/// Maps raw data-source output to entities and every exception to a typed
/// [Failure]. Products are cached after the first successful load.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._source);

  final ProductDataSource _source;
  List<Product>? _productCache;

  @override
  Future<Result<List<ProductCategory>>> getCategories() =>
      guardResult(() async {
        final raw = await _source.fetchCategories();
        return raw.map(ProductJson.categoryFromJson).toList(growable: false);
      });

  @override
  Future<Result<List<Product>>> getProducts() => guardResult(() async {
    return _productCache ??= (await _source.fetchProducts())
        .map(ProductJson.productFromJson)
        .toList(growable: false);
  });

  @override
  Future<Result<Product>> getProductBySlug(String slug) async {
    final all = await getProducts();
    return switch (all) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _find(value, slug),
    };
  }

  Result<Product> _find(List<Product> products, String slug) {
    for (final p in products) {
      if (p.slug == slug) return Ok(p);
    }
    return Err(NotFoundFailure('No product with slug "$slug"'));
  }
}
