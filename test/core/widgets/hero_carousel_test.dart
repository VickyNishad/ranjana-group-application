import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ranjana_group/app/theme/app_theme.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';
import 'package:ranjana_group/core/widgets/hero_carousel.dart';
import 'package:ranjana_group/features/home/presentation/content/hero_slides.dart';

import '../../helpers/responsive_harness.dart';

const _interval = Duration(seconds: 6);

/// Hosts the carousel with real routes so CTA navigation can be asserted.
Future<GoRouter> _pump(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  bool reduceMotion = false,
  double textScale = 1,
}) async {
  setViewport(tester, size);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: ListView(
            children: const [
              HeroCarousel(key: Key('carousel'), slides: HeroSlides.slides),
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
  await tester.pumpAndSettle();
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
    for (final expected in [1, 2, 0]) {
      await tester.pump(_interval);
      await tester.pumpAndSettle();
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
    expect(_state(tester).index, 2);
  });

  testWidgets('pagination dots jump to a slide', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('hero-dot-2')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 2);
  });

  testWidgets('manual navigation restarts the countdown', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.byKey(const Key('hero-next')));
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    // 5 s after the click: no auto-advance yet (full interval restarted).
    await tester.pump(const Duration(seconds: 5));
    expect(_state(tester).index, 1);
    await tester.pump(const Duration(seconds: 1));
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

  testWidgets('hovering pauses autoplay; leaving resumes it', (tester) async {
    await _pump(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byKey(const Key('carousel'))));
    await tester.pump();
    expect(_state(tester).isAutoplaying, isFalse);
    await tester.pump(_interval * 2);
    expect(_state(tester).index, 0);

    await mouse.moveTo(const Offset(5, 899)); // outside the carousel
    await tester.pump();
    expect(_state(tester).isAutoplaying, isTrue);
  });

  testWidgets('keyboard: focus pauses; arrow keys navigate', (tester) async {
    await _pump(tester);
    // Tab until a carousel control has focus.
    for (var i = 0; i < 12 && _state(tester).isAutoplaying; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_state(tester).isAutoplaying, isFalse, reason: 'focus pauses');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(_state(tester).index, 2);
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
    expect(_announced(tester), contains('Slide 1 of 3'));
    expect(_announced(tester), isNot(contains('Slide 2 of 3')));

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
    expect(_announced(tester), contains('Slide 2 of 3'));
    expect(_announced(tester), isNot(contains('Slide 1 of 3')));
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
        matching: find.text('Request a Quote'),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/contact');
  });

  group('stable layout', () {
    testWidgets('height does not change between slides', (tester) async {
      await _pump(tester);
      final heights = <double>[];
      for (var i = 0; i < HeroSlides.slides.length; i++) {
        heights.add(tester.getSize(find.byKey(const Key('carousel'))).height);
        await tester.tap(find.byKey(const Key('hero-next')));
        await tester.pumpAndSettle();
      }
      expect(heights.toSet().length, 1);
    });

    for (final width in kTestWidths) {
      testWidgets('meets the minimum height, no overflow at $width px', (
        tester,
      ) async {
        await _pump(tester, size: Size(width, 900));
        expect(tester.takeException(), isNull);
        final h = tester.getSize(find.byKey(const Key('carousel'))).height;
        final min = HeroCarousel.minHeights.resolve(
          Breakpoint.fromWidth(width),
        );
        expect(h, greaterThanOrEqualTo(min.clamp(0, 900 * 0.85)));
      });
    }

    testWidgets('320 px at 2x text grows instead of clipping', (tester) async {
      await _pump(tester, size: const Size(320, 700), textScale: 2);
      expect(tester.takeException(), isNull);
    });
  });
}
