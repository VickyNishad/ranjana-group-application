import '../../../../core/errors/result.dart';
import '../entities/product.dart';

/// Catalogue data contract. The presentation layer depends only on this;
/// the demo local source can be swapped for an API without UI changes.
abstract interface class ProductRepository {
  Future<Result<List<ProductCategory>>> getCategories();

  Future<Result<List<Product>>> getProducts();

  /// Returns `Err(NotFoundFailure)` for unknown slugs.
  Future<Result<Product>> getProductBySlug(String slug);
}
