import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class ManufacturingPage extends StatelessWidget {
  const ManufacturingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Operations', title: AppRoutes.manufacturing.title),
        const PlannedContentSection(
          phase: 'Phase 5',
          sections: [
            'Refinery Overview',
            'Processing Capabilities',
            'Machinery',
            'Production Infrastructure',
            'Storage Facilities',
          ],
        ),
      ],
    );
  }
}
