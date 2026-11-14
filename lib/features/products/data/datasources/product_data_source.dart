/// Raw catalogue data source (JSON-shaped maps). Implemented by the local
/// demo source now and by an HTTP (Dio) source once a backend exists.
abstract interface class ProductDataSource {
  Future<List<Map<String, dynamic>>> fetchCategories();

  Future<List<Map<String, dynamic>>> fetchProducts();
}
