import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';

import '../helpers/app_harness.dart';
import '../helpers/responsive_harness.dart';

/// Every route x every brief width x (portrait 1x, portrait 2x text,
/// landscape) — fails on any overflow or layout error, footer included.
void main() {
  setUpAll(loadAppFonts);

  final locations = [
    for (final r in AppRoutes.all.where((r) => !r.isDynamic)) r.path,
    AppRoutes.productPath('demo-product-a'),
    AppRoutes.productPath('unknown-product-slug'),
    AppRoutes.productsPath({'category': 'demo-category-1'}),
    AppRoutes.productsPath({'q': 'no-match-term'}),
    AppRoutes.newsArticlePath('demo-article-company-update'),
    AppRoutes.newsArticlePath('unknown-article-slug'),
    AppRoutes.contactPath(product: 'demo-product-a'),
    '/missing-page',
  ];

  for (final location in locations) {
    group('layout $location', () {
      for (final width in kTestWidths) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('${width.toInt()}px portrait x$scale', (tester) async {
            await expectCleanLayout(
              tester,
              buildTestApp(location: location).app,
              size: Size(width, portraitHeightFor(width)),
              textScale: scale,
            );
          });
        }
        testWidgets('${width.toInt()}px landscape', (tester) async {
          await expectCleanLayout(
            tester,
            buildTestApp(location: location).app,
            size: Size(
              width < 1024 ? width * 2 : width,
              width < 1024 ? width : 700,
            ),
          );
        });
      }
    });
  }

  // Open drawer must also fit at the narrowest width and largest text.
  for (final scale in [1.0, 2.0]) {
    testWidgets('drawer layout at 320px x$scale', (tester) async {
      await expectCleanLayout(
        tester,
        buildTestApp().app,
        size: const Size(320, 640),
        textScale: scale,
      );
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
