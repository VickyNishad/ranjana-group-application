import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/widgets/reveal.dart';
import 'package:ranjana_group/features/home/presentation/content/home_content.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

const _desktop = Size(1280, 900);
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

Future<({GoRouter router})> _pumpHome(WidgetTester tester, Size size) async {
  setViewport(tester, size);
  final t = buildTestApp();
  await tester.pumpWidget(t.app);
  await tester.pumpAndSettle();
  return (router: t.router);
}

void main() {
  group('content rules', () {
    test('no key figures are invented', () {
      for (final s in HomeContent.stats) {
        expect(s.value, isNull, reason: s.label);
      }
    });

    test('featured products are generic demo entries', () {
      for (final p in HomeContent.demoFeatured) {
        expect(p.name, startsWith('Demo '));
        expect(p.slug, startsWith('demo-'));
      }
    });

    test('infrastructure details are not invented', () {
      for (final i in HomeContent.infraItems) {
        expect(i.detail, isNull, reason: i.label);
      }
    });
  });

  group('sections', () {
    testWidgets('all home sections render in order', (tester) async {
      await _pumpHome(tester, _desktop);
      const titles = [
        HomeContent.heroHeadline,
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
        await _scrollTo(tester, f);
        expect(f, findsOneWidget, reason: title);
        // Absolute document order: y relative to scroll offset.
        final pos = tester
            .state<ScrollableState>(_pageScrollable)
            .position
            .pixels;
        final y = tester.getTopLeft(f).dy + pos;
        if (lastY != null) expect(y, greaterThan(lastY), reason: title);
        lastY = y;
      }
    });

    testWidgets('demo and placeholder content is visibly labelled', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await _scrollTo(tester, find.text(kDemoDataLabel));
      expect(find.text(kDemoDataLabel), findsOneWidget);
      await _scrollTo(tester, find.text(HomeContent.industriesTitle));
      expect(find.text(kBusinessDataPlaceholder), findsWidgets);
    });

    testWidgets('stat tiles show a dash, never a number', (tester) async {
      await _pumpHome(tester, _desktop);
      await _scrollTo(tester, find.text(HomeContent.stats.first.label));
      expect(find.text('—'), findsNWidgets(HomeContent.stats.length));
    });
  });

  group('calls to action', () {
    testWidgets('hero buttons navigate to products and contact', (
      tester,
    ) async {
      var h = await _pumpHome(tester, _desktop);
      await tester.tap(find.text(HomeContent.heroPrimaryCta));
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/products');

      h = await _pumpHome(tester, _desktop);
      await tester.tap(
        find.descendant(
          of: find.byType(Scrollable),
          matching: find.widgetWithText(OutlinedButton, 'Get a Quote'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/contact');
    });

    testWidgets('featured product card opens its SEO-friendly URL', (
      tester,
    ) async {
      final h = await _pumpHome(tester, _desktop);
      final card = find.text(HomeContent.demoFeatured.first.name);
      await _scrollTo(tester, card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/products/demo-product-a');
    });

    testWidgets('closing CTA goes to contact', (tester) async {
      final h = await _pumpHome(tester, _desktop);
      final cta = find.text(HomeContent.ctaPrimary);
      await _scrollTo(tester, cta);
      await tester.tap(cta);
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/contact');
    });
  });

  group('responsive layout', () {
    testWidgets('hero image sits beside the copy on desktop', (tester) async {
      await _pumpHome(tester, _desktop);
      final copy = tester.getRect(find.text(HomeContent.heroHeadline));
      final image = tester.getRect(find.byKey(const Key('hero-image')));
      expect(image.left, greaterThan(copy.right));
    });

    testWidgets('hero image stacks below the copy on mobile', (tester) async {
      await _pumpHome(tester, _mobile);
      final copy = tester.getRect(find.text(HomeContent.heroHeadline));
      await _scrollTo(tester, find.byKey(const Key('hero-image')));
      final image = tester.getRect(find.byKey(const Key('hero-image')));
      final scrolled = tester
          .state<ScrollableState>(_pageScrollable)
          .position
          .pixels;
      expect(image.top + scrolled, greaterThan(copy.bottom));
      expect(image.width, greaterThan(300)); // full content width
    });

    testWidgets('process steps are a row on desktop, a timeline on mobile', (
      tester,
    ) async {
      Future<List<double>> stepTops(Size size) async {
        await _pumpHome(tester, size);
        await _scrollTo(tester, find.text(HomeContent.processTitle));
        final tops = <double>[];
        for (final s in HomeContent.processSteps.take(2)) {
          final f = find.text(s.title).first;
          await _scrollTo(tester, f);
          final scrolled = tester
              .state<ScrollableState>(_pageScrollable)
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
