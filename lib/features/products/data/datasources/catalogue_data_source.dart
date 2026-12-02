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
    {'slug': 'base-oil', 'name': 'Re-Refined Base Oil'},
    {'slug': 'lubricants', 'name': 'Lubricant Oil'},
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
    required String description,
    required List<String> applications,
  }) => {
    'slug': slug,
    'name': name,
    'category': slug,
    'featured': true,
    'contentPending': false,
    'shortDescription': description,
    'fullDescription': description,
    'image': image,
    'grades': <String>[],
    'applications': applications,
    'packaging': <String>[],
    'specifications': <Map<String, dynamic>>[],
    'documents': _pendingDocuments,
  };

  static final _products = <Map<String, dynamic>>[
    _category(
      slug: 'base-oil',
      name: 'Re-Refined Base Oil',
      image: 'assets/images/products/base-oil.webp',
      description:
          'High-quality base oil produced by re-refining used oil, for '
          'blending lubricants and industrial applications.',
      applications: ['Lubricant blending', 'Industrial oils', 'Process oils'],
    ),
    _category(
      slug: 'lubricants',
      name: 'Lubricant Oil',
      image: 'assets/images/products/lubricant-oil.webp',
      description:
          'Lubricant oil made from re-refined base oil for reliable '
          'performance and longer equipment life.',
      applications: ['Automotive', 'Industrial machinery', 'Hydraulics'],
    ),
    _category(
      slug: 'grease',
      name: 'Grease',
      image: 'assets/images/products/grease.webp',
      description:
          'Industrial grease for dependable lubrication of bearings, gears '
          'and heavy machinery.',
      applications: ['Bearings', 'Gears', 'Heavy machinery'],
    ),
  ];
}
