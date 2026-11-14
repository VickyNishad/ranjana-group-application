import 'product_data_source.dart';

/// ===========================================================================
/// RANJANA GROUP PRODUCT CATALOGUE
///
/// Product categories SUPPLIED BY RANJANA GROUP: Base Oil, Lubricants,
/// Grease. Each category is currently one catalogue entry (its page is
/// `/products/<slug>`); individual grades/products can be added later.
///
/// Everything beyond the names is NOT YET SUPPLIED and is flagged
/// `contentPending: true`, so the UI marks it as a placeholder:
/// * descriptions are neutral "to be supplied" text,
/// * grades, specifications, applications and packaging are empty,
/// * TDS/SDS documents have no file ("Document pending"),
/// * images are SAMPLE stock photos (see assets/images/sample/CREDITS.md).
///
/// Do not add technical values, grades or claims unless supplied and
/// verified by Ranjana Group.
/// ===========================================================================
class CatalogueProductDataSource implements ProductDataSource {
  const CatalogueProductDataSource();

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async => _categories;

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() async => _products;

  static const _categories = <Map<String, dynamic>>[
    {'slug': 'base-oil', 'name': 'Base Oil'},
    {'slug': 'lubricants', 'name': 'Lubricants'},
    {'slug': 'grease', 'name': 'Grease'},
  ];

  static const _pendingDocuments = [
    {'type': 'TDS'},
    {'type': 'SDS'},
  ];

  static Map<String, dynamic> _category({
    required String slug,
    required String name,
    required String image,
  }) => {
    'slug': slug,
    'name': name,
    'category': slug,
    'featured': true,
    'contentPending': true,
    'shortDescription':
        '$name product details to be supplied by Ranjana Group.',
    'fullDescription':
        'Detailed information for $name — product description, available '
        'grades, technical specifications, applications and packaging '
        'options — will be published here once supplied by Ranjana Group.',
    'image': image,
    'grades': <String>[],
    'applications': <String>[],
    'packaging': <String>[],
    'specifications': <Map<String, dynamic>>[],
    'documents': _pendingDocuments,
  };

  static final _products = <Map<String, dynamic>>[
    _category(
      slug: 'base-oil',
      name: 'Base Oil',
      image: 'assets/images/sample/base-oil.jpg',
    ),
    _category(
      slug: 'lubricants',
      name: 'Lubricants',
      image: 'assets/images/sample/lubricants.jpg',
    ),
    _category(
      slug: 'grease',
      name: 'Grease',
      image: 'assets/images/sample/grease.jpg',
    ),
  ];
}
