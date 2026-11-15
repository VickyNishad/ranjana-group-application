import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_motion.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/features/achievements/domain/milestone.dart';
import 'package:ranjana_group/features/achievements/presentation/content/milestones_content.dart';
import 'package:ranjana_group/features/achievements/presentation/widgets/achievements_section.dart';
import 'package:ranjana_group/features/home/presentation/content/home_content.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';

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
    testWidgets('three category cards with pending applications', (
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
      expect(
        find.descendant(
          of: find.byKey(const Key('home-products-grid')),
          matching: find.textContaining(
            ProductCard.applicationsPending,
            findRichText: true,
          ),
        ),
        findsNWidgets(3),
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
        find.descendant(of: _homeCards.first, matching: find.text('Base Oil')),
      );
      final body = tester.getRect(
        find.descendant(
          of: _homeCards.first,
          matching: find.textContaining('Base Oil product details'),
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

    testWidgets('View Details and Request an Enquiry navigate', (tester) async {
      setViewport(tester, const Size(1280, 900));
      var t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await _toProducts(tester);
      await tester.tap(
        find.descendant(
          of: _homeCards.at(1),
          matching: find.text('View Details'),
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
      expect(currentUri(t.router).toString(), '/contact?product=grease');
    });
  });

  group('Milestones & achievements section', () {
    Future<void> pumpSection(
      WidgetTester tester, {
      Size size = const Size(1280, 2400),
      bool reduceMotion = false,
    }) async {
      setViewport(tester, size);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: reduceMotion),
          child: MaterialApp(
            theme: AppTheme.forBreakpoint(Breakpoint.fromWidth(size.width)),
            home: const Scaffold(
              body: SingleChildScrollView(child: AchievementsSection()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder card(Milestone m) =>
        find.byKey(Key('milestone-card-${m.year}-${m.title}'));

    testWidgets('heading, subtitle and every milestone are shown', (
      tester,
    ) async {
      await pumpSection(tester);
      expect(find.text(MilestonesContent.title), findsOneWidget);
      expect(find.text(MilestonesContent.subtitle), findsOneWidget);
      for (final m in MilestonesContent.items) {
        expect(card(m), findsOneWidget, reason: m.title);
      }
    });

    testWidgets('demo content is visibly labelled', (tester) async {
      await pumpSection(tester);
      expect(find.text(kDemoDataLabel), findsWidgets);
      final demoCount = MilestonesContent.items.where((m) => m.isDemo).length;
      // One tag per demo card + the section notice.
      expect(
        find.text(kDemoDataLabel),
        findsNWidgets(demoCount + (demoCount > 0 ? 1 : 0)),
      );
    });

    testWidgets('year filter shows only that year; All restores', (
      tester,
    ) async {
      await pumpSection(tester);
      final year = Milestone.yearsOf(MilestonesContent.items)[1];
      await tester.tap(find.byKey(Key('milestone-filter-$year')));
      await tester.pumpAndSettle();
      for (final m in MilestonesContent.items) {
        expect(
          card(m),
          m.year == year ? findsOneWidget : findsNothing,
          reason: '${m.year} ${m.title}',
        );
      }
      await tester.tap(find.byKey(const Key('milestone-filter-all')));
      await tester.pumpAndSettle();
      for (final m in MilestonesContent.items) {
        expect(card(m), findsOneWidget);
      }
    });

    testWidgets('desktop alternates sides; phones use one column', (
      tester,
    ) async {
      final items = Milestone.filter(MilestonesContent.items, null);
      await pumpSection(tester);
      final a = tester.getRect(card(items[0]));
      final b = tester.getRect(card(items[1]));
      expect(a.left, greaterThan(640), reason: 'newest on the right');
      expect(b.right, lessThan(640), reason: 'next on the left');

      await pumpSection(tester, size: const Size(375, 4000));
      final lefts = {
        for (final m in items) tester.getRect(card(m)).left.roundToDouble(),
      };
      expect(lefts, hasLength(1));
    });

    testWidgets('newest milestone is highlighted; hover moves it', (
      tester,
    ) async {
      final items = Milestone.filter(MilestonesContent.items, null);
      await pumpSection(tester);
      Color border(Milestone m) =>
          ((tester.widget<AnimatedContainer>(card(m)).decoration!
                          as BoxDecoration)
                      .border!
                  as Border)
              .top
              .color;
      final active = border(items[0]);
      expect(border(items[1]), isNot(active));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(card(items[2])));
      await tester.pumpAndSettle();
      expect(border(items[2]), active);
      expect(border(items[0]), isNot(active));
    });

    for (final width in [320.0, 600.0, 768.0, 1024.0, 1920.0]) {
      testWidgets('no overflow at ${width.toInt()}px, text x2', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpSection(tester, size: Size(width, 6000));
        expect(tester.takeException(), isNull);
      });
    }

    test('years are distinct and newest first; filter keeps order', () {
      const items = [
        Milestone(
          year: 2023,
          title: 'a',
          description: '',
          kind: MilestoneKind.award,
        ),
        Milestone(
          year: 2025,
          title: 'b',
          description: '',
          kind: MilestoneKind.award,
        ),
        Milestone(
          year: 2025,
          title: 'c',
          description: '',
          kind: MilestoneKind.award,
        ),
      ];
      expect(Milestone.yearsOf(items), [2025, 2023]);
      expect(Milestone.filter(items, null).map((m) => m.title), [
        'b',
        'c',
        'a',
      ]);
      expect(Milestone.filter(items, 2025).map((m) => m.title), ['b', 'c']);
    });
  });
}
