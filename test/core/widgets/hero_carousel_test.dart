import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/theme/app_motion.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/core/widgets/hero_carousel.dart';

import '../../helpers/responsive_harness.dart';

const _interval = AppMotion.heroInterval;

/// Text slides for testing the carousel component itself (headline, body,
/// buttons and controls). The homepage currently uses image-only banners;
/// those are covered in the homepage tests.
final _slides = <HeroSlide>[
  for (final (i, image) in const [
    SiteImages.usedOilDrums,
    SiteImages.storageTanks,
    SiteImages.productionLine,
    SiteImages.sustainability,
  ].indexed)
    HeroSlide(
      headline: 'Test headline ${i + 1}',
      highlight: 'headline',
      body: 'Test body text for slide ${i + 1}.',
      image: image,
      primary: const SlideAction('Explore Products', '/products'),
      secondary: const SlideAction('Get a Quote', '/contact'),
    ),
];

/// Hosts the carousel with real routes so CTA navigation can be asserted.
Future<GoRouter> _pump(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  bool reduceMotion = false,
  double textScale = 1,
  double topInset = 0,
  bool ambientMotion = false,
  bool settle = true,
}) async {
  setViewport(tester, size);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: ListView(
            children: [
              HeroCarousel(
                key: const Key('carousel'),
                slides: _slides,
                topInset: topInset,
                ambientMotion: ambientMotion,
              ),
            ],
          ),
        ),
      ),
      GoRoute(path: '/products', builder: (_, _) => const Text('PRODUCTS')),
      GoRoute(path: '/contact', builder: (_, _) => const Text('CONTACT')),
    ],
  );
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        disableAnimations: reduceMotion,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp.router(
        theme: AppTheme.forBreakpoint(Breakpoint.fromWidth(size.width)),
        routerConfig: router,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
  return router;
}

/// Labels in the live semantics tree (what assistive technology receives).
/// Element-based finders can see stale semantics of excluded subtrees.
List<String> _announced(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return labels;
}

HeroCarouselState _state(WidgetTester tester) =>
    tester.state<HeroCarouselState>(find.byKey(const Key('carousel')));

