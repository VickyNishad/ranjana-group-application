import 'package:flutter/material.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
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
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../../core/widgets/timeline.dart';
import '../../../home/presentation/widgets/who_we_are_gallery.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../content/about_content.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.aboutBanner,
          eyebrow: 'Company',
          title: AppRoutes.about.title,
          intro: AboutContent.intro,
        ),
        const _OverviewSection(),
        // Vision/mission and history are shown once supplied (no
        // placeholder sections on the live site).
        if (AboutContent.vision != null || AboutContent.mission != null)
          const _VisionMissionSection(),
        if (AboutContent.history.any((h) => h.title != null))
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
          SplitLayout(
            startFlex: 6,
            endFlex: 5,
            start: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                  eyebrow: AboutContent.aboutEyebrow,
                  title: AboutContent.aboutTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final p in AboutContent.aboutParagraphs) ...[
                  Text(p, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.sm),
                for (final c in AboutContent.capabilities) ...[
                  _CapabilityBlock(
                    number: c.number,
                    title: c.title,
                    body: c.body,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
            end: const WhoWeAreGallery(
              semanticLabel: 'Photos of Ranjana Group operations and products',
              images: [
                SiteImages.whoWeAre3, // top-left: processing facility
                SiteImages.whoWeAre4, // bottom-left: processing machinery
                SiteImages.baseOil, // top-right: re-refined base oil
                SiteImages.grease, // bottom-right: grease
              ],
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

/// Numbered capability: large accent number, title and one-line detail,
/// separated from the text above by a hairline.
class _CapabilityBlock extends StatelessWidget {
  const _CapabilityBlock({
    required this.number,
    required this.title,
    required this.body,
  });

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Text(
                number,
                softWrap: false,
                style: text.headlineMedium?.copyWith(
                  color: AppColors.accentText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(body, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
