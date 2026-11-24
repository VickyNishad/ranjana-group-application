import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/widgets/hero_carousel.dart';
import 'package:ranjana_group/core/widgets/reveal.dart';
import 'package:ranjana_group/features/achievements/presentation/content/award_content.dart';
import 'package:ranjana_group/features/achievements/presentation/widgets/achievements_section.dart';
import 'package:ranjana_group/features/clients/presentation/widgets/clients_section.dart';
import 'package:ranjana_group/features/home/presentation/content/home_content.dart';
import 'package:ranjana_group/features/home/presentation/content/leadership_content.dart';
import 'package:ranjana_group/features/home/presentation/pages/home_page.dart';
import 'package:ranjana_group/features/home/presentation/widgets/hero_carousel_section.dart';
import 'package:ranjana_group/features/home/presentation/widgets/home_enquiry_section.dart';
import 'package:ranjana_group/features/home/presentation/widgets/intro_section.dart';
import 'package:ranjana_group/features/home/presentation/widgets/leadership_section.dart';
import 'package:ranjana_group/features/home/presentation/widgets/manufacturing_quality_section.dart';
import 'package:ranjana_group/features/home/presentation/widgets/products_section.dart';
import 'package:ranjana_group/features/products/presentation/widgets/product_card.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_page.dart';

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

/// Absolute document y of [f] (scrolls it into view first).
Future<double> _docY(WidgetTester tester, Finder f) async {
  await scrollPageTo(tester, f);
  final pos = tester.state<ScrollableState>(pageScrollable).position.pixels;
  return tester.getTopLeft(f).dy + pos;
}

