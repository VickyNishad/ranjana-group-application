import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/features/products/domain/entities/product_query.dart';
import 'package:ranjana_group/features/products/domain/usecases/catalogue_rules.dart';

import 'product_test_data.dart';

void main() {
  group('ProductQuery', () {
    test('parses URL parameters and ignores blanks', () {
      expect(
        ProductQuery.fromParameters({'category': 'x', 'q': ' oil '}),
        const ProductQuery(categorySlug: 'x', search: 'oil'),
      );
      expect(
        ProductQuery.fromParameters({'category': '  ', 'q': ''}),
        ProductQuery.empty,
      );
    });

    test('round-trips to URL parameters, omitting empty values', () {
      expect(ProductQuery.empty.toParameters(), isEmpty);
      expect(
        const ProductQuery(categorySlug: 'c', search: 's').toParameters(),
        {'category': 'c', 'q': 's'},
      );
    });

    test('withCategory / withSearch keep the other field', () {
      const q = ProductQuery(categorySlug: 'c', search: 's');
      expect(q.withCategory(null), const ProductQuery(search: 's'));
      expect(
        q.withSearch('  t '),
        const ProductQuery(categorySlug: 'c', search: 't'),
      );
    });
  });

  group('CatalogueRules.filter', () {
    final products = [
      testProduct('alpha', category: 'cat-a', grades: ['G-100']),
      testProduct('beta', category: 'cat-b', applications: ['Hydraulic use']),
      testProduct('gamma', category: 'cat-a', name: 'Gamma Base'),
    ];

    test('empty query returns everything in order', () {
      expect(
        CatalogueRules.filter(products, ProductQuery.empty).map((p) => p.slug),
        ['alpha', 'beta', 'gamma'],
      );
    });

    test('filters by category', () {
      expect(
        CatalogueRules.filter(
          products,
          const ProductQuery(categorySlug: 'cat-a'),
        ).map((p) => p.slug),
        ['alpha', 'gamma'],
      );
    });

    test('search is case-insensitive across name, grades and applications', () {
      List<String> search(String s) => CatalogueRules.filter(
        products,
        ProductQuery(search: s),
      ).map((p) => p.slug).toList();

      expect(search('GAMMA base'), ['gamma']);
      expect(search('g-100'), ['alpha']);
      expect(search('hydraulic'), ['beta']);
      expect(search('nothing-matches'), isEmpty);
      // Short terms match word starts only.
      expect(search('gamma b'), ['gamma']);
      expect(search('a'), ['alpha']); // not every word containing 'a'
    });

    test('combines category and search', () {
      expect(
        CatalogueRules.filter(
          products,
          const ProductQuery(categorySlug: 'cat-b', search: 'gamma'),
        ),
        isEmpty,
      );
    });

    test('unknown category yields no results', () {
      expect(
        CatalogueRules.filter(
          products,
          const ProductQuery(categorySlug: 'zzz'),
        ),
        isEmpty,
      );
    });
  });

  group('CatalogueRules.related', () {
    final products = [
      testProduct('a1', category: 'a'),
      testProduct('b1', category: 'b'),
      testProduct('a2', category: 'a'),
      testProduct('a3', category: 'a'),
      testProduct('b2', category: 'b'),
    ];

    test('excludes self, prefers same category, respects limit', () {
      final related = CatalogueRules.related(products, products.first);
      expect(related.map((p) => p.slug), ['a2', 'a3', 'b1']);
    });

    test('falls back to other categories when needed', () {
      final related = CatalogueRules.related(products, products[1], limit: 4);
      expect(related.map((p) => p.slug), ['b2', 'a1', 'a2', 'a3']);
    });
  });

  group('CatalogueRules.featured', () {
    test('returns flagged products', () {
      final products = [testProduct('x'), testProduct('y', featured: true)];
      expect(CatalogueRules.featured(products).map((p) => p.slug), ['y']);
    });

    test('falls back to first items when none are flagged', () {
      final products = List.generate(5, (i) => testProduct('p$i'));
      expect(CatalogueRules.featured(products).length, 3);
    });
  });
}
