import 'product_data_source.dart';

/// ===========================================================================
/// DEMO DATA — NOT REAL RANJANA GROUP PRODUCTS.
///
/// Actual product names, grades, specifications, applications, packaging
/// and documents have not been supplied. This sample catalogue exists only
/// to build and test the catalogue UI. Every entry is flagged `demo: true`
/// and is labelled "DEMO DATA" on screen.
///
/// Rules followed:
/// * Names are generic ("Demo Product A").
/// * Specification rows list common test-parameter NAMES only; every unit,
///   method and value is null and renders as a placeholder.
/// * Document URLs are null ("Document pending").
/// * Images are SAMPLE stock photos, tagged as such on screen.
///
/// Replace this file's data (or swap in an API data source) when real
/// catalogue data is available.
/// ===========================================================================
class DemoProductDataSource implements ProductDataSource {
  const DemoProductDataSource();

  @override
  Future<List<Map<String, dynamic>>> fetchCategories() async => _categories;

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() async => _products;

  static const _placeholderSpecs = [
    {'property': 'Appearance'},
    {'property': 'Density at 15 °C'},
    {'property': 'Kinematic viscosity at 40 °C'},
    {'property': 'Flash point'},
    {'property': 'Pour point'},
    {'property': 'Water content'},
  ];

  static const _pendingDocuments = [
    {'type': 'TDS'},
    {'type': 'SDS'},
  ];

  static const _categories = <Map<String, dynamic>>[
    {
      'slug': 'demo-category-1',
      'name': 'Demo Category 1',
      'description': 'Sample category. Real category name pending.',
    },
    {
      'slug': 'demo-category-2',
      'name': 'Demo Category 2',
      'description': 'Sample category. Real category name pending.',
    },
  ];

  static Map<String, dynamic> _product(
    String letter,
    String category, {
    bool featured = false,
    bool tanksPhoto = false,
  }) => {
    'slug': 'demo-product-${letter.toLowerCase()}',
    'name': 'Demo Product $letter',
    'category': category,
    'demo': true,
    // SAMPLE stock photos (see assets/images/sample/CREDITS.md).
    'image': tanksPhoto
        ? 'assets/images/sample/steel-tanks.jpg'
        : 'assets/images/sample/used-drums.jpg',
    'imageAlt': tanksPhoto
        ? 'Stainless steel process tanks with railings'
        : 'Stacked used oil drums',
    'featured': featured,
    'shortDescription':
        'Sample product card. Real product name and description pending.',
    'fullDescription':
        'This is demonstration content used to preview the product page '
        'layout. The real product description, grades, technical '
        'specifications and documents will be provided by Ranjana Group.',
    'grades': ['Grade placeholder 1', 'Grade placeholder 2'],
    'applications': [
      'Application placeholder 1',
      'Application placeholder 2',
      'Application placeholder 3',
    ],
    'packaging': [
      'Packaging option placeholder 1',
      'Packaging option placeholder 2',
    ],
    'specifications': _placeholderSpecs,
    'documents': _pendingDocuments,
  };

  static final _products = <Map<String, dynamic>>[
    _product('A', 'demo-category-1', featured: true),
    _product('B', 'demo-category-1', featured: true, tanksPhoto: true),
    _product('C', 'demo-category-2', featured: true),
    _product('D', 'demo-category-2', tanksPhoto: true),
    _product('E', 'demo-category-1'),
  ];
}
