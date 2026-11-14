import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/widgets/cta_band.dart';
import 'package:ranjana_group/core/widgets/reveal.dart';
import 'package:ranjana_group/features/achievements/presentation/content/achievements_content.dart';
import 'package:ranjana_group/features/home/presentation/content/hero_slides.dart';
import 'package:ranjana_group/features/home/presentation/content/home_content.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

const _desktop = Size(1280, 900);
const _mobile = Size(375, 812);

Future<({GoRouter router})> _pumpHome(WidgetTester tester, Size size) async {
  setViewport(tester, size);
  final t = buildTestApp();
  await tester.pumpWidget(t.app);
  await tester.pumpAndSettle();
  return (router: t.router);
}

void main() {
  group('content rules', () {
    test('infrastructure details are not invented', () {
      for (final i in HomeContent.infraItems) {
        expect(i.detail, isNull, reason: i.label);
      }
    });
  });

  group('sections', () {
    testWidgets('all home sections render in order', (tester) async {
      await _pumpHome(tester, _desktop);
      final titles = [
        HeroSlides.slides.first.headline,
        HomeContent.introTitle,
        HomeContent.productsTitle,
        HomeContent.processTitle,
        HomeContent.infraTitle,
        HomeContent.qualityTitle,
        HomeContent.industriesTitle,
        HomeContent.sustainabilityTitle,
        HomeContent.ctaTitle,
      ];
      double? lastY;
      for (final title in titles) {
        final f = find.text(title);
        await scrollPageTo(tester, f);
        expect(f, findsOneWidget, reason: title);
        // Absolute document order: y relative to scroll offset.
        final pos = tester
            .state<ScrollableState>(pageScrollable)
            .position
            .pixels;
        final y = tester.getTopLeft(f).dy + pos;
        if (lastY != null) expect(y, greaterThan(lastY), reason: title);
        lastY = y;
      }
    });

    testWidgets('pending and placeholder content is visibly labelled', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await scrollPageTo(tester, find.text(HomeContent.productsTitle));
      // Product categories are real names with pending details.
      expect(find.text(ProductCard.pendingTag), findsWidgets);
      expect(find.text(kBusinessDataPlaceholder), findsWidgets);
      expect(find.text(kDemoDataLabel), findsNothing);
      await scrollPageTo(tester, find.text(HomeContent.industriesTitle));
      expect(find.text(kBusinessDataPlaceholder), findsWidgets);
    });

    testWidgets('achievements: only "3" is filled, the rest show a dash', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await scrollPageTo(tester, find.text(AchievementsContent.title));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(4));
    });
  });

  group('calls to action', () {
    testWidgets('hero buttons navigate to products and contact', (
      tester,
    ) async {
      Finder activeSlide(String label) => find.descendant(
        of: find.byKey(const Key('hero-slide-0')),
        matching: find.text(label),
      );

      var h = await _pumpHome(tester, _desktop);
      await tester.tap(activeSlide('Explore Products'));
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/products');

      h = await _pumpHome(tester, _desktop);
      await tester.tap(activeSlide('Request a Quote'));
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/contact');
    });

    testWidgets('featured product card opens its SEO-friendly URL', (
      tester,
    ) async {
      final h = await _pumpHome(tester, _desktop);
      final card = find.text('Base Oil');
      await scrollPageTo(tester, card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/products/base-oil');
    });

    testWidgets('closing CTA goes to contact', (tester) async {
      final h = await _pumpHome(tester, _desktop);
      final cta = find.descendant(
        of: find.byType(CtaBand),
        matching: find.text(HomeContent.ctaPrimary),
      );
      await scrollPageTo(tester, find.text(HomeContent.ctaTitle));
      await tester.tap(cta);
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/contact');
    });
  });

  group('responsive layout', () {
    for (final size in [_desktop, _mobile]) {
      testWidgets('hero carousel spans the full viewport width '
          '(${size.width.toInt()}px)', (tester) async {
        await _pumpHome(tester, size);
        final rect = tester.getRect(find.byKey(const Key('hero-carousel')));
        expect(rect.left, 0);
        expect(rect.width, size.width);
      });
    }

    testWidgets('process steps are a row on desktop, a timeline on mobile', (
      tester,
    ) async {
      Future<List<double>> stepTops(Size size) async {
        await _pumpHome(tester, size);
        await scrollPageTo(tester, find.text(HomeContent.processTitle));
        final tops = <double>[];
        for (final s in HomeContent.processSteps.take(2)) {
          final f = find.text(s.title).first;
          await scrollPageTo(tester, f);
          final scrolled = tester
              .state<ScrollableState>(pageScrollable)
              .position
              .pixels;
          tops.add(tester.getTopLeft(f).dy + scrolled);
        }
        return tops;
      }

      final desktop = await stepTops(_desktop);
      expect(desktop[0], closeTo(desktop[1], 1));
      final mobile = await stepTops(_mobile);
      expect(mobile[1], greaterThan(mobile[0] + 40));
    });
  });

  group('Reveal', () {
    Widget host({required bool reduceMotion}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Reveal(child: Text('x')),
      ),
    );

    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity
        .value;

    testWidgets('animates in normally', (tester) async {
      await tester.pumpWidget(host(reduceMotion: false));
      expect(opacity(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(opacity(tester), 1);
    });

    testWidgets('shows instantly when reduced motion is requested', (
      tester,
    ) async {
      await tester.pumpWidget(host(reduceMotion: true));
      expect(opacity(tester), 1);
    });
  });
}