void main() {
  testWidgets('starts on slide 1 and auto-advances, wrapping around', (
    tester,
  ) async {
    await _pump(tester);
    expect(_state(tester).index, 0);
    expect(_state(tester).isAutoplaying, isTrue);
    // Check right after each tick (settling animations between ticks
    // would let the clock run past the next tick).
    for (final expected in [1, 2, 3, 0]) {
      await tester.pump(_interval);
      expect(_state(tester).index, expected);
    }
  });

  testWidgets('next / previous buttons navigate and wrap', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('hero-next')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    await tester.tap(find.byKey(const Key('hero-prev')));
    await tester.tap(find.byKey(const Key('hero-prev')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 3);
  });

  testWidgets('pagination dots jump to a slide', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('hero-dot-2')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 2);
  });

  testWidgets('manual navigation restarts the countdown', (tester) async {
    await _pump(tester);
    await tester.pump(_interval - const Duration(seconds: 2));
    await tester.tap(find.byKey(const Key('hero-next')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    // Well into a new interval after the click: no auto-advance yet
    // (the countdown restarted).
    await tester.pump(_interval - const Duration(seconds: 2));
    expect(_state(tester).index, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 2);
  });

  testWidgets('pause button stops and resumes autoplay', (tester) async {
    await _pump(tester);
    expect(find.byTooltip('Pause slideshow'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hero-pause')));
    await tester.pumpAndSettle();
    expect(_state(tester).isPausedByUser, isTrue);
    expect(_state(tester).isAutoplaying, isFalse);
    expect(find.byTooltip('Play slideshow'), findsOneWidget);

    await tester.pump(_interval * 3);
    expect(_state(tester).index, 0);

    await tester.tap(find.byKey(const Key('hero-pause')));
    await tester.pumpAndSettle();
    expect(_state(tester).isAutoplaying, isTrue);
    await tester.pump(_interval);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
  });

  testWidgets('keeps rotating while the mouse is over it', (tester) async {
    await _pump(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byKey(const Key('carousel'))));
    await tester.pump();
    expect(_state(tester).isAutoplaying, isTrue);
    await tester.pump(_interval);
    expect(_state(tester).index, 1);
  });

  testWidgets('keyboard: arrow keys navigate; autoplay continues', (
    tester,
  ) async {
    await _pump(tester);
    // Move keyboard focus onto a control inside the carousel.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_state(tester).isAutoplaying, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 3);
  });

  testWidgets('swipe left/right changes slides', (tester) async {
    await _pump(tester, size: const Size(375, 812));
    final center = tester.getCenter(find.byKey(const Key('carousel')));
    await tester.flingFrom(center, const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    await tester.flingFrom(center, const Offset(300, 0), 1500);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 0);
  });

  testWidgets('reduced motion: no autoplay and no pause control', (
    tester,
  ) async {
    await _pump(tester, reduceMotion: true);
    expect(_state(tester).isAutoplaying, isFalse);
    expect(find.byKey(const Key('hero-pause')), findsNothing);
    await tester.pump(_interval * 2);
    expect(_state(tester).index, 0);
    // Manual navigation still works.
    await tester.tap(find.byKey(const Key('hero-next')));
    await tester.pump();
    expect(_state(tester).index, 1);
  });

  testWidgets('only the active slide is announced and focusable', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);
    expect(_announced(tester), contains('Slide 1 of 4'));
    expect(_announced(tester), isNot(contains('Slide 2 of 4')));

    final hiddenButton = find.descendant(
      of: find.byKey(const Key('hero-slide-1')),
      matching: find.byType(FilledButton),
    );
    final exclusions = tester.widgetList<ExcludeFocus>(
      find.ancestor(of: hiddenButton, matching: find.byType(ExcludeFocus)),
    );
    expect(exclusions.any((e) => e.excluding), isTrue);

    await tester.tap(find.byKey(const Key('hero-next')));
    await tester.pumpAndSettle();
    expect(_announced(tester), contains('Slide 2 of 4'));
    expect(_announced(tester), isNot(contains('Slide 1 of 4')));
    semantics.dispose();
  });

  testWidgets('call-to-action buttons navigate', (tester) async {
    var router = await _pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('hero-slide-0')),
        matching: find.text('Explore Products'),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/products');

    router = await _pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('hero-slide-0')),
        matching: find.text('Get a Quote'),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/contact');
  });

  group('stable layout', () {
    testWidgets('height does not change between slides', (tester) async {
      await _pump(tester);
      final heights = <double>[];
      for (var i = 0; i < _slides.length; i++) {
        heights.add(tester.getSize(find.byKey(const Key('carousel'))).height);
        await tester.tap(find.byKey(const Key('hero-next')));
        await tester.pumpAndSettle();
      }
      expect(heights.toSet().length, 1);
    });

    for (final width in kTestWidths) {
      for (final height in [900.0, width * 0.56]) {
        testWidgets('fills the screen as designed, no overflow: '
            '${width.toInt()}x${height.toInt()}', (tester) async {
          await _pump(tester, size: Size(width, height));
          expect(tester.takeException(), isNull);
          final h = tester.getSize(find.byKey(const Key('carousel'))).height;
          final bp = Breakpoint.fromWidth(width);
          // Laptop and up, landscape: a 16:9 picture area (capped at the
          // screen height). Smaller screens: the viewport-based target.
          final target = bp >= Breakpoint.laptop && width / height >= 1.3
              ? (width * 9 / 16).clamp(0.0, height)
              : HeroCarousel.targetHeight(bp, height);
          // Never shorter than the target; taller only if content needs it.
          expect(h, greaterThanOrEqualTo(target - 0.5));
        });
      }
    }

    test('full screen on tablet/desktop, 85% on phones, capped', () {
      expect(HeroCarousel.targetHeight(Breakpoint.laptop, 900), 900);
      expect(HeroCarousel.targetHeight(Breakpoint.tablet, 1024), 1024);
      expect(HeroCarousel.targetHeight(Breakpoint.mobile, 800), 800 * 0.85);
      expect(
        HeroCarousel.targetHeight(Breakpoint.xl, 3000),
        HeroCarousel.maxHeight,
      );
    });

    testWidgets('desktop: a 16:9 picture area when content fits', (
      tester,
    ) async {
      await _pump(tester, size: const Size(1440, 900));
      expect(
        tester.getSize(find.byKey(const Key('carousel'))).height,
        1440 * 9 / 16,
      );
    });

    testWidgets('landscape phone: grows to fit its content, never clips', (
      tester,
    ) async {
      await _pump(tester, size: const Size(812, 375));
      expect(tester.takeException(), isNull);
      final carousel = tester.getRect(find.byKey(const Key('carousel')));
      final cta = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('hero-slide-0')),
              matching: find.byType(FilledButton),
            )
            .first,
      );
      expect(cta.bottom, lessThanOrEqualTo(carousel.bottom));
    });

    testWidgets('content is pushed below a floating header', (tester) async {
      await _pump(tester, topInset: 80);
      final headline = tester.getTopLeft(
        find
            .descendant(
              of: find.byKey(const Key('hero-slide-0')),
              matching: find.byType(RichText),
            )
            .first,
      );
      expect(headline.dy, greaterThan(80));
    });

    group('slow image zoom', () {
      Finder zooms() => find.byKey(const ValueKey('hero-zoom'));

      testWidgets('only on the active slide when ambient motion is on', (
        tester,
      ) async {
        await _pump(tester, ambientMotion: true, settle: false);
        expect(zooms(), findsOneWidget);
        // Let it run partway; no exceptions, slide still 0.
        await tester.pump(const Duration(seconds: 3));
        expect(zooms(), findsOneWidget);
        // Unmount so the running zoom and autoplay timer end cleanly.
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('off by default and with reduced motion', (tester) async {
        await _pump(tester);
        expect(zooms(), findsNothing);
        await _pump(tester, ambientMotion: true, reduceMotion: true);
        expect(zooms(), findsNothing);
      });
    });

    testWidgets('320 px at 2x text grows instead of clipping', (tester) async {
      await _pump(tester, size: const Size(320, 700), textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('cinematic transitions', () {
    double headlineOpacity(WidgetTester tester, int slide) {
      final headline = find
          .descendant(
            of: find.byKey(Key('hero-slide-$slide')),
            matching: find.byType(RichText),
          )
          .first;
      var o = 1.0;
      for (final w in tester.widgetList(
        find.ancestor(of: headline, matching: find.byType(Opacity)),
      )) {
        o *= (w as Opacity).opacity;
      }
      return o;
    }

    Finder backgrounds() => find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('hero-bg-'),
    );

    testWidgets('new text waits for the old text, then enters', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('hero-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Mid-way: old headline fading out, new one not shown yet.
      expect(headlineOpacity(tester, 1), 0);
      await tester.pumpAndSettle();
      expect(headlineOpacity(tester, 1), 1);
      // The old slide's text is fully hidden.
      final old = tester.widget<AnimatedOpacity>(
        find
            .descendant(
              of: find.byKey(const Key('hero-slide-0')),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      );
      expect(old.opacity, 0);
    });

    testWidgets('only the outgoing and incoming photos are mounted', (
      tester,
    ) async {
      await _pump(tester);
      expect(backgrounds(), findsOneWidget);
      await tester.tap(find.byKey(const Key('hero-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(backgrounds(), findsNWidgets(2), reason: 'cross-fading');
      await tester.pumpAndSettle();
      expect(backgrounds(), findsOneWidget);
    });

    testWidgets('counter shows the current slide', (tester) async {
      await _pump(tester);
      String counter() => tester
          .widget<RichText>(
            find.descendant(
              of: find.byKey(const Key('hero-counter')),
              matching: find.byType(RichText),
            ),
          )
          .text
          .toPlainText();
      expect(counter(), '01 / 04');
      await tester.tap(find.byKey(const Key('hero-next')));
      await tester.pumpAndSettle();
      expect(counter(), '02 / 04');
    });

    testWidgets('reduced motion: new text is shown immediately', (
      tester,
    ) async {
      await _pump(tester, reduceMotion: true);
      await tester.tap(find.byKey(const Key('hero-next')));
      await tester.pump();
      expect(headlineOpacity(tester, 1), 1);
      expect(backgrounds(), findsOneWidget);
    });

    testWidgets('progress bar fills over the slide (ambient motion)', (
      tester,
    ) async {
      await _pump(tester, ambientMotion: true, settle: false);
      double fill() => tester
          .widget<FractionallySizedBox>(
            find.descendant(
              of: find.byKey(const Key('hero-dot-0')),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .widthFactor!;
      await tester.pump(_interval ~/ 2);
      expect(fill(), closeTo(0.5, 0.05));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('arrows on tablet and up; phones use swipe and segments', (
      tester,
    ) async {
      await _pump(tester, size: const Size(768, 1024));
      expect(find.byKey(const Key('hero-next')), findsOneWidget);
      await _pump(tester, size: const Size(390, 844));
      expect(find.byKey(const Key('hero-next')), findsNothing);
      expect(find.byKey(const Key('hero-dot-0')), findsOneWidget);
      expect(find.byKey(const Key('hero-pause')), findsOneWidget);
    });
  });
}
