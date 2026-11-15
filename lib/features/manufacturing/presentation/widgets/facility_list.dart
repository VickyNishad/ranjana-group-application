import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/manufacturing_content.dart';

/// Facility areas with details; missing details show the placeholder.
/// Adapts to light and dark section tones.
class FacilityList extends StatelessWidget {
  const FacilityList({super.key, required this.areas});

  final List<FacilityArea> areas;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    final divider = tone.isDark ? AppColors.primaryLight : AppColors.border;

    return Column(
      children: [
        for (final area in areas)
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: divider)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(area.icon, color: tone.accent, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        area.label,
                        style: text.titleMedium?.copyWith(
                          color: tone.foreground,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        CompanyInfo.display(area.detail),
                        style: area.detail == null
                            ? text.labelMedium?.copyWith(color: tone.accent)
                            : text.bodySmall?.copyWith(color: tone.body),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
