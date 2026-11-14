import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Viewport widths mandated by the brief (logical px).
const kTestWidths = <double>[
  320,
  360,
  375,
  390,
  430,
  600,
  768,
  1024,
  1280,
  1366,
  1440,
  1920,
];

/// Portrait height used for phones/tablets, landscape height for desktops.
double portraitHeightFor(double width) => width < 1024 ? width * 2.1 : 900;

/// Loads the bundled Montserrat/Inter fonts so layout tests measure real
/// glyph widths instead of the test font (overflow checks are realistic).
Future<void> loadAppFonts() async {
  Future<ByteData> read(String path) async =>
      ByteData.view(Uint8List.fromList(await File(path).readAsBytes()).buffer);

  final montserrat = FontLoader('Montserrat');
  final inter = FontLoader('Inter');
  for (final w in [500, 600, 700, 800]) {
    montserrat.addFont(read('assets/fonts/Montserrat-$w.ttf'));
  }
  for (final w in [400, 500, 600, 700]) {
    inter.addFont(read('assets/fonts/Inter-$w.ttf'));
  }
  await Future.wait([montserrat.load(), inter.load()]);
}

/// Sets the test viewport to [size] at DPR 1 and resets it after the test.
void setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Pumps [app] at [size] with [textScale] and fails the test if any layout
/// error (RenderFlex overflow, unbounded constraints, etc.) is reported.
///
/// Page content is lazily laid out, so the page is then scrolled step by
/// step to the very end (footer included) and checked again at each step.
Future<void> expectCleanLayout(
  WidgetTester tester,
  Widget app, {
  required Size size,
  double textScale = 1.0,
}) async {
  setViewport(tester, size);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final where =
      '${size.width.toInt()}x${size.height.toInt()} (text scale $textScale)';

  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  _expectNoError(tester, 'Layout error at $where');

  await scrollToEnd(
    tester,
    onStep: () {
      _expectNoError(tester, 'Layout error while scrolling at $where');
    },
  );
}

/// Scrolls the page's main [CustomScrollView] to the end one viewport at a
/// time (so every lazily built section gets laid out).
Future<void> scrollToEnd(WidgetTester tester, {VoidCallback? onStep}) async {
  final scrollables = find.descendant(
    of: find.byType(CustomScrollView),
    matching: find.byType(Scrollable),
  );
  if (scrollables.evaluate().isEmpty) return;
  final position = tester.state<ScrollableState>(scrollables.first).position;

  for (var i = 0; i < 200; i++) {
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + position.viewportDimension * 0.9).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
    await tester.pump();
    onStep?.call();
  }
  await tester.pumpAndSettle();
  onStep?.call();
}

void _expectNoError(WidgetTester tester, String reason) {
  final error = tester.takeException();
  expect(error, isNull, reason: '$reason: $error');
}
