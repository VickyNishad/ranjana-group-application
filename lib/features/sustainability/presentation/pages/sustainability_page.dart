import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class SustainabilityPage extends StatelessWidget {
  const SustainabilityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          eyebrow: 'Responsibility',
          title: AppRoutes.sustainability.title,
        ),
        const PlannedContentSection(
          phase: 'Phase 5',
          sections: [
            'Used Oil Re-refining',
            'Resource Recovery',
            'Waste Reduction',
            'Environmental Responsibility',
          ],
        ),
      ],
    );
  }
}
