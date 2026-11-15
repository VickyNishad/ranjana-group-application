import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The page's main vertical scrollable (inside the site shell).
Finder get pageScrollable => find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// Scrolls the page until [finder] (which must match exactly one widget)
/// is built, then centres it in the viewport so taps hit it reliably.
Future<void> scrollPageTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: pageScrollable,
    maxScrolls: 200,
  );
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Current scroll offset of the page (to compare document positions).
double pageScrollOffset(WidgetTester tester) =>
    tester.state<ScrollableState>(pageScrollable).position.pixels;

/// The page's vertical scroll position.
ScrollPosition pageScrollPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(pageScrollable).position;
