import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/router/app_routes.dart';

import '../helpers/app_harness.dart';
import '../helpers/responsive_harness.dart';

/// Phase 7 accessibility QA, on every route (tall viewport so whole pages
/// are built):
/// * every tappable element has an accessible name;
/// * headings contain only their own text (no merged eyebrow/intro text).
void main() {
  final locations = [
    for (final r in AppRoutes.all.where((r) => !r.isDynamic)) r.path,
    AppRoutes.productPath('base-oil'),
    AppRoutes.newsArticlePath('demo-article-company-update'),
    '/missing-page',
  ];

  List<SemanticsData> nodes(WidgetTester tester) {
    final out = <SemanticsData>[];
    void visit(SemanticsNode n) {
      out.add(n.getSemanticsData());
      n.visitChildren((c) {
        visit(c);
        return true;
      });
    }

    for (final v in tester.binding.renderViews) {
      visit(v.owner!.semanticsOwner!.rootSemanticsNode!);
    }
    return out;
  }

  for (final location in locations) {
    testWidgets('accessible names and clean headings: $location', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      setViewport(tester, const Size(1280, 6000));
      await tester.pumpWidget(buildTestApp(location: location).app);
      await tester.pumpAndSettle();

      final all = nodes(tester);
      final unnamed = all.where(
        (d) =>
            d.hasAction(SemanticsAction.tap) &&
            d.label.trim().isEmpty &&
            d.value.isEmpty &&
            d.tooltip.isEmpty,
      );
      expect(unnamed, isEmpty, reason: 'unnamed tappable on $location');

      final headings = all.where((d) => d.flagsCollection.isHeader);
      expect(headings, isNotEmpty, reason: location);
      for (final h in headings) {
        expect(
          h.label,
          isNot(contains('\n')),
          reason: 'merged heading on $location: "${h.label}"',
        );
      }
      handle.dispose();
    });
  }
}
