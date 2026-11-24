import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/features/clients/presentation/content/clients_content.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/responsive_harness.dart';
import '../../helpers/scroll_helpers.dart';

void main() {
  test('the three supplied client logos, in order', () {
    expect(ClientsContent.logos.map((l) => l.name), [
      'Bharat Petroleum',
      'Hindustan Petroleum',
      'IndianOil',
    ]);
    for (final l in ClientsContent.logos) {
      expect(l.asset, startsWith('assets/images/clients/'));
    }
  });

  for (final width in const [1280.0, 390.0]) {
    testWidgets('homepage shows the logos only (${width.toInt()} px)', (
      tester,
    ) async {
      setViewport(tester, Size(width, 900));
      await tester.pumpWidget(buildTestApp().app);
      await tester.pumpAndSettle();
      final section = find.byKey(const Key('clients-section'));
      await scrollPageTo(tester, section);

      expect(find.text(ClientsContent.title), findsOneWidget);
      // One image per logo, labelled for screen readers; no company names or
      // descriptions are rendered as text.
      for (final l in ClientsContent.logos) {
        expect(
          find.descendant(
            of: section,
            matching: find.byWidgetPredicate(
              (w) => w is Image && w.semanticLabel == l.name,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: section, matching: find.text(l.name)),
          findsNothing,
        );
      }
    });
  }
}
