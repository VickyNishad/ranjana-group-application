import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_motion.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/features/achievements/presentation/content/award_content.dart';
import 'package:ranjana_group/features/achievements/presentation/widgets/achievements_section.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_request.dart';
import 'package:ranjana_group/features/home/presentation/content/home_content.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_image.dart';

import '../helpers/app_harness.dart';
import '../helpers/responsive_harness.dart';
import '../helpers/scroll_helpers.dart';

Finder get _homeCards => find.descendant(
  of: find.byKey(const Key('home-products-grid')),
  matching: find.byType(ProductCard),
);

Future<void> _toProducts(WidgetTester tester) async {
  await scrollPageTo(tester, find.text(HomeContent.productsTitle));
  await scrollPageTo(tester, find.byKey(const Key('home-products-grid')));
}

void main() {
  group('Products section', () {
    testWidgets('three category cards with their supplied applications', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await _toProducts(tester);

      final slugs = tester
          .widgetList<ProductCard>(_homeCards)
          .map((c) => c.product.slug);
      expect(slugs, ['base-oil', 'lubricants', 'grease']);
      final grid = find.byKey(const Key('home-products-grid'));
      expect(
        find.descendant(
          of: grid,
          matching: find.textContaining('Applications: ', findRichText: true),
        ),
        findsNWidgets(3),
      );
      expect(
        find.descendant(
          of: grid,
          matching: find.textContaining(
            ProductCard.applicationsPending,
            findRichText: true,
          ),
        ),
        findsNothing,
      );
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('cards in a row have equal heights (text x$scale)', (
        tester,
      ) async {
        setViewport(tester, const Size(1280, 1400));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(buildTestApp().app);
        await tester.pumpAndSettle();
        await _toProducts(tester);

        final rects = _homeCards.evaluate().map(
          (e) => tester.getRect(find.byWidget(e.widget)),
        );
        final sameRow = rects.where((r) => r.top == rects.first.top).toList();
        expect(sameRow.length, greaterThan(1));
        expect(sameRow.map((r) => r.height).toSet().length, 1);
      });
    }

    testWidgets('description sits right under a one-line title', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 1400));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await _toProducts(tester);
      final title = tester.getRect(
        find.descendant(
          of: _homeCards.first,
          matching: find.text('Re-Refine Base Oil'),
        ),
      );
      final body = tester.getRect(
        find.descendant(
          of: _homeCards.first,
          matching: find.textContaining('High-quality base oil'),
        ),
      );
      // No reserved empty title line between them.
      expect(body.top - title.bottom, lessThan(8));
    });

    testWidgets('tablet: the lone third card is centred', (tester) async {
      setViewport(tester, const Size(768, 1024));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await _toProducts(tester);
      await scrollPageTo(tester, find.text('Grease'));

      final grid = tester.getRect(find.byKey(const Key('home-products-grid')));
      final last = tester.getRect(_homeCards.last);
      expect(last.center.dx, closeTo(grid.center.dx, 1));
    });

    testWidgets('hover lifts the card with an orange accent', (tester) async {
      setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await _toProducts(tester);

      Matrix4? transformOf() => tester
          .widget<AnimatedContainer>(
            find
                .descendant(
                  of: _homeCards.first,
                  matching: find.byKey(const Key('product-card-surface')),
                )
                .first,
          )
          .transform;

      expect(transformOf()!.getTranslation().y, 0);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_homeCards.first));
      await tester.pumpAndSettle();
      expect(transformOf()!.getTranslation().y, -AppMotion.hoverLift);
    });

    testWidgets('product image navigates; enquiry opens the form', (
      tester,
    ) async {
      setViewport(tester, const Size(1280, 900));
      var t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await _toProducts(tester);
      await tester.tap(
        find.descendant(
          of: _homeCards.at(1),
          matching: find.byType(ProductImage),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/products/lubricants');

      t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await _toProducts(tester);
      await tester.tap(
        find.descendant(
          of: _homeCards.at(2),
          matching: find.text(ProductCard.enquiryLabel),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_dialogType(tester), RequestType.general);
      expect(_dialogProduct(tester), ProductInterest.grease);
    });
  });

  group('Awards & recognition section', () {
    Future<void> pumpSection(WidgetTester tester, Size size) async {
      setViewport(tester, size);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.forBreakpoint(Breakpoint.fromWidth(size.width)),
          home: const Scaffold(
            body: SingleChildScrollView(child: AchievementsSection()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final size in const [Size(1280, 2400), Size(390, 4000)]) {
      testWidgets('award text, facts and gallery (${size.width.toInt()} px)', (
        tester,
      ) async {
        await pumpSection(tester, size);
        expect(find.text(AwardContent.title), findsOneWidget);
        expect(find.text(AwardContent.awardName), findsOneWidget);
        for (final f in AwardContent.facts) {
          expect(find.text(f.value), findsOneWidget, reason: f.label);
        }
        expect(find.text(AwardContent.galleryTitle), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('Award ceremony photo')),
          findsNWidgets(AwardContent.gallery.length),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a gallery photo opens full size and closes', (tester) async {
      await pumpSection(tester, const Size(1280, 2400));
      await tester.tap(find.bySemanticsLabel(RegExp('photo 1 of')).first);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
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
