import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Legal', title: AppRoutes.terms.title),
        const PlannedContentSection(
          phase: 'Phase 6',
          sections: ['Terms and conditions text (requires legal review)'],
        ),
      ],
    );
  }
}
