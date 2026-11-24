import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';
import 'package:ranjana_group/core/constants/site_images.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/brand_wordmark.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_header.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';

/// Screen-reader regressions:
/// * the nested page route must not hide the site header (BlockSemantics);
/// * section content must not collapse into one merged node.
void main() {
  final locations = [
    for (final r in AppRoutes.all.where((r) => !r.isDynamic)) r.path,
    AppRoutes.productPath('base-oil'),
  ];

  for (final location in locations) {
    for (final size in const [Size(1280, 900), Size(375, 812)]) {
      testWidgets('header is exposed to screen readers on $location '
          '(${size.width.toInt()}px)', (tester) async {
        setViewport(tester, size);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(buildTestApp(location: location).app);
        await tester.pumpAndSettle();

        final headerLogo = find.descendant(
          of: find.byType(SiteHeader),
          matching: find.byType(BrandWordmark),
        );
        expect(
          tester.getSemantics(headerLogo),
          isSemantics(label: 'Ranjana Group — home', isLink: true),
        );

        final navControl = size.width >= 1024
            ? find.descendant(
                of: find.byType(SiteHeader),
                matching: find.text('Products'),
              )
            : find.byTooltip('Open menu');
        expect(tester.getSemantics(navControl), isSemantics(isButton: true));
        semantics.dispose();
      });
    }
  }

  testWidgets('section headings are separate heading nodes', (tester) async {
    setViewport(tester, const Size(1280, 900));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp(location: '/about').app);
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(
        find.text('Building value through responsible recycling.'),
      ),
      isSemantics(
        label: 'Building value through responsible recycling.',
        isHeader: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('image placeholders expose alt text as images', (tester) async {
    setViewport(tester, const Size(1280, 900));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildTestApp().app);
    await tester.pumpAndSettle();

    // Active carousel banner (slide 1) is announced as an image with its
    // description.
    expect(
      tester.getSemantics(
        find
            .descendant(
              of: find.byKey(const Key('hero-carousel')),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Image &&
                    w.semanticLabel == SiteImages.carouselBanner1.alt,
              ),
            )
            .first,
      ),
      isSemantics(label: SiteImages.carouselBanner1.alt, isImage: true),
    );
    semantics.dispose();
  });
}
