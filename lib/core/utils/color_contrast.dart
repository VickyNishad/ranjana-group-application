import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// WCAG 2.1 contrast ratio between two opaque colours (1.0 – 21.0).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// WCAG AA thresholds.
abstract final class WcagAA {
  static const double normalText = 4.5;
  static const double largeText = 3.0;
  static const double uiComponent = 3.0;
}
