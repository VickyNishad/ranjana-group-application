import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/features/achievements/presentation/content/achievements_content.dart';
import 'package:ranjana_group/features/achievements/presentation/widgets/achievements_section.dart';
import 'package:ranjana_group/features/clients/domain/client.dart';
import 'package:ranjana_group/features/clients/presentation/providers/clients_provider.dart';
import 'package:ranjana_group/features/clients/presentation/widgets/client_card.dart';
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

    testWidgets('hover lifts the card with a gold accent', (tester) async {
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
      expect(transformOf()!.getTranslation().y, -4);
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

  group('Major Clients section', () {
    Future<void> openHome(WidgetTester tester, List<Override> overrides) async {
      setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(buildTestApp(overrides: overrides).app);
      await tester.pumpAndSettle();
    }

    testWidgets('preview build: names only, under the warning banner', (
      tester,
    ) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(true),
      ]);
      await scrollPageTo(tester, find.byKey(const Key('clients-section')));
      await scrollPageTo(tester, find.text('Gulf Oil'));

      expect(
        find.byKey(const Key('clients-unverified-banner')),
        findsOneWidget,
      );
      expect(find.text('UNVERIFIED — NOT FOR PUBLICATION'), findsOneWidget);
      for (final name in ['BPCL', 'IOCL', 'HPCL', 'Jio-bp', 'Gulf Oil']) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(
        find.descendant(
          of: find.byType(ClientCard),
          matching: find.byType(Image),
        ),
        findsNothing,
        reason: 'no logos without permission',
      );
      expect(find.text('Visit website'), findsNothing);
      expect(
        find.text(ClientCard.logoPendingLabel),
        findsNWidgets(5),
        reason: 'fixed-size logo frame awaiting permission',
      );
      expect(find.byKey(const Key('client-profile')), findsNWidgets(5));
      expect(find.text('Bharat Petroleum Corporation Limited'), findsOneWidget);
    });

    testWidgets('production build: the section is not rendered at all', (
      tester,
    ) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(false),
      ]);
      // Scroll the whole page: no clients section, banner or names.
      await scrollToEnd(tester);
      expect(find.byKey(const Key('clients-section')), findsNothing);
      expect(find.text('BPCL'), findsNothing);
      expect(find.text('UNVERIFIED — NOT FOR PUBLICATION'), findsNothing);
    });

    testWidgets('production with a verified client: shown, no banner', (
      tester,
    ) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(false),
        clientsSourceProvider.overrideWithValue(const [
          // Test-only sample; not a real client.
          Client(
            name: 'Sample Verified Co',
            verified: true,
            description: 'Verified relationship (test data).',
          ),
          Client(name: 'Unverified Co'),
        ]),
      ]);
      await scrollPageTo(tester, find.text('Sample Verified Co'));
      expect(find.text('Verified relationship (test data).'), findsOneWidget);
      expect(find.text('Unverified Co'), findsNothing);
      expect(find.byKey(const Key('clients-unverified-banner')), findsNothing);
    });
  });

  group('Achievements section', () {
    Future<void> pumpSection(
      WidgetTester tester, {
      bool reduceMotion = false,
    }) async {
      setViewport(tester, const Size(1280, 900));
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(1280, 900),
            disableAnimations: reduceMotion,
          ),
          child: MaterialApp(
            theme: AppTheme.forBreakpoint(Breakpoint.laptop),
            home: const Scaffold(
              body: SingleChildScrollView(child: AchievementsSection()),
            ),
          ),
        ),
      );
    }

    testWidgets('counts up to 3; placeholders stay as dashes', (tester) async {
      await pumpSection(tester);
      await tester.pump();
      expect(find.text('0'), findsOneWidget); // count-up starts at 0
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(4));
      for (final a in AchievementsContent.items) {
        expect(find.text(a.label), findsOneWidget);
      }
      expect(find.text('Product Categories'), findsOneWidget);
    });

    testWidgets('reduced motion shows the final value immediately', (
      tester,
    ) async {
      await pumpSection(tester, reduceMotion: true);
      await tester.pump();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('screen readers hear value or "not yet provided"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSection(tester, reduceMotion: true);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Product Categories: 3'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Years of Experience: not yet provided'),
        findsOneWidget,
      );
      semantics.dispose();
    });

    for (final width in [320.0, 768.0, 1024.0, 1920.0]) {
      testWidgets('no overflow at ${width.toInt()}px, text x2', (tester) async {
        setViewport(tester, Size(width, 1600));
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.forBreakpoint(Breakpoint.fromWidth(width)),
            home: const Scaffold(
              body: SingleChildScrollView(child: AchievementsSection()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
