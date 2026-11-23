import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';

/// Career: working areas and an invitation to apply.
class CareerPage extends StatelessWidget {
  const CareerPage({super.key});

  static const _areas = [
    (
      icon: Icons.precision_manufacturing_outlined,
      title: 'Manufacturing & Operations',
      body: 'Plant operations, maintenance and production roles.',
    ),
    (
      icon: Icons.science_outlined,
      title: 'Quality & Laboratory',
      body: 'Testing and quality control of refined oil products.',
    ),
    (
      icon: Icons.handshake_outlined,
      title: 'Sales & Business Development',
      body: 'Building relationships with domestic and export buyers.',
    ),
    (
      icon: Icons.business_center_outlined,
      title: 'Administration & Accounts',
      body: 'Supporting functions that keep the business running.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.productionLine,
          eyebrow: 'Join our team',
          title: AppRoutes.career.title,
          intro:
              'Build your career with Ranjana Group and help turn used oil '
              'into refined value.',
        ),
        SiteSection(
          semanticLabel: 'Career areas',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Opportunities',
                title: 'Areas you can work in',
                intro:
                    'Current openings will be listed here. Meanwhile, you are '
                    'welcome to send us your profile.',
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: GridPresets.features,
                children: [
                  for (final a in _areas)
                    FeatureCard(icon: a.icon, title: a.title, body: a.body),
                ],
              ),
            ],
          ),
        ),
        CtaBand(
          title: 'Want to work with us?',
          body:
              'Send your resume and the role you are interested in through '
              'our contact page.',
          primaryLabel: 'Contact Us',
          primaryPath: AppRoutes.contactPath(),
        ),
      ],
    );
  }
}
