import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/seo/seo_page.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_request.dart';
import 'package:ranjana_group/features/products/presentation/providers/product_providers.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_image.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';
import 'product_test_data.dart';

const _desktop = Size(1280, 1000);
const _tall = Size(1280, 3000);
const _tablet = Size(768, 1024);
const _mobile = Size(375, 812);

int _cardCount(WidgetTester tester) =>
    find.byType(ProductCard).evaluate().length;

SeoPage _seo(WidgetTester tester) =>
    tester.widget<SeoPage>(find.byType(SeoPage).last);

/// Test-only catalogue with a multi-product category and full spec rows,
/// used to exercise filtering and the specification table.
final _fixtureSource = FakeProductDataSource(
  categories: [
    {'slug': 'cat-x', 'name': 'Category X'},
    {'slug': 'cat-y', 'name': 'Category Y'},
  ],
  products: [
    {
      ...productJson('item-one', category: 'cat-x'),
      'name': 'Item One',
      'specifications': [
        {'property': 'Property P'},
      ],
    },
    {...productJson('item-two', category: 'cat-x'), 'name': 'Item Two'},
    {...productJson('item-three', category: 'cat-y'), 'name': 'Item Three'},
  ],
);

Future<void> _open(
  WidgetTester tester,
  String location, {
  Size size = _tall,
  List<Override> overrides = const [],
}) async {
  setViewport(tester, size);
  await tester.pumpWidget(
    buildTestApp(location: location, overrides: overrides).app,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('products listing (Ranjana Group catalogue)', () {
    testWidgets('shows the three categories with their supplied details', (
      tester,
    ) async {
      await _open(tester, '/products');
      expect(find.text('Showing 3 results'), findsOneWidget);
      expect(_cardCount(tester), 3);
      for (final name in ['Re-Refine Base Oil', 'Lubricant Oil', 'Grease']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text(ProductCard.pendingTag), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ProductCard),
          matching: find.text(kBusinessDataPlaceholder),
        ),
        findsNothing,
      );
      // The catalogue itself is real (not demo); demo tags may appear
      // elsewhere on the page (e.g. dummy contact details in the footer).
      expect(
        find.descendant(
          of: find.byType(ProductCard),
          matching: find.text('DEMO DATA'),
        ),
        findsNothing,
      );
    });

    testWidgets('no redundant category filter (one entry per category)', (
      tester,
    ) async {
      await _open(tester, '/products');
      expect(find.text('CATEGORIES'), findsNothing);
      await _open(tester, '/products', size: _tablet);
      expect(find.byType(ChoiceChip), findsNothing);
      await _open(tester, '/products', size: _mobile);
      expect(find.byKey(const Key('category-sheet-button')), findsNothing);
    });

    testWidgets('category in URL still filters and offers a way back', (
      tester,
    ) async {
      final t = buildTestApp(location: '/products?category=grease');
      setViewport(tester, _tall);
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.text('Showing 1 result'), findsOneWidget);
      await tester.tap(find.text('All products'));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters, isEmpty);
      expect(find.text('Showing 3 results'), findsOneWidget);
    });

    testWidgets('search filters live, then syncs to URL keeping focus', (
      tester,
    ) async {
      setViewport(tester, _tall);
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('product-search'));
      await tester.enterText(field, 'grease');
      await tester.pump();
      expect(find.text('Showing 1 result'), findsOneWidget);
      expect(currentUri(t.router).queryParameters['q'], isNull);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters['q'], 'grease');
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(editable.controller.text, 'grease');
      expect(editable.focusNode.hasFocus, isTrue);
    });

    testWidgets('no matches shows empty state; clear filters resets', (
      tester,
    ) async {
      setViewport(tester, _tall);
      final t = buildTestApp(location: '/products?q=no-such-product');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.text('No products found'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).toString(), '/products');
      expect(find.text('Showing 3 results'), findsOneWidget);
    });

    testWidgets('card actions go to details and to a product-specific quote', (
      tester,
    ) async {
      setViewport(tester, _tall);
      var t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      // The product image opens the details page.
      await tester.tap(find.byType(ProductImage).first);
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/products/base-oil');

      t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request an Enquiry').first);
      await tester.pumpAndSettle();
      // Opens the enquiry form with that product preselected.
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_dialogProduct(tester), ProductInterest.rrbo);
    });

    testWidgets('error state offers retry that recovers', (tester) async {
      final source = FakeProductDataSource(
        products: [productJson('ok-1')],
        error: connectionError(),
      );
      await _open(
        tester,
        '/products',
        size: _desktop,
        overrides: [productDataSourceProvider.overrideWithValue(source)],
      );
      expect(find.text('Unable to load content'), findsOneWidget);
      expect(find.textContaining('internet connection'), findsOneWidget);

      source.error = null; // connection restored
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Unable to load content'), findsNothing);
      expect(find.text('Showing 1 result'), findsOneWidget);
    });

    testWidgets('loading state is shown while data is pending', (tester) async {
      setViewport(tester, _desktop);
      final pending = PendingProductDataSource();
      await tester.pumpWidget(
        buildTestApp(
          location: '/products',
          overrides: [productDataSourceProvider.overrideWithValue(pending)],
        ).app,
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      pending.complete([productJson('late')]);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Showing 1 result'), findsOneWidget);
    });
  });

  group('category filter (when a category holds several products)', () {
    final overrides = [
      productDataSourceProvider.overrideWithValue(_fixtureSource),
    ];

    testWidgets('desktop sidebar filters and updates the URL', (tester) async {
      setViewport(tester, _tall);
      final t = buildTestApp(location: '/products', overrides: overrides);
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.text('CATEGORIES'), findsOneWidget);
      await tester.tap(find.text('Category X').first);
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters['category'], 'cat-x');
      expect(find.text('Showing 2 results'), findsOneWidget);
    });

    testWidgets('tablet chips and mobile sheet are available', (tester) async {
      await _open(tester, '/products', size: _tablet, overrides: overrides);
      expect(find.widgetWithText(ChoiceChip, 'Category Y'), findsOneWidget);

      setViewport(tester, _mobile);
      final t = buildTestApp(location: '/products', overrides: overrides);
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('category-sheet-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Category Y'));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters['category'], 'cat-y');
    });
  });

  group('product details', () {
    testWidgets('renders all sections with product-specific metadata', (
      tester,
    ) async {
      await _open(tester, '/products/base-oil', size: _desktop);
      expect(
        _seo(tester).meta.documentTitle,
        'Re-Refine Base Oil | Ranjana Group',
      );
      expect(_seo(tester).meta.noIndex, isFalse);
      // Details are supplied: no "grades pending" placeholder.
      expect(find.byKey(const Key('grades-pending')), findsNothing);
      for (final heading in [
        'Product description',
        'Technical specifications',
        'Applications',
        'Packaging options',
        'TDS & SDS documents',
        'Related products',
        'Interested in Re-Refine Base Oil?',
      ]) {
        await scrollPageTo(tester, find.text(heading));
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
    });

    testWidgets('no invented specifications, applications or packaging', (
      tester,
    ) async {
      await _open(tester, '/products/grease', size: _desktop);
      await scrollPageTo(tester, find.text('Technical specifications'));
      expect(find.byKey(const Key('spec-table')), findsNothing);
      expect(
        find.text(
          'Specifications will be published once verified data is available.',
        ),
        findsOneWidget,
      );
      // Applications are supplied; packaging is not and is not invented.
      await scrollPageTo(tester, find.text('Packaging options'));
      expect(find.text('To be confirmed.'), findsOneWidget);
    });

    testWidgets('breadcrumb does not repeat the category name', (tester) async {
      await _open(tester, '/products/lubricants', size: _desktop);
      // Breadcrumb (current page) + H1 only — no duplicate category crumb.
      expect(find.text('Lubricant Oil'), findsNWidgets(2));
      expect(find.text('PRODUCT CATEGORY'), findsOneWidget);
    });

    testWidgets('spec table on desktop, stacked cards on mobile', (
      tester,
    ) async {
      final overrides = [
        productDataSourceProvider.overrideWithValue(_fixtureSource),
      ];
      await _open(
        tester,
        '/products/item-one',
        size: _desktop,
        overrides: overrides,
      );
      await scrollPageTo(tester, find.text('Technical specifications'));
      expect(find.byKey(const Key('spec-table')), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);

      await _open(
        tester,
        '/products/item-one',
        size: _mobile,
        overrides: overrides,
      );
      await scrollPageTo(tester, find.byKey(const Key('spec-cards')));
      expect(find.byKey(const Key('spec-table')), findsNothing);
    });

    testWidgets('breadcrumb category link filters the catalogue', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(
        location: '/products/item-three',
        overrides: [
          productDataSourceProvider.overrideWithValue(_fixtureSource),
        ],
      );
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Category Y').first);
      await tester.pumpAndSettle();
      expect(currentUri(t.router).toString(), '/products?category=cat-y');
    });

    testWidgets('documents without files are disabled, never linked', (
      tester,
    ) async {
      await _open(tester, '/products/base-oil', size: _desktop);
      expect(find.text('TDS pending'), findsOneWidget); // hero button
      await scrollPageTo(tester, find.text('TDS & SDS documents'));
      final buttons = tester.widgetList<ButtonStyleButton>(
        find.ancestor(
          of: find.textContaining('Download'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(buttons, isNotEmpty);
      expect(buttons.every((b) => b.onPressed == null), isTrue);
      expect(find.text('Document pending'), findsNWidgets(2));
    });

    testWidgets('quote button opens the form with the product', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/products/lubricants');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Request a Quote').first,
      );
      await tester.pumpAndSettle();
      expect(_dialogType(tester), RequestType.quote);
      expect(_dialogProduct(tester), ProductInterest.lubricants);
      expect(currentPath(t.router), '/products/lubricants');
    });

    testWidgets('related products are the other categories', (tester) async {
      await _open(tester, '/products/base-oil', size: _desktop);
      await scrollPageTo(tester, find.text('Related products'));
      final related = tester
          .widgetList<ProductCard>(find.byType(ProductCard))
          .map((c) => c.product.slug)
          .toList();
      expect(related, ['lubricants', 'grease']);
    });

    testWidgets('old demo URLs and unknown products show not-found (noindex)', (
      tester,
    ) async {
      for (final path in ['/products/demo-product-a', '/products/unknown']) {
        setViewport(tester, _desktop);
        final t = buildTestApp(location: path);
        await tester.pumpWidget(t.app);
        await tester.pumpAndSettle();
        expect(find.text('Product not found'), findsOneWidget, reason: path);
        expect(_seo(tester).meta.noIndex, isTrue);
        await tester.tap(find.text('View All Products'));
        await tester.pumpAndSettle();
        expect(currentPath(t.router), '/products');
      }
    });
  });

  group('home featured products', () {
    testWidgets('show the three supplied categories', (tester) async {
      await _open(tester, '/', size: _desktop);
      await scrollPageTo(tester, find.text('Our products'));
      await scrollPageTo(tester, find.text('Grease'));
      final slugs = tester
          .widgetList<ProductCard>(find.byType(ProductCard))
          .map((c) => c.product.slug);
      expect(slugs, ['base-oil', 'lubricants', 'grease']);
    });
  });
}

RequestType _dialogType(WidgetTester tester) => tester
    .widget<SegmentedButton<RequestType>>(find.byKey(const Key('enquiry-type')))
    .selected
    .single;

ProductInterest? _dialogProduct(WidgetTester tester) => tester
    .widget<DropdownButtonFormField<ProductInterest>>(
      find.byKey(const Key('enquiry-product')),
    )
    .initialValue;
