import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/core/errors/failure.dart';
import 'package:ranjana_group/core/errors/result.dart';
import 'package:ranjana_group/features/achievements/presentation/content/achievements_content.dart';
import 'package:ranjana_group/features/products/data/datasources/catalogue_data_source.dart';
import 'package:ranjana_group/features/products/data/models/product_models.dart';
import 'package:ranjana_group/features/products/data/repositories/product_repository_impl.dart';
import 'package:ranjana_group/features/products/domain/entities/product.dart';

import 'product_test_data.dart';

void main() {
  group('ProductJson', () {
    test('parses a full product', () {
      final p = ProductJson.productFromJson({
        ...productJson('x'),
        'grades': ['G1'],
        'specifications': [
          {'property': 'Flash point', 'unit': '°C'},
        ],
        'documents': [
          {'type': 'tds', 'url': 'https://example.invalid/tds.pdf'},
          {'type': 'SDS'},
        ],
        'featured': true,
        'demo': true,
      });
      expect(p.slug, 'x');
      expect(p.grades, ['G1']);
      expect(p.specifications.single.unit, '°C');
      expect(p.specifications.single.typicalValue, isNull);
      expect(p.documents.first.type, DocumentType.tds);
      expect(p.documents.first.isAvailable, isTrue);
      expect(p.documents.last.isAvailable, isFalse);
      expect(p.isFeatured && p.isDemo, isTrue);
    });

    test('blank optional strings become null', () {
      final p = ProductJson.productFromJson({
        ...productJson('x'),
        'image': '  ',
      });
      expect(p.imageUrl, isNull);
    });

    test('rejects missing required fields and bad types', () {
      expect(
        () => ProductJson.productFromJson({'slug': 'x'}),
        throwsFormatException,
      );
      expect(
        () =>
            ProductJson.productFromJson({...productJson('x'), 'grades': 'G1'}),
        throwsFormatException,
      );
      expect(
        () => ProductJson.productFromJson({
          ...productJson('x'),
          'documents': [
            {'type': 'PDF'},
          ],
        }),
        throwsFormatException,
      );
    });
  });

  group('ProductRepositoryImpl', () {
    test('returns products and caches them', () async {
      final source = FakeProductDataSource(
        products: [productJson('a'), productJson('b')],
      );
      final repo = ProductRepositoryImpl(source);
      expect((await repo.getProducts()).getOrThrow().length, 2);
      await repo.getProducts();
      expect(source.productFetches, 1);
    });

    test('finds a product by slug', () async {
      final repo = ProductRepositoryImpl(
        FakeProductDataSource(products: [productJson('a'), productJson('b')]),
      );
      expect((await repo.getProductBySlug('b')).getOrThrow().slug, 'b');
    });

    test('unknown slug is a NotFoundFailure', () async {
      final repo = ProductRepositoryImpl(
        FakeProductDataSource(products: [productJson('a')]),
      );
      final result = await repo.getProductBySlug('missing');
      expect(result, isA<Err<Product>>());
      expect((result as Err).failure, isA<NotFoundFailure>());
    });

    test('network errors map to NetworkFailure', () async {
      final repo = ProductRepositoryImpl(
        FakeProductDataSource(error: connectionError()),
      );
      final result = await repo.getProducts();
      expect((result as Err).failure, isA<NetworkFailure>());
      final bySlug = await repo.getProductBySlug('a');
      expect((bySlug as Err).failure, isA<NetworkFailure>());
    });

    test('malformed data maps to UnexpectedFailure (no crash)', () async {
      final repo = ProductRepositoryImpl(
        FakeProductDataSource(
          products: [
            {'slug': 'broken'},
          ],
        ),
      );
      expect(
        (await repo.getProducts() as Err).failure,
        isA<UnexpectedFailure>(),
      );
    });

    test('failed loads are not cached', () async {
      final source = FakeProductDataSource(error: connectionError());
      final repo = ProductRepositoryImpl(source);
      await repo.getProducts();
      await repo.getProducts();
      expect(source.productFetches, 2);
    });
  });

  group('Ranjana Group catalogue content rules', () {
    late List<Product> products;
    late List<ProductCategory> categories;

    setUpAll(() async {
      final repo = ProductRepositoryImpl(const CatalogueProductDataSource());
      products = (await repo.getProducts()).getOrThrow();
      categories = (await repo.getCategories()).getOrThrow();
    });

    test('exactly the three supplied categories, in order', () {
      expect(products.map((p) => p.name), ['Base Oil', 'Lubricants', 'Grease']);
      expect(products.map((p) => p.slug), ['base-oil', 'lubricants', 'grease']);
      expect(categories.map((c) => c.name), [
        'Base Oil',
        'Lubricants',
        'Grease',
      ]);
    });

    test('achievement count matches the supplied categories', () {
      expect(categories.length, AchievementsContent.productCategoriesCount);
    });

    test('no demo entries remain', () {
      expect(products.any((p) => p.isDemo), isFalse);
      expect(products.any((p) => p.name.startsWith('Demo')), isFalse);
    });

    test('details are pending — nothing technical is invented', () {
      for (final p in products) {
        expect(p.isContentPending, isTrue, reason: p.slug);
        expect(p.grades, isEmpty, reason: p.slug);
        expect(p.specifications, isEmpty, reason: p.slug);
        expect(p.applications, isEmpty, reason: p.slug);
        expect(p.packaging, isEmpty, reason: p.slug);
        expect(p.documents.every((d) => !d.isAvailable), isTrue);
        expect(p.shortDescription, contains('to be supplied'));
      }
    });

    test('images are registered sample photos (tagged SAMPLE in the UI)', () {
      for (final p in products) {
        final image = SiteImages.byAsset(p.imageUrl!);
        expect(image, isNotNull, reason: p.slug);
        expect(image!.isSample, isTrue, reason: p.slug);
      }
    });

    test('every product belongs to a known category', () {
      final slugs = categories.map((c) => c.slug).toSet();
      for (final p in products) {
        expect(slugs, contains(p.categorySlug), reason: p.slug);
      }
    });
  });
}
