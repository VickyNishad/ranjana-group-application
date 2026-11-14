import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Company', title: AppRoutes.about.title),
        const PlannedContentSection(
          phase: 'Phase 5',
          sections: [
            'Company Overview',
            'Vision',
            'Mission',
            'Company History',
            'Manufacturing Expertise',
          ],
        ),
      ],
    );
  }
}
