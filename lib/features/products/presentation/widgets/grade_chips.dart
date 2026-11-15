import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Non-interactive grade labels.
class GradeChips extends StatelessWidget {
  const GradeChips({super.key, required this.grades, this.compact = false});

  final List<String> grades;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: AppColors.primary,
      fontSize: compact ? 13 : 14,
    );
    return Semantics(
      label: 'Available grades: ${grades.join(', ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final g in grades)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
                vertical: compact ? 4 : 6,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppSpacing.radiusXs),
                ),
              ),
              child: Text(g, style: style),
            ),
        ],
      ),
    );
  }
}
