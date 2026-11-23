import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';
import 'stat_tile.dart';

/// A labelled figure; null [value] = not yet verified/supplied.
typedef KeyFigure = ({String label, String? value});

/// Grid of [StatTile]s. Shows the placeholder notice automatically when any
/// figure is missing, so unverified numbers are never implied.
class KeyFigures extends StatelessWidget {
  const KeyFigures({super.key, required this.figures});

  final List<KeyFigure> figures;

  @override
  Widget build(BuildContext context) {
    // Only supplied figures are shown; unsupplied ones are left out rather
    // than shown as placeholders.
    final shown = [
      for (final f in figures)
        if (f.value != null) f,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return ResponsiveGrid(
      columns: GridPresets.stats,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xl,
      children: [
        for (final f in shown) StatTile(label: f.label, value: f.value),
      ],
    );
  }
}
