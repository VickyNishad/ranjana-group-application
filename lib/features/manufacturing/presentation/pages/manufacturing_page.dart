import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/manufacturing_content.dart';
import '../widgets/facility_list.dart';
import '../widgets/process_steps_view.dart';

class ManufacturingPage extends StatelessWidget {
  const ManufacturingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.plantInterior,
          eyebrow: 'Operations',
          title: AppRoutes.manufacturing.title,
          intro:
              'Refinery, processing, equipment, infrastructure and storage '
              'behind Ranjana Group refined oil products.',
        ),
        const SiteSection(
          semanticLabel: 'Refinery overview',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SplitLayout(
                startFlex: 6,
                endFlex: 5,
                start: SectionHeading(
                  eyebrow: 'Refinery',
                  title: ManufacturingContent.overviewTitle,
                  intro: ManufacturingContent.overviewBody,
                ),
                end: SiteImageView(
                  semanticLabel: 'Ranjana Group refinery',
                  image: SiteImages.refinery,
                  icon: Icons.factory_outlined,
                ),
              ),
              SizedBox(height: AppSpacing.xxl),
              KeyFigures(figures: ManufacturingContent.overviewFigures),
            ],
          ),
        ),
        const SiteSection(
          tone: SectionTone.grey,
          semanticLabel: 'Processing capabilities',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(
                eyebrow: 'Process',
                title: ManufacturingContent.processTitle,
                intro: ManufacturingContent.processIntro,
                trailing: PlaceholderNotice(label: 'PROCESS TO BE CONFIRMED'),
              ),
              SizedBox(height: AppSpacing.xl),
              ProcessStepsView(steps: ManufacturingContent.processSteps),
            ],
          ),
        ),
        SiteSection(
          semanticLabel: 'Machinery',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Equipment',
                title: ManufacturingContent.machineryTitle,
                intro: ManufacturingContent.machineryIntro,
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: GridPresets.features,
                children: [
                  for (final m in ManufacturingContent.machineryGroups)
                    FeatureCard(
                      icon: m.icon,
                      title: m.title,
                      body: m.body,
                      footer: const PlaceholderNotice(),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SiteSection(
          tone: SectionTone.navy,
          semanticLabel: 'Production infrastructure',
          child: SplitLayout(
            startFlex: 5,
            endFlex: 6,
            endFirstWhenStacked: true,
            start: SiteImageView(
              semanticLabel: 'Ranjana Group production facilities',
              image: SiteImages.productionInfrastructure,
              icon: Icons.precision_manufacturing_outlined,
            ),
            end: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(
                  eyebrow: 'Infrastructure',
                  title: ManufacturingContent.infraTitle,
                  intro: ManufacturingContent.infraIntro,
                ),
                SizedBox(height: AppSpacing.lg),
                FacilityList(areas: ManufacturingContent.facilityAreas),
              ],
            ),
          ),
        ),
        const SiteSection(
          semanticLabel: 'Storage facilities',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SplitLayout(
                startFlex: 6,
                endFlex: 5,
                start: SectionHeading(
                  eyebrow: 'Storage',
                  title: ManufacturingContent.storageTitle,
                  intro: ManufacturingContent.storageBody,
                ),
                end: SiteImageView(
                  semanticLabel: 'Ranjana Group storage tanks',
                  image: SiteImages.storageTanks,
                  icon: Icons.warehouse_outlined,
                ),
              ),
              SizedBox(height: AppSpacing.xxl),
              KeyFigures(figures: ManufacturingContent.storageFigures),
            ],
          ),
        ),
        CtaBand(
          title: 'Need reliable refined oil supply?',
          body:
              'Share your product, quantity and delivery requirements and our '
              'team will get back to you.',
          primaryLabel: 'Request a Quote',
          primaryPath: AppRoutes.contactPath(),
          secondaryLabel: 'Quality & Certifications',
          secondaryPath: AppRoutes.quality.path,
        ),
      ],
    );
  }
}
