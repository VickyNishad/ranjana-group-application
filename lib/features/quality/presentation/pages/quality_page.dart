import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class QualityPage extends StatelessWidget {
  const QualityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Quality', title: AppRoutes.quality.title),
        const PlannedContentSection(
          phase: 'Phase 5',
          sections: [
            'Quality Assurance',
            'Laboratory Testing',
            'Quality Control',
            'Certifications (verified only)',
          ],
        ),
      ],
    );
  }
}
