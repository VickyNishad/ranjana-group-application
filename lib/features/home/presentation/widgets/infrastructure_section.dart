import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../manufacturing/presentation/widgets/facility_list.dart';
import '../content/home_content.dart';

/// Dark section: facility image beside a list of facility areas.
class InfrastructureSection extends StatelessWidget {
  const InfrastructureSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      tone: SectionTone.navy,
      semanticLabel: 'Infrastructure overview',
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        endFirstWhenStacked: true,
        start: const SiteImageView(
          semanticLabel: 'Ranjana Group production and storage facilities',
          image: SiteImages.storageTanks,
          icon: Icons.warehouse_outlined,
        ),
        end: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              eyebrow: HomeContent.infraEyebrow,
              title: HomeContent.infraTitle,
              intro: HomeContent.infraIntro,
            ),
            const SizedBox(height: AppSpacing.lg),
            const FacilityList(areas: HomeContent.infraItems),
            const SizedBox(height: AppSpacing.md),
            ArrowLink(
              label: 'Explore our infrastructure',
              path: AppRoutes.manufacturing.path,
            ),
          ],
        ),
      ),
    );
  }
}
