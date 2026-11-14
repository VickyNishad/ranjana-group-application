import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class IndustriesPage extends StatelessWidget {
  const IndustriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Markets', title: AppRoutes.industries.title),
        const PlannedContentSection(
          phase: 'Phase 6',
          sections: [
            'Industrial sectors',
            'Product applications',
            'Customer segments',
          ],
        ),
      ],
    );
  }
}
