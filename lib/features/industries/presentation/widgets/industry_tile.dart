import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/company_info.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/industries_content.dart';

/// Sector tile. Unconfirmed sectors render as numbered placeholders.
class IndustryTile extends StatelessWidget {
  const IndustryTile({super.key, required this.sector, required this.index});

  final IndustrySector sector;

  /// 1-based position, used to label placeholder tiles.
  final int index;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final missing = sector.name == null;
    return Container(
      padding: EdgeInsets.all(
        AppSpacing.cardPadding.resolve(context.breakpoint),
      ),
      decoration: SectionTone.white.cardDecoration(radius: AppSpacing.radiusMd),
      child: Row(
        children: [
          const Icon(
            Icons.domain_outlined,
            color: AppColors.accentText,
            size: 24,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sector.name ?? 'Industry sector $index',
                  style: text.titleMedium,
                ),
                Text(
                  missing
                      ? kBusinessDataPlaceholder
                      : (sector.description ?? ''),
                  style: missing
                      ? text.bodySmall?.copyWith(fontSize: 12)
                      : text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
