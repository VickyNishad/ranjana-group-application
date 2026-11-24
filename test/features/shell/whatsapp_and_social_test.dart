import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/app/theme/app_colors.dart';
import 'package:ranjana_group/core/constants/social_links.dart';
import 'package:ranjana_group/core/constants/whatsapp_config.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/core/state/site_links_providers.dart';
import 'package:ranjana_group/core/widgets/social_media_links.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/floating_actions_layer.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_footer.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

// Test-only fixtures — never shipped.
const _testNumber = '+1 (555) 010-0123';
const _testLinkedIn = 'https://www.linkedin.com/company/example-test';
const _allVerified = [
  SocialLink(SocialPlatform.facebook, 'https://www.facebook.com/example-test'),
  SocialLink(SocialPlatform.instagram, 'https://www.instagram.com/example'),
  SocialLink(SocialPlatform.linkedIn, _testLinkedIn),
  SocialLink(SocialPlatform.youtube, 'https://www.youtube.com/@example-test'),
];

final _button = find.byKey(const Key('whatsapp-button'));
final _ink = find.byKey(const Key('whatsapp-button-ink'));
final _footerSocial = find.byKey(const Key('social-media-links'));

/// Every route of the site (13) plus the 404 page.
final _locations = [
  for (final r in AppRoutes.all.where((r) => !r.isDynamic)) r.path,
  AppRoutes.productPath('base-oil'),
  AppRoutes.newsArticlePath('demo-article-company-update'),
  '/missing-page',
];

List<Override> _config({
  required bool preview,
  String? number,
  List<SocialLink>? social,
  List<String>? opened,
}) => [
  previewBuildProvider.overrideWithValue(preview),
  // These tests cover the preview/production visibility rule itself; the
  // "pending links on the live site" switch is tested separately.
  showPendingLinksProvider.overrideWithValue(preview),
  whatsAppNumberProvider.overrideWithValue(number),
  if (social != null) socialLinksSourceProvider.overrideWithValue(social),
  externalUrlOpenerProvider.overrideWithValue((url) async {
    opened?.add(url);
    return true;
  }),
];

Future<void> _pump(
  WidgetTester tester, {
  String location = '/',
  Size size = const Size(1280, 900),
  required List<Override> overrides,
}) async {
  setViewport(tester, size);
  await tester.pumpWidget(
    buildTestApp(location: location, overrides: overrides).app,
  );
  await tester.pumpAndSettle();
}

