import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../manufacturing/presentation/widgets/process_steps_view.dart';
import '../content/home_content.dart';

/// Home teaser of the manufacturing process (full detail on the
/// Manufacturing page).
class CapabilitiesSection extends StatelessWidget {
  const CapabilitiesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Manufacturing capabilities',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: HomeContent.processEyebrow,
            title: HomeContent.processTitle,
            intro: HomeContent.processIntro,
          ),
          const SizedBox(height: AppSpacing.xl),
          const ProcessStepsView(steps: HomeContent.processSteps),
          const SizedBox(height: AppSpacing.lg),
          ArrowLink(
            label: 'Manufacturing & Infrastructure',
            path: AppRoutes.manufacturing.path,
          ),
        ],
      ),
    );
  }
}
