import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/app.dart';
import 'package:ranjana_group/app/theme/app_typography.dart';

import '../helpers/responsive_harness.dart';

/// Renders the app at every viewport width from the brief, in portrait and
/// landscape, at 1x and 2x text scale, and fails on any layout error.
void main() {
  setUpAll(loadAppFonts);

  for (final width in kTestWidths) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'no layout errors at ${width.toInt()}px portrait, text x$scale',
        (tester) async {
          await expectCleanLayout(
            tester,
            const RanjanaApp(),
            size: Size(width, portraitHeightFor(width)),
            textScale: scale,
          );
        },
      );
    }

    testWidgets('no layout errors at ${width.toInt()}px landscape', (
      tester,
    ) async {
      // Landscape: swap to a short viewport (e.g. a phone turned sideways).
      await expectCleanLayout(
        tester,
        const RanjanaApp(),
        size: Size(
          width < 1024 ? width * 2 : width,
          width < 1024 ? width : 700,
        ),
      );
    });
  }

  testWidgets('hero type scale grows with viewport', (tester) async {
    Future<double> heroSize(double width) async {
      setViewport(tester, Size(width, 1200));
      await tester.pumpWidget(const RanjanaApp());
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(Scaffold));
      return Theme.of(ctx).textTheme.displayLarge!.fontSize!;
    }

    final small = await heroSize(320);
    final mid = await heroSize(768);
    final large = await heroSize(1920);
    expect(small, lessThan(mid));
    expect(mid, lessThan(large));
  });

  testWidgets('theme uses bundled brand fonts', (tester) async {
    setViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(const RanjanaApp());
    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(
      theme.textTheme.headlineLarge!.fontFamily,
      AppTypography.headingFamily,
    );
    expect(theme.textTheme.bodyMedium!.fontFamily, AppTypography.bodyFamily);
  });
}