void main() {
  group('sections', () {
    testWidgets('homepage is composed of exactly the agreed sections', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      final page = tester.widget<SitePage>(
        find.descendant(
          of: find.byType(HomePage),
          matching: find.byType(SitePage),
        ),
      );
      expect(page.sections.map((s) => s.runtimeType).toList(), [
        HeroCarouselSection,
        IntroSection,
        ProductsSection,
        ClientsSection,
        LeadershipSection,
        AchievementsSection,
        ManufacturingQualitySection,
        HomeEnquirySection,
      ]);
    });

    testWidgets('all home sections render in order', (tester) async {
      await _pumpHome(tester, _desktop);
      final finders = [
        find.byKey(const Key('hero-carousel')),
        find.text(HomeContent.introTitle),
        find.text(HomeContent.productsTitle),
        find.byKey(const Key('clients-section')),
        find.text(LeadershipContent.title),
        find.text(AwardContent.title),
        find.text(HomeContent.processTitle),
        find.text(HomeContent.qualityTitle),
        find.byKey(const Key('home-enquiry-section')),
      ];
      double? lastY;
      for (final f in finders) {
        final y = await _docY(tester, f);
        expect(f, findsOneWidget, reason: '$f');
        if (lastY != null) expect(y, greaterThan(lastY), reason: '$f');
        lastY = y;
      }
    });

    testWidgets('products show their supplied details, no placeholders', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await scrollPageTo(tester, find.text(HomeContent.productsTitle));
      final grid = find.byKey(const Key('home-products-grid'));
      for (final label in [
        ProductCard.pendingTag,
        kBusinessDataPlaceholder,
        kDemoDataLabel,
      ]) {
        expect(
          find.descendant(of: grid, matching: find.text(label)),
          findsNothing,
          reason: label,
        );
      }
    });

    testWidgets('award section shows the National Award and its gallery', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await scrollPageTo(tester, find.text(AwardContent.title));
      expect(find.text(AwardContent.awardName), findsOneWidget);
      await scrollPageTo(tester, find.text(AwardContent.galleryTitle));
      expect(find.text(AwardContent.galleryTitle), findsOneWidget);
    });

    testWidgets('leadership section lists the four leaders', (tester) async {
      await _pumpHome(tester, _desktop);
      for (final l in LeadershipContent.leaders) {
        await scrollPageTo(tester, find.text(l.name));
        expect(find.text(l.name), findsOneWidget, reason: l.name);
      }
    });
  });

  group('calls to action', () {
    testWidgets('hero banners are images only: no buttons or controls', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      final hero = find.byKey(const Key('hero-carousel'));
      for (final label in ['Explore Products', 'Request a Quote']) {
        expect(
          find.descendant(of: hero, matching: find.text(label)),
          findsNothing,
        );
      }
      for (final k in [
        'hero-pause',
        'hero-next',
        'hero-prev',
        'hero-counter',
      ]) {
        expect(find.byKey(Key(k)), findsNothing, reason: k);
      }
    });

    testWidgets('featured product card opens its SEO-friendly URL', (
      tester,
    ) async {
      final h = await _pumpHome(tester, _desktop);
      final card = find.text('Re-Refine Base Oil');
      await scrollPageTo(tester, card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(currentPath(h.router), '/products/base-oil');
    });

    testWidgets('manufacturing & quality links open their pages', (
      tester,
    ) async {
      for (final (label, route) in [
        ('Manufacturing & Infrastructure', AppRoutes.manufacturing),
        ('Quality & Certifications', AppRoutes.quality),
      ]) {
        final h = await _pumpHome(tester, _desktop);
        final link = find.descendant(
          of: find.byKey(const Key('manufacturing-quality-section')),
          matching: find.text(label),
        );
        await scrollPageTo(tester, link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        expect(currentPath(h.router), route.path, reason: label);
      }
    });

    testWidgets('enquiry section holds the unified form (quote preselected)', (
      tester,
    ) async {
      await _pumpHome(tester, _desktop);
      await scrollPageTo(tester, find.byKey(const Key('home-enquiry-section')));
      expect(find.text('Enquiry / Get a Quote'), findsWidgets);
      expect(find.byKey(const Key('enquiry-quantity')), findsOneWidget);
    });
  });

  group('retired homepage sections keep their own pages', () {
    for (final route in [
      AppRoutes.manufacturing,
      AppRoutes.industries,
      AppRoutes.sustainability,
      AppRoutes.contact,
    ]) {
      testWidgets('${route.path} still renders', (tester) async {
        setViewport(tester, _desktop);
        final t = buildTestApp(location: route.path);
        await tester.pumpWidget(t.app);
        await tester.pumpAndSettle();
        expect(currentPath(t.router), route.path);
        expect(find.byType(HomePage), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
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

    group('hero banner fit (real fonts)', () {
      setUpAll(loadAppFonts);
      for (final size in const [
        Size(1366, 768),
        Size(1440, 900),
        Size(1920, 1080),
        Size(1380, 660),
        Size(1024, 768),
        Size(768, 1024),
        Size(390, 844),
      ]) {
        testWidgets('hero is full width with a limited crop '
            '(${size.width.toInt()}x${size.height.toInt()})', (tester) async {
          await _pumpHome(tester, size);
          final hero = find.byKey(const Key('hero-carousel'));
          final heroRect = tester.getRect(hero);
          expect(heroRect.top, 0);
          final banner = tester.getRect(
            find.descendant(of: hero, matching: find.byType(Image)).last,
          );
          // Edge to edge, never distorted.
          expect(banner.left, closeTo(0, 0.5));
          expect(banner.width, closeTo(size.width, 0.5));
          expect(banner.width / banner.height, closeTo(2400 / 1340, 0.01));
          // Crop: the bottom share is 30 % of the total (Alignment(0, 0.4)).
          final bottomCrop = math.max(0.0, banner.bottom - heroRect.bottom);
          final totalCrop = bottomCrop / 0.3;
          expect(
            totalCrop,
            lessThanOrEqualTo(banner.height * HeroCarousel.bannerMaxCrop + 1),
          );
          // Fits the viewport unless that would need a bigger crop.
          if (heroRect.bottom > size.height + 0.5) {
            expect(
              totalCrop,
              closeTo(banner.height * HeroCarousel.bannerMaxCrop, 1),
            );
          }
        });
      }
    });

    testWidgets('process steps are a row on desktop, a timeline on mobile', (
      tester,
    ) async {
      Future<List<double>> stepTops(Size size) async {
        await _pumpHome(tester, size);
        await scrollPageTo(tester, find.text(HomeContent.processTitle));
        return [
          for (final s in HomeContent.processSteps.take(2))
            await _docY(tester, find.text(s.title).first),
        ];
      }

      final desktop = await stepTops(_desktop);
      expect(desktop[0], closeTo(desktop[1], 1));
      final mobile = await stepTops(_mobile);
      expect(mobile[1], greaterThan(mobile[0] + 40));
    });
  });

  group('hero vs floating WhatsApp button', () {
    for (final size in [
      const Size(1440, 900),
      const Size(768, 1024),
      const Size(375, 812),
      const Size(320, 640),
    ]) {
      testWidgets(
        'controls stay clear of the button at ${size.width.toInt()}px',
        (tester) async {
          await _pumpHome(tester, size);
          final button = tester.getRect(
            find.byKey(const Key('whatsapp-button')),
          );
          for (final k in ['hero-next', 'hero-prev', 'hero-pause']) {
            final f = find.byKey(Key(k));
            if (f.evaluate().isEmpty) continue; // hidden on smallest phones
            final r = tester.getRect(f);
            expect(
              r.overlaps(button),
              isFalse,
              reason: '$k $r vs button $button',
            );
          }
        },
      );
    }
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
