import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/company_info.dart';

/// Inline badge that visibly marks placeholder or demo content so it can
/// never be mistaken for verified company information.
class PlaceholderNotice extends StatelessWidget {
  const PlaceholderNotice({super.key, this.label = kBusinessDataPlaceholder});

  /// Badge for sample catalogue / news content.
  const PlaceholderNotice.demo({super.key}) : label = kDemoDataLabel;

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.noticeBg,
          border: Border(left: BorderSide(color: AppColors.accent, width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.noticeText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
