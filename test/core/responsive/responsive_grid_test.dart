import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/responsive/responsive.dart';

import '../../helpers/responsive_harness.dart';

void main() {
  group('ResponsiveGrid.itemWidth', () {
    test('single column takes full width', () {
      expect(ResponsiveGrid.itemWidth(300, 1, 24), 300);
    });

    test('items plus gaps never exceed available width', () {
      for (final max in [287.0, 600.0, 1023.0, 1280.0]) {
        for (final cols in [1, 2, 3, 4]) {
          final w = ResponsiveGrid.itemWidth(max, cols, 24);
          expect(w * cols + 24 * (cols - 1), lessThanOrEqualTo(max));
        }
      }
    });

    test('guards against zero/negative columns', () {
      expect(ResponsiveGrid.itemWidth(400, 0, 24), 400);
    });
  });

  testWidgets('column count follows parent width', (tester) async {
    Future<int> rowsFor(double width) async {
      setViewport(tester, Size(width, 2000));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: ResponsiveGrid(
                columns: GridPresets.products,
                children: List.generate(
                  4,
                  (i) => SizedBox(key: ValueKey(i), height: 50),
                ),
              ),
            ),
          ),
        ),
      );
      final tops = {
        for (var i = 0; i < 4; i++)
          tester.getTopLeft(find.byKey(ValueKey(i))).dy,
      };
      return tops.length;
    }

    expect(await rowsFor(360), 4); // 1 column
    expect(await rowsFor(768), 2); // 2 columns
    expect(await rowsFor(1280), 2); // 3 columns -> 2 rows
    expect(await rowsFor(1600), 1); // 4 columns
  });

  group('viewport-driven columns', () {
    test('fitColumns reduces columns until items reach the minimum', () {
      expect(ResponsiveGrid.fitColumns(1200, 4, 24, 140), 4);
      expect(ResponsiveGrid.fitColumns(400, 4, 24, 140), 2);
      expect(ResponsiveGrid.fitColumns(100, 3, 24, 140), 1);
    });

    Future<int> columnsAt(
      WidgetTester tester, {
      required double viewport,
      required double container,
      ResponsiveValue<int> columns = GridPresets.stats,
    }) async {
      setViewport(tester, Size(viewport, 2000));
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(viewport, 2000)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: container,
                child: ResponsiveGrid(
                  columns: columns,
                  children: List.generate(
                    4,
                    (i) => SizedBox(key: ValueKey(i), height: 50),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final firstRowTop = tester.getTopLeft(find.byKey(const ValueKey(0))).dy;
      return [
        for (var i = 0; i < 4; i++)
          tester.getTopLeft(find.byKey(ValueKey(i))).dy,
      ].where((y) => y == firstRowTop).length;
    }

    testWidgets('phone at 375px shows 2 stat columns despite gutters', (
      tester,
    ) async {
      // 375 viewport, 335 content width (20px gutters).
      expect(await columnsAt(tester, viewport: 375, container: 335), 2);
    });

    testWidgets('products show 4 columns on a 1440px desktop', (tester) async {
      expect(
        await columnsAt(
          tester,
          viewport: 1440,
          container: 1280,
          columns: GridPresets.products,
        ),
        4,
      );
    });

    testWidgets('narrow container in wide viewport drops columns', (
      tester,
    ) async {
      expect(await columnsAt(tester, viewport: 1440, container: 300), 1);
    });
  });
}
