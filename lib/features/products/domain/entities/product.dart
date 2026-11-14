/// Product catalogue entities (pure Dart, no Flutter / JSON concerns).
library;

/// A product category, e.g. a family of refined oil products.
class ProductCategory {
  const ProductCategory({
    required this.slug,
    required this.name,
    required this.description,
  });

  final String slug;
  final String name;
  final String description;

  @override
  bool operator ==(Object other) =>
      other is ProductCategory && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}

/// One row of a technical specification table. Null fields render as
/// placeholders — values are never guessed.
class SpecRow {
  const SpecRow({
    required this.property,
    this.unit,
    this.testMethod,
    this.typicalValue,
  });

  final String property;
  final String? unit;
  final String? testMethod;
  final String? typicalValue;
}

enum DocumentType {
  tds('TDS', 'Technical Data Sheet'),
  sds('SDS', 'Safety Data Sheet');

  const DocumentType(this.code, this.label);
  final String code;
  final String label;
}

/// A downloadable product document. [url] is null until the real file is
/// supplied; the UI then shows "Document pending" instead of a link.
class ProductDocument {
  const ProductDocument({required this.type, this.url});

  final DocumentType type;
  final String? url;

  bool get isAvailable => url != null;
}

class Product {
  const Product({
    required this.slug,
    required this.name,
    required this.categorySlug,
    required this.shortDescription,
    required this.fullDescription,
    this.imageUrl,
    this.imageAlt,
    this.grades = const [],
    this.specifications = const [],
    this.applications = const [],
    this.packaging = const [],
    this.documents = const [],
    this.isFeatured = false,
    this.isDemo = false,
    this.isContentPending = false,
  });

  /// URL-safe identifier used in `/products/<slug>`.
  final String slug;
  final String name;
  final String categorySlug;
  final String shortDescription;
  final String fullDescription;

  /// Asset path or URL. Null renders a labelled image placeholder.
  final String? imageUrl;

  /// Alt text describing what the image actually shows.
  final String? imageAlt;
  final List<String> grades;
  final List<SpecRow> specifications;
  final List<String> applications;
  final List<String> packaging;
  final List<ProductDocument> documents;
  final bool isFeatured;

  /// True for sample catalogue entries; UI must label them DEMO DATA.
  final bool isDemo;

  /// Real product/category whose details (description, grades,
  /// specifications, applications, packaging) are not yet supplied. The UI
  /// marks those details as placeholders.
  final bool isContentPending;

  @override
  bool operator ==(Object other) => other is Product && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}
