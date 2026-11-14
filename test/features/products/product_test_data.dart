import 'dart:async';

import 'package:dio/dio.dart';
import 'package:ranjana_group/features/products/data/datasources/product_data_source.dart';
import 'package:ranjana_group/features/products/domain/entities/product.dart';

/// Small deterministic catalogue for unit tests (independent of demo data).
Product testProduct(
  String slug, {
  String category = 'cat-a',
  String name = '',
  List<String> grades = const [],
  List<String> applications = const [],
  bool featured = false,
}) => Product(
  slug: slug,
  name: name.isEmpty ? slug : name,
  categorySlug: category,
  shortDescription: 'Short $slug',
  fullDescription: 'Full description of $slug',
  grades: grades,
  applications: applications,
  isFeatured: featured,
);

Map<String, dynamic> productJson(String slug, {String category = 'cat-a'}) => {
  'slug': slug,
  'name': 'Product $slug',
  'category': category,
  'shortDescription': 'Short',
  'fullDescription': 'Full',
};

/// Data source returning fixed maps, or throwing [error] if provided.
class FakeProductDataSource implements ProductDataSource {
  FakeProductDataSource({
    this.categories = const [],
    this.products = const [],
    this.error,
  });

  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> products;
  Object? error;
  int productFetches = 0;

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    if (error != null) throw error!;
    return categories;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    productFetches++;
    if (error != null) throw error!;
    return products;
  }
}

/// Data source whose product fetch never completes until [complete] is
/// called — used to test loading states.
class PendingProductDataSource implements ProductDataSource {
  final _completer = Completer<List<Map<String, dynamic>>>();

  void complete(List<Map<String, dynamic>> data) => _completer.complete(data);

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async => const [];

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() => _completer.future;
}

DioException connectionError() => DioException(
  requestOptions: RequestOptions(path: '/products'),
  type: DioExceptionType.connectionError,
);
