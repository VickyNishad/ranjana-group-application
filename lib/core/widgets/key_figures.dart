import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';
import 'placeholder_notice.dart';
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
    final anyMissing = figures.any((f) => f.value == null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (anyMissing) ...[
          const PlaceholderNotice(),
          const SizedBox(height: AppSpacing.lg),
        ],
        ResponsiveGrid(
          columns: GridPresets.stats,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xl,
          children: [
            for (final f in figures) StatTile(label: f.label, value: f.value),
          ],
        ),
      ],
    );
  }
}