ScrollPosition _page(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

Future<void> _jumpTo(
  WidgetTester tester,
  double Function(ScrollPosition) to,
) async {
  final p = _page(tester);
  p.jumpTo(to(p));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  group('WhatsApp button visibility', () {
    testWidgets('production without a number: WhatsApp not rendered', (
      tester,
    ) async {
      for (final location in _locations) {
        await _pump(
          tester,
          location: location,
          overrides: _config(preview: false),
        );
        expect(_button, findsNothing, reason: location);
        // The Enquiry / Get a Quote button still shows on its own.
        expect(find.byKey(const Key('enquiry-button')), findsOneWidget);
      }
    });

    testWidgets('preview without a number: visible, disabled, labelled', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(tester, overrides: _config(preview: true, opened: opened));
      expect(_button, findsOneWidget);
      expect(
        find.byKey(const Key('whatsapp-placeholder-badge')),
        findsOneWidget,
      );
      expect(find.byTooltip(WhatsAppConfig.placeholderTooltip), findsOneWidget);
      final ink = tester.widget<InkWell>(_ink);
      expect(ink.onTap, isNull);
      await tester.tap(_button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(opened, isEmpty);

      final semantics = tester.getSemantics(_button);
      expect(semantics.label, WhatsAppConfig.placeholderTooltip);
      expect(semantics.flagsCollection.isEnabled, Tristate.isFalse);
    });

    testWidgets('valid number: opens wa.me with the default message', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(
        tester,
        overrides: _config(preview: false, number: _testNumber, opened: opened),
      );
      expect(find.byTooltip(WhatsAppConfig.tooltip), findsOneWidget);
      expect(find.byKey(const Key('whatsapp-placeholder-badge')), findsNothing);
      await tester.tap(_button);
      await tester.pumpAndSettle();
      expect(opened, [WhatsAppConfig.chatUri(_testNumber).toString()]);
      expect(opened.single, startsWith('https://wa.me/15550100123?text='));
    });

    testWidgets('keyboard: focus shows a ring and Enter opens the chat', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(
        tester,
        overrides: _config(preview: false, number: _testNumber, opened: opened),
      );
      final ringBefore = _ringColor(tester);
      Focus.of(
        tester.element(
          find.descendant(of: _ink, matching: find.byType(SizedBox)).first,
        ),
      ).requestFocus();
      await tester.pumpAndSettle();
      expect(ringBefore, Colors.transparent);
      expect(_ringColor(tester), AppColors.primary);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));
    });

    testWidgets('size: 48 px on mobile, 52 px on tablet and desktop', (
      tester,
    ) async {
      for (final (width, size) in [
        (320.0, 48.0),
        (599.0, 48.0),
        (768.0, 52.0),
        (1920.0, 52.0),
      ]) {
        await _pump(
          tester,
          size: Size(width, 800),
          overrides: _config(preview: true),
        );
        expect(tester.getSize(_ink), Size(size, size), reason: '$width');
      }
    });
  });

  group('fixed bottom-right positioning', () {
    for (final width in [320.0, 375.0, 768.0, 1280.0, 1920.0]) {
      testWidgets('stays put while scrolling every page (${width.toInt()}px)', (
        tester,
      ) async {
        final size = Size(width, width < 1024 ? 760 : 900);
        final layout = FloatingActionsLayout.of(
          width < 600 ? Breakpoint.mobile : Breakpoint.laptop,
        );
        for (final location in _locations) {
          await _pump(
            tester,
            location: location,
            size: size,
            overrides: _config(preview: true),
          );
          final atTop = tester.getRect(_button);
          // Pinned to the bottom-right viewport corner.
          expect(atTop.right, size.width - layout.margin, reason: location);
          expect(atTop.bottom, size.height - layout.margin, reason: location);

          // Mid-page (header condensed) and at the very end: unchanged.
          await _jumpTo(tester, (p) => p.maxScrollExtent / 2);
          expect(tester.getRect(_button), atTop, reason: '$location mid');
          await scrollToEnd(tester);
          expect(tester.getRect(_button), atTop, reason: '$location end');

          // The last footer line is clear of the button at the end.
          for (final f in [
            find.textContaining('All rights reserved'),
            find.text('Terms & Conditions').last,
          ]) {
            final r = tester.getRect(f);
            expect(
              r.overlaps(atTop),
              isFalse,
              reason: '$location: footer text under the button',
            );
          }
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('respects safe-area insets', (tester) async {
      setViewport(tester, const Size(375, 760));
      tester.view.viewPadding = const FakeViewPadding(right: 10, bottom: 34);
      addTearDown(tester.view.resetViewPadding);
      await tester.pumpWidget(
        buildTestApp(overrides: _config(preview: true)).app,
      );
      await tester.pumpAndSettle();
      final r = tester.getRect(_button);
      expect(r.right, 375 - 16 - 10);
      expect(r.bottom, 760 - 16 - 34);
    });

    testWidgets('adds no page height beyond the reserved footer space', (
      tester,
    ) async {
      // Same build mode (production) both times, so only the button differs.
      Future<double> extent(String? number) async {
        await _pump(tester, overrides: _config(preview: false, number: number));
        return _page(tester).maxScrollExtent;
      }

      final hidden = await extent(null);
      final shown = await extent(_testNumber);
      const reserved = 24 + 52 + 6 + 8.0; // margin + footprint + gap
      expect(
        FloatingActionsLayout.of(Breakpoint.laptop).reservedBottom(1),
        reserved,
      );
      // The Enquiry / Get a Quote button is always shown and WhatsApp shares
      // its row, so the reserved space is the same with or without WhatsApp.
      expect(shown - hidden, closeTo(0, 0.01));
    });

    testWidgets('the mobile menu opens above the button', (tester) async {
      await _pump(
        tester,
        size: const Size(375, 760),
        overrides: _config(preview: false, number: _testNumber),
      );
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      final center = tester.getCenter(_button);
      final hits = tester.hitTestOnBinding(center).path.map((e) => e.target);
      expect(
        hits.whereType<RenderObject>().any(
          (r) => r.debugCreator.toString().contains('Drawer'),
        ),
        isTrue,
      );
    });
  });

  group('social media links', () {
    testWidgets('production without URLs: no icons anywhere', (tester) async {
      await _pump(
        tester,
        size: const Size(1440, 900),
        overrides: _config(preview: false),
      );
      await scrollToEnd(tester);
      expect(find.byType(SocialMediaLinks), findsWidgets); // widgets exist…
      expect(find.byKey(const Key('social-linkedIn')), findsNothing); // …empty
      expect(_footerSocial, findsNothing);
      expect(find.text('FOLLOW US'), findsNothing);
    });

    testWidgets('footer hides links without a verified URL (also in preview)', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(tester, overrides: _config(preview: true, opened: opened));
      await scrollToEnd(tester);
      expect(find.text(SocialMediaLinks.pendingNote), findsNothing);
      final footer = find.byType(SiteFooter);
      for (final p in SocialPlatform.values) {
        expect(
          find.descendant(
            of: footer,
            matching: find.byKey(Key('social-${p.name}')),
          ),
          findsNothing,
          reason: p.label,
        );
      }
      expect(opened, isEmpty);
    });

    testWidgets('only verified URLs are shown in production and open in a '
        'new tab', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        overrides: _config(
          preview: false,
          opened: opened,
          social: const [
            SocialLink(SocialPlatform.facebook, null),
            SocialLink(SocialPlatform.instagram, 'https://example.com/fake'),
            SocialLink(SocialPlatform.linkedIn, _testLinkedIn),
            SocialLink(SocialPlatform.youtube, 'http://youtube.com/@insecure'),
          ],
        ),
      );
      await scrollToEnd(tester);
      expect(find.byKey(const Key('social-linkedIn')), findsOneWidget);
      for (final name in ['facebook', 'instagram', 'youtube']) {
        expect(find.byKey(Key('social-$name')), findsNothing, reason: name);
      }
      expect(find.text(SocialMediaLinks.pendingNote), findsNothing);
      expect(
        find.byTooltip('Ranjana Group on LinkedIn (opens in a new tab)'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('social-linkedIn')));
      expect(opened, [_testLinkedIn]);
    });

    testWidgets('header shows verified icons only at 1440 px and wider', (
      tester,
    ) async {
      for (final (width, expected) in [(1280.0, 0), (1440.0, 1), (1920.0, 1)]) {
        await _pump(
          tester,
          size: Size(width, 900),
          overrides: _config(preview: false, social: _allVerified),
        );
        // At the top of the page the footer is not built, so any icon
        // found is in the header.
        expect(
          find.byKey(const Key('social-linkedIn')),
          findsNWidgets(expected),
          reason: '$width',
        );
      }
    });

    testWidgets('header never shows placeholder icons', (tester) async {
      await _pump(
        tester,
        size: const Size(1920, 900),
        overrides: _config(preview: true),
      );
      expect(find.byKey(const Key('social-linkedIn')), findsNothing);
    });

    testWidgets('mobile drawer lists the social icons', (tester) async {
      await _pump(
        tester,
        size: const Size(375, 760),
        overrides: _config(preview: false, social: _allVerified),
      );
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      final drawer = find.byType(Drawer);
      // The icons sit at the end of the (scrollable) menu.
      await tester.scrollUntilVisible(
        find.descendant(
          of: drawer,
          matching: find.byKey(
            Key('social-${SocialPlatform.values.first.name}'),
          ),
        ),
        100,
        scrollable: find
            .descendant(of: drawer, matching: find.byType(Scrollable))
            .first,
      );
      for (final p in SocialPlatform.values) {
        expect(
          find.descendant(
            of: drawer,
            matching: find.byKey(Key('social-${p.name}')),
          ),
          findsOneWidget,
          reason: p.label,
        );
      }
    });
  });

  group('responsive footer with all icons and an active button', () {
    for (final width in kTestWidths) {
      testWidgets('${width.toInt()}px', (tester) async {
        final size = Size(width, portraitHeightFor(width));
        await expectCleanLayout(
          tester,
          buildTestApp(
            overrides: _config(
              preview: false,
              number: _testNumber,
              social: _allVerified,
            ),
          ).app,
          size: size,
        );
        // Footer icons are fully inside the viewport (no horizontal clip).
        for (final p in SocialPlatform.values) {
          final r = tester.getRect(find.byKey(Key('social-${p.name}')).last);
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(width), reason: p.label);
        }
        // Button sits inside the viewport.
        final b = tester.getRect(_button);
        expect(b.left, greaterThanOrEqualTo(0));
        expect(b.right, lessThanOrEqualTo(width));
        expect(b.bottom, lessThanOrEqualTo(size.height));
      });
    }
  });
}

Color _ringColor(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(of: _button, matching: find.byType(Container)).first,
  );
  final border = (container.decoration! as BoxDecoration).border! as Border;
  return border.top.color;
}
