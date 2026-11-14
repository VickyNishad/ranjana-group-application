/// Catalogue filter state. Mirrors the listing URL:
/// `/products?category=<slug>&q=<search>`.
class ProductQuery {
  const ProductQuery({this.categorySlug, this.search = ''});

  /// Parses query parameters from a URL; blank values are ignored.
  factory ProductQuery.fromParameters(Map<String, String> params) {
    final category = params['category']?.trim();
    return ProductQuery(
      categorySlug: (category == null || category.isEmpty) ? null : category,
      search: params['q']?.trim() ?? '',
    );
  }

  static const empty = ProductQuery();

  final String? categorySlug;
  final String search;

  bool get isEmpty => categorySlug == null && search.isEmpty;

  ProductQuery withCategory(String? slug) =>
      ProductQuery(categorySlug: slug, search: search);

  ProductQuery withSearch(String text) =>
      ProductQuery(categorySlug: categorySlug, search: text.trim());

  /// Query parameters for the listing URL (empty values omitted).
  Map<String, String> toParameters() => {
    'category': ?categorySlug,
    if (search.isNotEmpty) 'q': search,
  };

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.categorySlug == categorySlug &&
      other.search == search;

  @override
  int get hashCode => Object.hash(categorySlug, search);

  @override
  String toString() => 'ProductQuery($categorySlug, "$search")';
}
