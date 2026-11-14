import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/core/responsive/breakpoints.dart';

void main() {
  group('Breakpoint.fromWidth', () {
    test('boundaries are inclusive lower bounds', () {
      expect(Breakpoint.fromWidth(0), Breakpoint.xs);
      expect(Breakpoint.fromWidth(374.9), Breakpoint.xs);
      expect(Breakpoint.fromWidth(375), Breakpoint.mobile);
      expect(Breakpoint.fromWidth(599), Breakpoint.mobile);
      expect(Breakpoint.fromWidth(600), Breakpoint.tablet);
      expect(Breakpoint.fromWidth(1023), Breakpoint.tablet);
      expect(Breakpoint.fromWidth(1024), Breakpoint.laptop);
      expect(Breakpoint.fromWidth(1439), Breakpoint.laptop);
      expect(Breakpoint.fromWidth(1440), Breakpoint.desktop);
      expect(Breakpoint.fromWidth(1919), Breakpoint.desktop);
      expect(Breakpoint.fromWidth(1920), Breakpoint.xl);
      expect(Breakpoint.fromWidth(3840), Breakpoint.xl);
    });

    test('maps every brief test width to the expected breakpoint', () {
      final expected = {
        320.0: Breakpoint.xs,
        360.0: Breakpoint.xs,
        375.0: Breakpoint.mobile,
        390.0: Breakpoint.mobile,
        430.0: Breakpoint.mobile,
        600.0: Breakpoint.tablet,
        768.0: Breakpoint.tablet,
        1024.0: Breakpoint.laptop,
        1280.0: Breakpoint.laptop,
        1366.0: Breakpoint.laptop,
        1440.0: Breakpoint.desktop,
        1920.0: Breakpoint.xl,
      };
      expected.forEach((width, bp) {
        expect(Breakpoint.fromWidth(width), bp, reason: 'width $width');
      });
    });

    test('negative / zero widths fall back to xs', () {
      expect(Breakpoint.fromWidth(-1), Breakpoint.xs);
    });
  });

  group('category helpers', () {
    test('isMobile / isTablet / isDesktop are mutually exclusive', () {
      for (final bp in Breakpoint.values) {
        final flags = [bp.isMobile, bp.isTablet, bp.isDesktop].where((f) => f);
        expect(flags.length, 1, reason: '$bp');
      }
    });

    test('full navigation only from laptop up', () {
      expect(Breakpoint.tablet.usesFullNavigation, isFalse);
      expect(Breakpoint.laptop.usesFullNavigation, isTrue);
    });

    test('comparison operators follow order', () {
      expect(Breakpoint.laptop > Breakpoint.tablet, isTrue);
      expect(Breakpoint.mobile <= Breakpoint.mobile, isTrue);
      expect(Breakpoint.xs >= Breakpoint.mobile, isFalse);
      expect(Breakpoint.xl < Breakpoint.desktop, isFalse);
    });
  });
}
