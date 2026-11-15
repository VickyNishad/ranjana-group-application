import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'site_section.dart';

/// Key figure tile. A null [value] renders an em dash and is announced as
/// "not yet provided" — figures are never invented.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, this.value});

  final String label;
  final String? value;

  /// Large numerals for short figures ("25+", "1998"); smaller type for
  /// text values ("India & International") so tiles stay balanced.
  @visibleForTesting
  static double valueFontSize(String? value) =>
      (value == null || value.length <= 8) ? 36 : 22;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: '$label: ${value ?? 'not yet provided'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.only(left: AppSpacing.md),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.accent, width: 2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value ?? '—',
              style: TextStyle(
                fontFamily: AppTypography.headingFamily,
                fontWeight: FontWeight.w700,
                fontSize: valueFontSize(value),
                height: 1.1,
                color: tone.foreground,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(label, style: text.bodySmall?.copyWith(color: tone.body)),
          ],
        ),
      ),
    );
  }
}
