import 'package:flutter/widgets.dart';

/// A company strength / key figure.
///
/// [value] is null until a VERIFIED figure is supplied; the UI then shows a
/// placeholder instead of a number. Never fill in estimates.
class Achievement {
  const Achievement({
    required this.icon,
    required this.label,
    this.value,
    this.suffix,
  });

  final IconData icon;

  /// Concise label, e.g. "Product Categories".
  final String label;

  /// Verified numeric value (animated count-up when shown), or null.
  final num? value;

  /// Unit or qualifier shown after the number, e.g. "+" or "MT / year".
  final String? suffix;

  bool get isPlaceholder => value == null;

  /// Display text, e.g. "3" or "25+" (no grouping of small numbers).
  String formatValue([num? animated]) {
    final v = animated ?? value;
    if (v == null) return '—';
    final text = v == v.roundToDouble() ? v.round().toString() : v.toString();
    return suffix == null ? text : '$text$suffix';
  }
}
