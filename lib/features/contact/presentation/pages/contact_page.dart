import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/planned_content_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(eyebrow: 'Get in touch', title: AppRoutes.contact.title),
        const PlannedContentSection(
          phase: 'Phase 6',
          sections: [
            'Contact information',
            'B2B enquiry form (India + international)',
            'WhatsApp / email / phone',
            'Business location and map',
          ],
        ),
      ],
    );
  }
}
