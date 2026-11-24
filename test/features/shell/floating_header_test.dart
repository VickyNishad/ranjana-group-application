import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/widgets/glass_surface.dart';
import 'package:ranjana_group/core/widgets/labeled_field.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_header.dart';
import 'package:ranjana_group/features/shell/presentation/widgets/site_shell.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

Future<void> _pump(WidgetTester tester, String location, Size size) async {
  setViewport(tester, size);
  await tester.pumpWidget(buildTestApp(location: location).app);
  await tester.pumpAndSettle();
}

SiteHeader _header(WidgetTester t) =>
    t.widget<SiteHeader>(find.byType(SiteHeader));

bool _isGlass(WidgetTester t) => find
    .descendant(
      of: find.byType(SiteHeader),
      matching: find.byType(GlassSurface),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  test('cinematic-top rule', () {
    expect(hasCinematicTop('/'), isTrue);
    for (final p in ['/about', '/products', '/contact', '/terms']) {
      expect(hasCinematicTop(p), isTrue, reason: p);
    }
    for (final p in ['/products/base-oil', '/news/x', '/missing']) {
      expect(hasCinematicTop(p), isFalse, reason: p);
    }
  });

  for (final size in [const Size(1280, 900), const Size(375, 812)]) {
    final w = size.width.toInt();

    testWidgets('home: header floats transparent over the hero, then turns '
        'to glass when scrolled ($w px)', (tester) async {
      await _pump(tester, '/', size);
      expect(_header(tester).transparent, isTrue);
      expect(_isGlass(tester), isFalse);
      // Hero starts at the very top, under the header.
      expect(tester.getTopLeft(find.byKey(const Key('hero-carousel'))).dy, 0);
      expect(find.byKey(const Key('header-spacer')), findsNothing);

      pageScrollPosition(tester).jumpTo(200);
      await tester.pumpAndSettle();
      expect(_header(tester).transparent, isFalse);
      expect(_isGlass(tester), isTrue);
    });

    testWidgets('inner page: glass header and a spacer of its height ($w px)', (
      tester,
    ) async {
      await _pump(tester, '/products/base-oil', size);
      expect(_header(tester).transparent, isFalse);
      expect(_isGlass(tester), isTrue);
      final header = tester.getRect(find.byType(SiteHeader));
      final spacer = tester.getRect(find.byKey(const Key('header-spacer')));
      expect(spacer.height, header.height);
      expect(spacer.top, 0);
    });
  }

  testWidgets('keyboard focus below the header is scrolled into the clear', (
    tester,
  ) async {
    await _pump(tester, '/contact', const Size(1280, 900));
    final field = find.descendant(
      of: find.widgetWithText(LabeledField, 'Company Name (optional)'),
      matching: find.byType(TextFormField),
    );
    await scrollPageTo(tester, field);
    // Put the field right under the floating header.
    final header = tester.getRect(find.byType(SiteHeader));
    final pos = pageScrollPosition(tester);
    pos.jumpTo(pos.pixels + tester.getTopLeft(field).dy - header.height / 2);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(field).dy, lessThan(header.bottom));

    tester
        .widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .focusNode
        .requestFocus();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(field).dy,
      greaterThanOrEqualTo(header.bottom),
      reason: 'focused field must not hide under the header',
    );
  });

  testWidgets('keyboard focus on a button under the header is revealed', (
    tester,
  ) async {
    await _pump(tester, '/contact', const Size(1280, 900));
    final button = find.byKey(const Key('enquiry-submit'));
    await scrollPageTo(tester, button);
    final header = tester.getRect(find.byType(SiteHeader));
    final pos = pageScrollPosition(tester);
    pos.jumpTo(pos.pixels + tester.getTopLeft(button).dy - header.height / 2);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(button).dy, lessThan(header.bottom));

    Focus.of(
      tester.element(
        find.descendant(of: button, matching: find.byType(Text)).first,
      ),
    ).requestFocus();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(button).dy, greaterThanOrEqualTo(header.bottom));
  });

  for (final location in [
    '/about',
    '/products',
    '/manufacturing',
    '/quality',
    '/sustainability',
    '/industries',
    '/news',
    '/contact',
    '/privacy-policy',
    '/terms',
  ]) {
    testWidgets('$location: banner runs under a transparent header', (
      tester,
    ) async {
      await _pump(tester, location, const Size(1280, 900));
      expect(_header(tester).transparent, isTrue);
      final banner = tester.getRect(find.byKey(const Key('page-banner')));
      expect(banner.top, 0);
      expect(find.byKey(const Key('header-spacer')), findsNothing);
      final title = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('page-banner')),
              matching: find.byType(Text),
            )
            .first,
      );
      expect(
        title.top,
        greaterThan(tester.getRect(find.byType(SiteHeader)).bottom),
      );
    });
  }
}
