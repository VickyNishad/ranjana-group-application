import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/company_info.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/core/seo/seo_page.dart';
import 'package:ranjana_group/core/widgets/page_header.dart';
import 'package:ranjana_group/features/enquiry/domain/enquiry_request.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/brand_wordmark.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_header.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

const _desktop = Size(1280, 900);
const _mobile = Size(375, 812);

Finder _pageTitle(String title) =>
    find.descendant(of: find.byType(PageHeader), matching: find.text(title));

SeoPage _seo(WidgetTester tester) =>
    tester.widget<SeoPage>(find.byType(SeoPage).last);

void main() {
  group('routing', () {
    for (final route in AppRoutes.all.where(
      (r) => !r.isDynamic && r != AppRoutes.home,
    )) {
      testWidgets('${route.path} renders "${route.title}" with metadata', (
        tester,
      ) async {
        setViewport(tester, _desktop);
        final t = buildTestApp(location: route.path);
        await tester.pumpWidget(t.app);
        await tester.pumpAndSettle();

        // The Career page's H1 is its recruitment headline.
        final heading = route == AppRoutes.career
            ? 'Build your career with us'
            : route.title;
        expect(_pageTitle(heading), findsOneWidget);
        expect(
          _seo(tester).meta.documentTitle,
          '${route.title} | Ranjana Group',
        );
        expect(_seo(tester).meta.description, route.description);
      });
    }

    testWidgets('home renders hero headline and brand-first title', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      // The hero shows the first banner image.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image && w.semanticLabel == SiteImages.carouselBanner1.alt,
        ),
        findsOneWidget,
      );
      expect(_seo(tester).meta.documentTitle, startsWith('Ranjana Group — '));
    });

    testWidgets('product detail URL resolves the slug', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/products/lubricants').app,
      );
      await tester.pumpAndSettle();
      expect(find.text('Lubricant Oil'), findsWidgets);
      expect(_seo(tester).meta.documentTitle, 'Lubricant Oil | Ranjana Group');
    });

    testWidgets('news article URL resolves the slug', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(
        buildTestApp(location: '/news/demo-article-company-update').app,
      );
      await tester.pumpAndSettle();
      // Breadcrumb + H1.
      expect(
        find.text('Demo Article: Sample Company Update'),
        findsNWidgets(2),
      );
      expect(
        _seo(tester).meta.documentTitle,
        'Demo Article: Sample Company Update | Ranjana Group',
      );
    });

    testWidgets('unknown URL shows 404 inside the site shell, marked noindex', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp(location: '/does-not-exist').app);
      await tester.pumpAndSettle();
      expect(find.text('Page not found'), findsOneWidget);
      expect(find.byType(SiteHeader), findsOneWidget);
      expect(_seo(tester).meta.noIndex, isTrue);
    });
  });

  group('desktop navigation', () {
    testWidgets('shows full nav and CTA, no menu button', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Open menu'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Company'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Get a Quote'), findsOneWidget);
    });

    testWidgets('nav link navigates and becomes active', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      final headerLink = find.descendant(
        of: find.byType(SiteHeader),
        matching: find.widgetWithText(TextButton, 'Industries'),
      );
      await tester.tap(headerLink);
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/industries');
      expect(_pageTitle('Industries We Serve'), findsOneWidget);
    });

    testWidgets('Company dropdown opens and navigates', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Company'));
      await tester.pumpAndSettle();
      final item = find.widgetWithText(MenuItemButton, 'Manufacturing');
      expect(item, findsOneWidget);

      await tester.tap(item);
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/manufacturing');
      expect(find.byType(MenuItemButton), findsNothing); // menu closed
    });

    testWidgets('Get a Quote opens the enquiry form (quote)', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/about');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SiteHeader),
          matching: find.widgetWithText(FilledButton, 'Get a Quote'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_dialogType(tester), RequestType.quote);
      expect(currentPath(t.router), '/about');
    });

    testWidgets('logo returns home', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/quality');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      final semantics = tester.ensureSemantics();
      await tester.pump();
      expect(find.bySemanticsLabel('Ranjana Group — home'), findsWidgets);
      semantics.dispose();

      await tester.tap(
        find.descendant(
          of: find.byType(SiteHeader),
          matching: find.byType(BrandWordmark),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/');
    });

    testWidgets('large text scale falls back to drawer navigation', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Open menu'), findsOneWidget);
    });
  });

  group('mobile navigation', () {
    testWidgets('menu button opens drawer; link navigates and closes it', (
      tester,
    ) async {
      setViewport(tester, _mobile);
      final t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'Company'), findsNothing);
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Sustainability'),
        ),
      );
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/sustainability');
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('close button dismisses drawer', (tester) async {
      setViewport(tester, _mobile);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close menu'));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('drawer Get a Quote opens the enquiry form', (tester) async {
      setViewport(tester, _mobile);
      final t = buildTestApp();
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Get a Quote'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiry-dialog')), findsOneWidget);
      expect(_dialogType(tester), RequestType.quote);
    });

    testWidgets('tablet shows Get a Quote next to menu button', (tester) async {
      setViewport(tester, const Size(768, 1024));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Open menu'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SiteHeader),
          matching: find.text('Get a Quote'),
        ),
        findsOneWidget,
      );
    });
  });

  group('header', () {
    testWidgets('bar content is vertically centred', (tester) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      final header = tester.getRect(find.byType(SiteHeader));
      final cta = tester.getRect(
        find.descendant(
          of: find.byType(SiteHeader),
          matching: find.widgetWithText(FilledButton, 'Get a Quote'),
        ),
      );
      final logo = tester.getRect(
        find.descendant(
          of: find.byType(SiteHeader),
          matching: find.byType(BrandWordmark),
        ),
      );
      expect(cta.center.dy, closeTo(header.center.dy, 1.5));
      expect(logo.center.dy, closeTo(header.center.dy, 1.5));
      expect(header.height, greaterThanOrEqualTo(72));
    });

    bool condensed(WidgetTester tester) =>
        tester.widget<SiteHeader>(find.byType(SiteHeader)).condensed;

    testWidgets('condenses on scroll and resets on navigation', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/about');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      expect(condensed(tester), isFalse);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(condensed(tester), isTrue);

      t.router.go('/quality');
      await tester.pumpAndSettle();
      expect(condensed(tester), isFalse);
    });

    testWidgets('header is 72 px at rest and 60 px once scrolled', (
      tester,
    ) async {
      setViewport(tester, _desktop);
      await tester.pumpWidget(buildTestApp(location: '/about').app);
      await tester.pumpAndSettle();
      final bar = find.byKey(const Key('site-header-bar'));
      expect(tester.getSize(bar).height, 72);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getSize(bar).height, 60);
    });

    testWidgets('active indicator sits under the active link and follows '
        'navigation', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/products');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();

      void expectUnder(String label) {
        final indicator = tester.getRect(
          find.byKey(const Key('nav-active-indicator')),
        );
        final text = tester.getRect(
          find.descendant(
            of: find.byType(SiteHeader),
            matching: find.text(label),
          ),
        );
        expect(indicator.left, closeTo(text.left, 1), reason: label);
        expect(indicator.width, closeTo(text.width, 1), reason: label);
        expect(indicator.top, greaterThan(text.bottom), reason: label);
        expect(indicator.top - text.bottom, lessThan(10), reason: label);
      }

      expectUnder('Products');
      t.router.go('/news');
      await tester.pumpAndSettle();
      expectUnder('News');

      // On the home page the Home link is active.
      t.router.go('/');
      await tester.pumpAndSettle();
      expectUnder('Home');
    });

    testWidgets('footer is reachable and lists legal links', (tester) async {
      setViewport(tester, _desktop);
      final t = buildTestApp(location: '/about');
      await tester.pumpWidget(t.app);
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      // Real company details; no placeholders.
      expect(find.text(CompanyInfo.gstin!), findsWidgets);
      expect(find.text('PLACEHOLDER — BUSINESS DATA REQUIRED'), findsNothing);
      await tester.tap(find.widgetWithText(TextButton, 'Privacy Policy'));
      await tester.pumpAndSettle();
      expect(currentPath(t.router), '/privacy-policy');
    });
  });
}

RequestType _dialogType(WidgetTester tester) => tester
    .widget<SegmentedButton<RequestType>>(find.byKey(const Key('enquiry-type')))
    .selected
    .single;
