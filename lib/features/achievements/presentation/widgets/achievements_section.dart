import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/achievements_content.dart';
import 'achievement_card.dart';

/// Achievements / Our Strength section (navy band).
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final anyPlaceholder = AchievementsContent.items.any(
      (a) => a.isPlaceholder,
    );
    return SiteSection(
      // Cinematic dark photo band (sample image, tagged).
      backgroundImage: SiteImages.refinery,
      semanticLabel: 'Our strength',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: AchievementsContent.eyebrow,
            title: AchievementsContent.title,
            trailing: anyPlaceholder ? const PlaceholderNotice() : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            key: const Key('achievements-grid'),
            columns: const ResponsiveValue(
              xs: 1,
              mobile: 2,
              tablet: 3,
              laptop: 5,
            ),
            minItemWidth: 150,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final a in AchievementsContent.items)
                AchievementCard(achievement: a),
            ],
          ),
        ],
      ),
    );
  }
}
