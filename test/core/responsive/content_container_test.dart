import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_spacing.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';

import '../../helpers/responsive_harness.dart';

void main() {
  Future<Rect> childRect(WidgetTester tester, double width) async {
    setViewport(tester, Size(width, 800));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContentContainer(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(key: Key('c'), width: 100, height: 10),
            ),
          ),
        ),
      ),
    );
    return tester.getRect(find.byKey(const Key('c')));
  }

  testWidgets('narrow child aligns to the left gutter, not centred', (
    tester,
  ) async {
    final rect = await childRect(tester, 1280);
    expect(rect.left, AppSpacing.pageGutter.resolve(Breakpoint.laptop));
  });

  testWidgets('content is capped and centred on very wide screens', (
    tester,
  ) async {
    const width = 2560.0;
    final rect = await childRect(tester, width);
    final max = AppSpacing.maxContentWidth.resolve(Breakpoint.xl);
    expect(rect.left, (width - max) / 2);
  });

  testWidgets('child is never wider than the viewport minus gutters', (
    tester,
  ) async {
    for (final w in kTestWidths) {
      setViewport(tester, Size(w, 800));
      await tester.pumpWidget(
        const MaterialApp(
          home: ContentContainer(child: SizedBox(key: Key('f'), height: 1)),
        ),
      );
      final bp = Breakpoint.fromWidth(w);
      final gutter = AppSpacing.pageGutter.resolve(bp);
      final rect = tester.getRect(find.byKey(const Key('f')));
      expect(rect.left, greaterThanOrEqualTo(gutter), reason: '$w');
      expect(rect.right, lessThanOrEqualTo(w - gutter), reason: '$w');
    }
  });
}
