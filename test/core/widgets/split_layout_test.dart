import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/widgets/split_layout.dart';

import '../../helpers/responsive_harness.dart';

void main() {
  Future<(Rect, Rect)> rects(WidgetTester tester, double width) async {
    setViewport(tester, Size(width, 1000));
    await tester.pumpWidget(
      const MaterialApp(
        home: Padding(
          // Mimic page gutters: container narrower than viewport.
          padding: EdgeInsets.symmetric(horizontal: 48),
          child: SplitLayout(
            start: SizedBox(key: Key('a'), height: 40),
            end: SizedBox(key: Key('b'), height: 40),
          ),
        ),
      ),
    );
    return (
      tester.getRect(find.byKey(const Key('a'))),
      tester.getRect(find.byKey(const Key('b'))),
    );
  }

  testWidgets('side by side at exactly 1024px viewport', (tester) async {
    final (a, b) = await rects(tester, 1024);
    expect(b.left, greaterThan(a.right));
    expect(a.top, b.top);
  });

  testWidgets('stacked on tablet', (tester) async {
    final (a, b) = await rects(tester, 1023);
    expect(b.top, greaterThan(a.bottom));
  });

  testWidgets('endFirstWhenStacked reverses order on phones', (tester) async {
    setViewport(tester, const Size(375, 1000));
    await tester.pumpWidget(
      const MaterialApp(
        home: SplitLayout(
          endFirstWhenStacked: true,
          start: SizedBox(key: Key('a'), height: 40),
          end: SizedBox(key: Key('b'), height: 40),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('b'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('a'))).dy),
    );
  });
}
