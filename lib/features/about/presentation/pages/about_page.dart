import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/key_figures.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/placeholder_notice.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../../core/widgets/timeline.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/about_content.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.refinery,
          eyebrow: 'Company',
          title: AppRoutes.about.title,
          intro: AboutContent.intro,
        ),
        const _OverviewSection(),
        const _VisionMissionSection(),
        const _HistorySection(),
        const _ExpertiseSection(),
        CtaBand(
          title: 'Work with Ranjana Group',
          body:
              'Discuss your refined oil product requirements with our team '
              'for domestic or export supply.',
          primaryLabel: 'Contact Us',
          primaryPath: AppRoutes.contactPath(),
          secondaryLabel: 'View Products',
          secondaryPath: AppRoutes.products.path,
        ),
      ],
    );
  }
}

class _OverviewSection extends StatelessWidget {
  const _OverviewSection();

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Company overview',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SplitLayout(
            startFlex: 6,
            endFlex: 5,
            start: SectionHeading(
              eyebrow: 'Who We Are',
              title: AboutContent.overviewTitle,
              intro: AboutContent.overviewBody,
            ),
            end: SiteImageView(
              semanticLabel: 'Ranjana Group facility',
              image: SiteImages.plantInterior,
              icon: Icons.apartment_outlined,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          KeyFigures(figures: AboutContent.keyFacts),
        ],
      ),
    );
  }
}

class _VisionMissionSection extends StatelessWidget {
  const _VisionMissionSection();

  @override
  Widget build(BuildContext context) {
    return const SiteSection(
      tone: SectionTone.navy,
      semanticLabel: 'Vision and mission',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(eyebrow: 'Purpose', title: 'Vision & mission'),
          SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            columns: ResponsiveValue(mobile: 1, tablet: 2),
            children: [
              _StatementCard(
                title: 'Our vision',
                icon: Icons.visibility_outlined,
                statement: AboutContent.vision,
              ),
              _StatementCard(
                title: 'Our mission',
                icon: Icons.flag_outlined,
                statement: AboutContent.mission,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Official company statement, or a clear placeholder if not supplied.
class _StatementCard extends StatelessWidget {
  const _StatementCard({
    required this.title,
    required this.icon,
    required this.statement,
  });

  final String title;
  final IconData icon;
  final String? statement;

  @override
  Widget build(BuildContext context) {
    return FeatureCard(
      icon: icon,
      title: title,
      body:
          statement ??
          'The official ${title.toLowerCase().replaceFirst('our ', '')} '
              'statement will be provided by Ranjana Group.',
      footer: statement == null ? const PlaceholderNotice() : null,
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection();

  @override
  Widget build(BuildContext context) {
    return const SiteSection(
      tone: SectionTone.grey,
      semanticLabel: 'Company history',
      child: SplitLayout(
        startFlex: 5,
        endFlex: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        start: SectionHeading(
          eyebrow: 'History',
          title: AboutContent.historyTitle,
          intro: AboutContent.historyIntro,
        ),
        end: Timeline(entries: AboutContent.history),
      ),
    );
  }
}

class _ExpertiseSection extends StatelessWidget {
  const _ExpertiseSection();

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      semanticLabel: 'Manufacturing expertise',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Expertise',
            title: AboutContent.expertiseTitle,
            intro: AboutContent.expertiseIntro,
          ),
          const SizedBox(height: AppSpacing.xl),
          ResponsiveGrid(
            columns: GridPresets.features,
            children: [
              for (final e in AboutContent.expertise)
                FeatureCard(icon: e.icon, title: e.title, body: e.body),
            ],
          ),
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
