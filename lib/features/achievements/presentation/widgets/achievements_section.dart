import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../content/milestones_content.dart';
import 'milestones_timeline.dart';

/// Homepage "Our Milestones & Achievements": centred heading, demo notice,
/// year filters and the interactive timeline on a deep navy band.
///
/// Content is DEMO data (see [MilestonesContent]) until verified
/// milestones are supplied.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key});

  /// Subtle glow behind the timeline (navy → deeper navy).
  static const _background = RadialGradient(
    center: Alignment(0, -0.6),
    radius: 1.2,
    colors: [AppColors.secondary, AppColors.primary, AppColors.primaryDark],
    stops: [0, 0.45, 1],
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final anyDemo =
        MilestonesContent.subtitleIsDemo ||
        MilestonesContent.items.any((m) => m.isDemo);

    return SiteSection(
      key: const Key('achievements-section'),
      tone: SectionTone.navy,
      gradient: _background,
      semanticLabel: 'Milestones and achievements',
      child: Column(
        children: [
          const SectionHeading(
            centered: true,
            eyebrow: MilestonesContent.eyebrow,
            title: MilestonesContent.title,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            MilestonesContent.subtitle,
            key: const Key('milestones-subtitle'),
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(color: AppColors.highlight),
          ),
          if (anyDemo) ...[
            const SizedBox(height: AppSpacing.md),
            const PlaceholderNotice.demo(),
          ],
          SizedBox(
            height: AppSpacing.sectionContentGap.resolve(context.breakpoint),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: const MilestonesTimeline(items: MilestonesContent.items),
          ),
        ],
      ),
    );
  }
}
