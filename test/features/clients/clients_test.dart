import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/state/motion_providers.dart';
import 'package:ranjana_group/core/state/site_links_providers.dart';
import 'package:ranjana_group/core/widgets/auto_scroll_marquee.dart';
import 'package:ranjana_group/features/clients/domain/client.dart';
import 'package:ranjana_group/features/clients/presentation/content/clients_content.dart';
import 'package:ranjana_group/features/clients/presentation/providers/clients_provider.dart';
import 'package:ranjana_group/features/clients/presentation/widgets/client_card.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

const _clients = ClientsContent.clients;

int _words(String s) => s.trim().split(RegExp(r'\s+')).length;

/// Test-only company (not a real client).
Client _sample({
  String id = 'sample',
  bool relationship = false,
  bool disclosure = false,
  ImagePermissionStatus permission = ImagePermissionStatus.notRequested,
  String? website = 'https://example.com',
}) => Client(
  id: id,
  shortName: 'Sample $id',
  companyName: 'Sample $id Limited',
  shortDescription: 'Test-only description for $id.',
  logoAssetPath: 'assets/images/clients/$id.png',
  officialWebsite: website,
  imagePermissionStatus: permission,
  relationshipVerified: relationship,
  publicDisclosureApproved: disclosure,
);

void main() {
  group('client data', () {
    test('exactly the five supplied companies, in order', () {
      expect(_clients.map((c) => (c.id, c.shortName, c.companyName)), [
        ('bpcl', 'BPCL', 'Bharat Petroleum Corporation Limited'),
        ('iocl', 'IOCL', 'Indian Oil Corporation Limited'),
        ('hpcl', 'HPCL', 'Hindustan Petroleum Corporation Limited'),
        ('jiobp', 'Jio-bp', 'Reliance BP Mobility Limited'),
        ('gulf_oil', 'Gulf Oil', 'Gulf Oil Lubricants India Limited'),
      ]);
    });

    test('all five confirmed by the site owner; still no logo files', () {
      for (final c in _clients) {
        expect(c.relationshipVerified, isTrue, reason: c.id);
        expect(c.publicDisclosureApproved, isTrue, reason: c.id);
        expect(c.isPublishable, isTrue, reason: c.id);
        expect(
          c.imagePermissionStatus,
          ImagePermissionStatus.notRequested,
          reason: c.id,
        );
        expect(c.logoAssetPath, isNull, reason: c.id);
        expect(c.imageSourceUrl, isNull, reason: c.id);
        expect(c.displayLogo, isNull, reason: c.id);
      }
    });

    test('descriptions: 30–50 words, sourced, neutral (no relationship)', () {
      const banned = [
        'ranjana',
        'partner',
        'supplier to',
        'our client',
        'trusted',
        'works with',
        'endorse',
      ];
      for (final c in _clients) {
        final words = _words(c.shortDescription);
        expect(words, inInclusiveRange(30, 50), reason: '${c.id}: $words');
        expect(c.descriptionSources, isNotEmpty, reason: c.id);
        for (final s in c.descriptionSources) {
          expect(Uri.parse(s).scheme, 'https', reason: s);
        }
        final d = c.shortDescription.toLowerCase();
        for (final w in banned) {
          expect(d, isNot(contains(w)), reason: '${c.id}: "$w"');
        }
      }
    });

    test('official websites are https on the companies\' own domains', () {
      expect(_clients.map((c) => c.websiteUri?.host), [
        'www.bharatpetroleum.in',
        'iocl.com',
        'hindustanpetroleum.com',
        'www.jiobp.com',
        'india.gulfoilltd.com',
      ]);
    });

    test('logo renders only with granted permission', () {
      for (final p in ImagePermissionStatus.values) {
        expect(
          _sample(permission: p).displayLogo,
          p == ImagePermissionStatus.granted
              ? 'assets/images/clients/sample.png'
              : null,
          reason: p.name,
        );
      }
    });

    test('website link requires a valid https URL', () {
      expect(_sample(website: 'http://example.com').websiteUri, isNull);
      expect(_sample(website: 'not a url').websiteUri, isNull);
      expect(_sample(website: null).websiteUri, isNull);
      expect(_sample().websiteUri, Uri.parse('https://example.com'));
    });
  });

  group('visibility rules', () {
    test('confirmed clients show in production and preview, no warning', () {
      for (final preview in [false, true]) {
        final shown = ClientVisibility.visible(_clients, preview: preview);
        expect(shown, hasLength(5), reason: 'preview: $preview');
        expect(ClientVisibility.needsUnverifiedBanner(shown), isFalse);
      }
    });

    test('production needs BOTH relationship and disclosure approval', () {
      final all = [
        _sample(id: 'a', relationship: true),
        _sample(id: 'b', disclosure: true),
        _sample(id: 'c', relationship: true, disclosure: true),
      ];
      final shown = ClientVisibility.visible(all, preview: false);
      expect(shown.map((c) => c.id), ['c']);
      expect(ClientVisibility.needsUnverifiedBanner(shown), isFalse);
    });

    test('provider follows the build mode', () {
      for (final (preview, count) in [(false, 5), (true, 5)]) {
        final c = ProviderContainer(
          overrides: [clientsPreviewModeProvider.overrideWithValue(preview)],
        );
        addTearDown(c.dispose);
        expect(c.read(visibleClientsProvider), hasLength(count));
      }
    });
  });

  group('Our Clients section on the homepage', () {
    Future<List<String>> openHome(
      WidgetTester tester,
      List<Override> overrides, {
      Size size = const Size(1280, 900),
    }) async {
      final opened = <String>[];
      setViewport(tester, size);
      await tester.pumpWidget(
        buildTestApp(
          overrides: [
            ...overrides,
            externalUrlOpenerProvider.overrideWithValue((u) async {
              opened.add(u);
              return true;
            }),
          ],
        ).app,
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('preview: note, five cards, logo placeholders, status', (
      tester,
    ) async {
      final opened = await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(true),
      ]);
      await scrollPageTo(tester, find.byKey(const Key('clients-marquee')));

      // All five are confirmed: no "unverified" warning any more.
      expect(find.text(ClientVisibility.unverifiedBanner), findsNothing);
      expect(
        find.byKey(const Key('clients-general-info-note')),
        findsOneWidget,
      );
      for (final c in _clients) {
        expect(
          find.byKey(Key('client-card-${c.id}')),
          findsOneWidget,
          reason: c.id,
        );
        expect(find.text(c.shortDescription), findsOneWidget);
      }
      expect(
        find.descendant(
          of: find.byType(ClientCard),
          matching: find.byType(Image),
        ),
        findsNothing,
        reason: 'no logos without written permission',
      );
      expect(find.text(ClientCard.logoPendingLabel), findsNWidgets(5));
      expect(find.text('Logo permission: Not requested'), findsNWidgets(5));
      expect(find.text('Relationship verified'), findsNWidgets(5));

      // Official website link opens externally.
      final link = find.byKey(const Key('client-website-iocl'));
      await scrollPageTo(tester, link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      expect(opened, ['https://iocl.com']);
    });

    testWidgets('cards share one height; logo frame is fixed-size', (
      tester,
    ) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(true),
      ]);
      await scrollPageTo(tester, find.byKey(const Key('clients-marquee')));
      final heights = {
        for (final c in _clients)
          tester.getSize(find.byKey(Key('client-card-${c.id}'))).height,
      };
      expect(heights, hasLength(1));
      for (final s
          in tester
              .widgetList(find.byKey(const Key('client-logo-box')))
              .map((w) => (w as Container).constraints?.maxHeight)) {
        expect(s, ClientCard.logoBoxHeight);
      }
    });

    testWidgets(
      'production: the five confirmed clients are shown, no warning',
      (tester) async {
        await openHome(tester, [
          clientsPreviewModeProvider.overrideWithValue(false),
        ]);
        await scrollPageTo(tester, find.byKey(const Key('clients-marquee')));
        expect(find.byKey(const Key('clients-section')), findsOneWidget);
        for (final c in _clients) {
          expect(
            find.byKey(Key('client-card-${c.id}')),
            findsOneWidget,
            reason: c.id,
          );
        }
        expect(find.text(ClientVisibility.unverifiedBanner), findsNothing);
        // No empty logo frames on the live site (no approved logos yet).
      expect(find.byKey(const Key('client-logo-box')), findsNothing);
      // Status chips and the general-info note are preview-only.
        expect(find.text('Relationship verified'), findsNothing);
        expect(
          find.byKey(const Key('clients-general-info-note')),
          findsNothing,
        );
      },
    );

    testWidgets('production: unconfirmed clients are not rendered at all', (
      tester,
    ) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(false),
        clientsSourceProvider.overrideWithValue([_sample(id: 'pending')]),
      ]);
      // Check every scroll position (sections are built lazily).
      final page = find.byType(Scrollable).first;
      for (var i = 0; i < 40; i++) {
        expect(find.byKey(const Key('clients-section')), findsNothing);
        await tester.drag(page, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('production with a fully approved company: shown without '
        'warning or status chips', (tester) async {
      await openHome(tester, [
        clientsPreviewModeProvider.overrideWithValue(false),
        clientsSourceProvider.overrideWithValue([
          _sample(id: 'ok', relationship: true, disclosure: true),
          _sample(id: 'pending'),
        ]),
      ]);
      await scrollPageTo(tester, find.byKey(const Key('client-card-ok')));
      expect(find.byKey(const Key('client-card-pending')), findsNothing);
      expect(find.text(ClientVisibility.unverifiedBanner), findsNothing);
      expect(find.byKey(const Key('clients-general-info-note')), findsNothing);
      expect(find.textContaining('Logo permission'), findsNothing);
    });

    for (final width in [320.0, 375.0, 599.0, 768.0]) {
      testWidgets('cards fit the screen at ${width.toInt()}px', (tester) async {
        await openHome(tester, [
          clientsPreviewModeProvider.overrideWithValue(true),
        ], size: Size(width, 800));
        await scrollPageTo(tester, find.byKey(const Key('clients-marquee')));
        final card = tester.getSize(find.byKey(const Key('client-card-bpcl')));
        expect(card.width, lessThan(width));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('AutoScrollMarquee', () {
    const itemWidth = 200.0;
    const spacing = 20.0;
    const count = 5;
    const setWidth = count * (itemWidth + spacing);

    late GlobalKey<AutoScrollMarqueeState> key;

    Future<void> pumpMarquee(
      WidgetTester tester, {
      bool autoplay = true,
      bool reduceMotion = false,
      double width = 800,
    }) async {
      key = GlobalKey();
      setViewport(tester, Size(width, 600));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [ambientMotionProvider.overrideWithValue(autoplay)],
          child: MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 600),
                disableAnimations: reduceMotion,
              ),
              child: Scaffold(
                body: Center(
                  child: AutoScrollMarquee(
                    key: key,
                    itemWidth: itemWidth,
                    spacing: spacing,
                    speed: 100,
                    items: [
                      for (var i = 0; i < count; i++)
                        Container(
                          key: Key('item-$i'),
                          color: Colors.grey,
                          // Different text lengths → different natural
                          // heights; the strip must equalise them.
                          child: Column(
                            children: [
                              Text('Item $i ${'word ' * (i * 8)}'),
                              TextButton(
                                onPressed: () {},
                                child: Text('Action $i'),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    double offset() => key.currentState!.offset;

    Future<void> advance(WidgetTester tester, double seconds) async {
      final steps = (seconds * 20).round();
      for (var i = 0; i < steps; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('moves right-to-left at a steady speed', (tester) async {
      await pumpMarquee(tester);
      expect(key.currentState!.isAnimating, isTrue);
      await advance(tester, 2); // ease-in
      final a = offset();
      await advance(tester, 1);
      final b = offset();
      await advance(tester, 1);
      final c = offset();
      expect(b - a, closeTo(100, 5)); // 100 px/s; content moves left
      expect(c - b, closeTo(100, 5));
    });

    testWidgets('seamless loop: offset wraps within one set, no gaps', (
      tester,
    ) async {
      await pumpMarquee(tester, width: 1400);
      final viewport = tester.getRect(find.byKey(const Key('marquee-scroll')));
      for (var t = 0; t < 30; t++) {
        await advance(tester, 1);
        expect(offset(), inInclusiveRange(setWidth, 2 * setWidth));
        // The strip is always fully covered by item copies.
        final rightmost = find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('marquee-'),
            )
            .evaluate()
            .map((e) => tester.getRect(find.byWidget(e.widget)).right)
            .reduce((a, b) => a > b ? a : b);
        expect(rightmost, greaterThanOrEqualTo(viewport.right));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('items share the tallest item\'s height', (tester) async {
      await pumpMarquee(tester, autoplay: false);
      final heights = {
        for (var i = 0; i < count; i++)
          tester.getSize(find.byKey(Key('item-$i'))).height,
      };
      expect(heights, hasLength(1));
    });

    testWidgets('pauses on hover and resumes smoothly afterwards', (
      tester,
    ) async {
      await pumpMarquee(tester);
      await advance(tester, 2);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const Key('marquee-scroll'))),
      );
      await advance(tester, 2); // ease out
      final paused = offset();
      await advance(tester, 1);
      expect(offset(), closeTo(paused, 0.5));

      await mouse.moveTo(const Offset(5, 590)); // leave
      await advance(tester, 0.2);
      final early = offset() - paused;
      await advance(tester, 2);
      final later = offset();
      expect(early, lessThan(20), reason: 'eases back in, no jump');
      expect(later, greaterThan(paused + 100));
    });

    testWidgets('pauses while keyboard focus is inside', (tester) async {
      await pumpMarquee(tester);
      await advance(tester, 2);
      Focus.of(tester.element(find.text('Action 0').first)).requestFocus();
      await advance(tester, 2);
      final paused = offset();
      await advance(tester, 1);
      expect(offset(), closeTo(paused, 0.5));
    });

    testWidgets('touch: can be swiped; pauses, then resumes', (tester) async {
      await pumpMarquee(tester);
      await advance(tester, 2);
      final before = offset();
      final touch = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('marquee-scroll'))),
      );
      await touch.moveBy(const Offset(-20, 0)); // past touch slop
      await tester.pump();
      await touch.moveBy(const Offset(-150, 0));
      await tester.pump();
      expect(offset(), greaterThan(before + 100), reason: 'swipe scrolls');
      final held = offset();
      await advance(tester, 1);
      expect(offset(), closeTo(held, 0.5), reason: 'no auto-move while held');
      await touch.up();
      await advance(tester, 1.5 + 2.5); // resume delay + ease-in
      final a = offset();
      await advance(tester, 1);
      expect(offset() - a, greaterThan(50));
    });

    testWidgets('visible pause button stops and restarts the motion', (
      tester,
    ) async {
      await pumpMarquee(tester);
      await advance(tester, 2);
      await tester.tap(find.byKey(const Key('marquee-pause')));
      await advance(tester, 2);
      final paused = offset();
      await advance(tester, 1);
      expect(offset(), closeTo(paused, 0.5));
      expect(find.byTooltip('Resume scrolling'), findsOneWidget);
      await tester.tap(find.byKey(const Key('marquee-pause')));
      await advance(tester, 3);
      expect(offset(), greaterThan(paused + 100));
    });

    testWidgets('reduced motion: still row, one copy, prev/next buttons', (
      tester,
    ) async {
      await pumpMarquee(tester, reduceMotion: true);
      expect(key.currentState!.isAnimating, isFalse);
      expect(find.byKey(const Key('marquee-pause')), findsNothing);
      expect(find.text('Action 0'), findsOneWidget, reason: 'no repeats');
      expect(offset(), 0);
      await tester.tap(find.byKey(const Key('marquee-next')));
      await tester.pump();
      expect(offset(), itemWidth + spacing);
      await tester.tap(find.byKey(const Key('marquee-prev')));
      await tester.pump();
      expect(offset(), 0);
    });

    testWidgets('repeated copies are hidden from screen readers and keyboard', (
      tester,
    ) async {
      await pumpMarquee(tester);
      expect(find.text('Action 0'), findsWidgets);
      final copies = find.ancestor(
        of: find.text('Action 0'),
        matching: find.byType(ExcludeSemantics),
      );
      expect(
        copies.evaluate().length,
        find.text('Action 0').evaluate().length - 1,
      );
    });
  });
}
