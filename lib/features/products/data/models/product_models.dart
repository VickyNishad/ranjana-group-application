import '../../domain/entities/product.dart';

/// JSON mapping for catalogue data. The local demo source and a future
/// API share this format, so swapping sources needs no mapping changes.
///
/// Throws [FormatException] on malformed input; the repository converts
/// that into a typed failure.
abstract final class ProductJson {
  static ProductCategory categoryFromJson(Map<String, dynamic> json) =>
      ProductCategory(
        slug: _string(json, 'slug'),
        name: _string(json, 'name'),
        description: _optString(json, 'description') ?? '',
      );

  static Product productFromJson(Map<String, dynamic> json) => Product(
    slug: _string(json, 'slug'),
    name: _string(json, 'name'),
    categorySlug: _string(json, 'category'),
    shortDescription: _optString(json, 'shortDescription') ?? '',
    fullDescription: _optString(json, 'fullDescription') ?? '',
    imageUrl: _optString(json, 'image'),
    imageAlt: _optString(json, 'imageAlt'),
    grades: _stringList(json, 'grades'),
    applications: _stringList(json, 'applications'),
    packaging: _stringList(json, 'packaging'),
    specifications: [
      for (final row in _mapList(json, 'specifications'))
        SpecRow(
          property: _string(row, 'property'),
          unit: _optString(row, 'unit'),
          testMethod: _optString(row, 'testMethod'),
          typicalValue: _optString(row, 'typicalValue'),
        ),
    ],
    documents: [
      for (final doc in _mapList(json, 'documents'))
        ProductDocument(
          type: _documentType(_string(doc, 'type')),
          url: _optString(doc, 'url'),
        ),
    ],
    isFeatured: json['featured'] == true,
    isDemo: json['demo'] == true,
    isContentPending: json['contentPending'] == true,
  );

  static String _string(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v is String && v.trim().isNotEmpty) return v;
    throw FormatException('Missing or invalid "$key"', json.toString());
  }

  static String? _optString(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is String) return v.trim().isEmpty ? null : v;
    throw FormatException('Invalid "$key"', json.toString());
  }

  static List<String> _stringList(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return const [];
    if (v is List && v.every((e) => e is String)) return List.unmodifiable(v);
    throw FormatException('Invalid "$key"', json.toString());
  }

  static List<Map<String, dynamic>> _mapList(
    Map<String, dynamic> json,
    String key,
  ) {
    final v = json[key];
    if (v == null) return const [];
    if (v is List && v.every((e) => e is Map<String, dynamic>)) {
      return v.cast<Map<String, dynamic>>();
    }
    throw FormatException('Invalid "$key"', json.toString());
  }

  static DocumentType _documentType(String code) =>
      switch (code.toUpperCase()) {
        'TDS' => DocumentType.tds,
        'SDS' => DocumentType.sds,
        _ => throw FormatException('Unknown document type "$code"'),
      };
}
