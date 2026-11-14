import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/seo/seo_page.dart';
import 'package:ranjana_group/features/products/presentation/providers/product_providers.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import 'product_test_data.dart';

const _desktop = Size(1280, 1000);
const _tablet = Size(768, 1024);
const _mobile = Size(375, 812);

Finder get _pageScrollable => find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: _pageScrollable,
    maxScrolls: 200,
  );
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pumpAndSettle();
}

int _cardCount(WidgetTester tester) =>
    find.byType(ProductCard).evaluate().length;

SeoPage _seo(WidgetTester tester) =>
    tester.widget<SeoPage>(find.byType(SeoPage).last);

void main() {
  group('products listing', () {
    testWidgets('shows all demo products with count and DEMO label', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 3000));
      await tester.pumpWidget(buildTestApp(location: '/products').app);
      await tester.pumpAndSettle();
      expect(find.text('Showing 5 products'), findsOneWidget);
      expect(_cardCount(tester), 5);
      expect(find.text('DEMO DATA'), findsWidgets);
    });

    testWidgets('category in URL pre-filters results', (tester) async {
      setViewport(tester, const Size(1280, 3000));
      await tester.pumpWidget(
        buildTestApp(location: '/products?category=demo-category-2').app,
      );
      await tester.pumpAndSettle();
      expect(find.text('Showing 2 products'), findsOneWidget);
    });

    testWidgets('desktop sidebar selection updates URL and results', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 3000));
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Demo Category 1').first);
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).queryParameters['category'],
        'demo-category-1',
      );
      expect(find.text('Showing 3 products'), findsOneWidget);

      await tester.tap(find.text('All products'));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters, isEmpty);
      expect(find.text('Showing 5 products'), findsOneWidget);
    });

    testWidgets('search filters live, then syncs to URL keeping focus', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 3000));
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('product-search'));
      await tester.enterText(field, 'product e');
      await tester.pump();
      expect(find.text('Showing 1 product'), findsOneWidget);
      expect(currentUri(t.router).queryParameters['q'], isNull);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).queryParameters['q'], 'product e');
      // Same page instance: text and focus preserved after URL sync.
      expect(find.text('Showing 1 product'), findsOneWidget);
      final editable = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(editable.controller.text, 'product e');
      expect(editable.focusNode.hasFocus, isTrue);
    });

    testWidgets('no matches shows empty state; clear filters resets', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 3000));
      final t = buildTestApp(location: '/products?q=no-such-product');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.text('No products found'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .controller
            .text,
        'no-such-product',
      );

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(currentUri(t.router).toString(), '/products');
      expect(find.text('Showing 5 products'), findsOneWidget);
    });

    testWidgets('tablet uses category chips', (tester) async {
      setViewport(tester, _tablet);
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      final chip = find.widgetWithText(ChoiceChip, 'Demo Category 2');
      expect(chip, findsOneWidget);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).queryParameters['category'],
        'demo-category-2',
      );
    });

    testWidgets('mobile uses a bottom-sheet category picker', (tester) async {
      setViewport(tester, _mobile);
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.byType(ChoiceChip), findsNothing);

      await tester.tap(find.byKey(const Key('category-sheet-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Demo Category 1'));
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).queryParameters['category'],
        'demo-category-1',
      );
      expect(find.text('Category: Demo Category 1'), findsOneWidget);
    });

    testWidgets('error state offers retry that recovers', (tester) async {
      setViewport(tester, _desktop);
      final source = FakeProductDataSource(
        products: [productJson('ok-1')],
        error: connectionError(),
      );
      await tester.pumpWidget(
        buildTestApp(
          location: '/products',
          overrides: [productDataSourceProvider.overrideWithValue(source)],
        ).app,
      );
      await tester.pumpAndSettle();
      expect(find.text('Unable to load content'), findsOneWidget);
      expect(find.textContaining('internet connection'), findsOneWidget);

      source.error = null; // connection restored
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Unable to load content'), findsNothing);
      expect(find.text('Showing 1 product'), findsOneWidget);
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
      expect(find.text('Showing 1 product'), findsOneWidget);
    });

    testWidgets('card actions go to details and to a product-specific quote', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 3000));
      var t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Details').first);
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/products/demo-product-a');

      t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request Quote').first);
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).toString(),
        '/contact?product=demo-product-a',
      );
    });
  });

  group('product details', () {
    testWidgets('renders all sections with product-specific metadata', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/products/demo-product-a').app,
      );
      await tester.pumpAndSettle();

      expect(_seo(tester).meta.documentTitle, 'Demo Product A | Ranjana Group');
      expect(_seo(tester).meta.noIndex, isFalse);
      for (final heading in [
        'Product description',
        'Technical specifications',
        'Applications',
        'Packaging options',
        'TDS & SDS documents',
        'Related products',
        'Interested in Demo Product A?',
      ]) {
        await _scrollTo(tester, find.text(heading));
        expect(find.text(heading), findsOneWidget, reason: heading);
      }
    });

    testWidgets('spec table on desktop, stacked cards on mobile', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/products/demo-product-a').app,
      );
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Technical specifications'));
      expect(find.byKey(const Key('spec-table')), findsOneWidget);
      expect(find.text('Pending'), findsWidgets);

      setViewport(tester, _mobile);
      await tester.pumpWidget(
        buildTestApp(location: '/products/demo-product-a').app,
      );
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Technical specifications'));
      await _scrollTo(tester, find.byKey(const Key('spec-cards')));
      expect(find.byKey(const Key('spec-table')), findsNothing);
    });

    testWidgets('documents without files are disabled, never linked', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/products/demo-product-a').app,
      );
      await tester.pumpAndSettle();
      expect(find.text('TDS pending'), findsOneWidget); // hero button
      await _scrollTo(tester, find.text('TDS & SDS documents'));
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

    testWidgets('quote button carries the product slug', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/products/demo-product-b');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Request a Quote').first,
      );
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).toString(),
        '/contact?product=demo-product-b',
      );
    });

    testWidgets('related products exclude the current product', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/products/demo-product-a').app,
      );
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Related products'));
      final related = tester
          .widgetList<ProductCard>(find.byType(ProductCard))
          .map((c) => c.product.slug)
          .toList();
      expect(related, isNot(contains('demo-product-a')));
      expect(related.length, 3);
    });

    testWidgets('breadcrumb category link filters the catalogue', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/products/demo-product-c');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Demo Category 2').first);
      await tester.pumpAndSettle();
      expect(
        currentUri(t.router).toString(),
        '/products?category=demo-category-2',
      );
    });

    testWidgets('unknown product shows not-found, marked noindex', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/products/not-a-real-product');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(find.text('Product not found'), findsOneWidget);
      expect(_seo(tester).meta.noIndex, isTrue);
      await tester.tap(find.text('View All Products'));
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/products');
    });
  });

  group('home featured products', () {
    testWidgets('come from the catalogue (featured flag)', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('Featured products'));
      await _scrollTo(tester, find.text('Demo Product C'));
      final slugs = tester
          .widgetList<ProductCard>(find.byType(ProductCard))
          .map((c) => c.product.slug);
      expect(slugs, ['demo-product-a', 'demo-product-b', 'demo-product-c']);
    });
  });
}
