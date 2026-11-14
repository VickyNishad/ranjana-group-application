import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/responsive/breakpoints.dart';
import 'package:ranjana_group/core/responsive/responsive_value.dart';

void main() {
  test('.all returns the same value everywhere', () {
    const v = ResponsiveValue.all(7);
    for (final bp in Breakpoint.values) {
      expect(v.resolve(bp), 7);
    }
  });

  test('falls back to nearest smaller defined value', () {
    const v = ResponsiveValue(mobile: 1, laptop: 3);
    expect(v.resolve(Breakpoint.xs), 1);
    expect(v.resolve(Breakpoint.mobile), 1);
    expect(v.resolve(Breakpoint.tablet), 1);
    expect(v.resolve(Breakpoint.laptop), 3);
    expect(v.resolve(Breakpoint.desktop), 3);
    expect(v.resolve(Breakpoint.xl), 3);
  });

  test('explicit values win at each breakpoint', () {
    const v = ResponsiveValue(
      xs: 0,
      mobile: 1,
      tablet: 2,
      laptop: 3,
      desktop: 4,
      xl: 5,
    );
    expect(Breakpoint.values.map(v.resolve).toList(), [0, 1, 2, 3, 4, 5]);
  });

  test('xs falls back to mobile, not to a larger value', () {
    const v = ResponsiveValue(mobile: 10, tablet: 20);
    expect(v.resolve(Breakpoint.xs), 10);
  });
}
