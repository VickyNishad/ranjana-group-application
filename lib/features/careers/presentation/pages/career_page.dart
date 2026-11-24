import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../widgets/application_form.dart';
import '../widgets/job_openings_section.dart';

/// Careers: hero, career areas, current openings (with job details and the
/// online application form) and an invitation to submit a profile.
class CareerPage extends StatefulWidget {
  const CareerPage({super.key});

  static const areas = [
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
  State<CareerPage> createState() => _CareerPageState();
}

class _CareerPageState extends State<CareerPage> {
  final _openingsKey = GlobalKey();

  void _scrollToOpenings() {
    final ctx = _openingsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.page,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.productionLine,
          eyebrow: 'Careers at Ranjana',
          title: 'Build your career with us',
          intro:
              'Explore opportunities at Ranjana Group and help us turn used '
              'oil into dependable base oil, lubricants and grease through '
              'responsible recycling and manufacturing.',
          actions: [
            FilledButton(
              key: const Key('careers-view-openings'),
              onPressed: _scrollToOpenings,
              child: const Text('View Open Positions'),
            ),
            OutlinedButton(
              key: const Key('careers-submit-profile'),
              onPressed: () => showApplicationDialog(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: BorderSide(color: AppColors.white.withValues(alpha: 0.7)),
              ),
              child: const Text('Submit Your Profile'),
            ),
          ],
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
                    'Our teams cover every stage, from processing used oil '
                    'to delivering finished products to customers.',
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: const ResponsiveValue(mobile: 1, tablet: 2, xl: 4),
                children: [
                  for (final a in CareerPage.areas)
                    FeatureCard(icon: a.icon, title: a.title, body: a.body),
                ],
              ),
            ],
          ),
        ),
        SiteSection(
          key: _openingsKey,
          tone: SectionTone.grey,
          semanticLabel: 'Current openings',
          child: const JobOpeningsSection(),
        ),
        SiteSection(
          tone: SectionTone.navy,
          verticalScale: 0.8,
          semanticLabel: 'Submit your profile',
          child: _ProfileBand(onSubmit: () => showApplicationDialog(context)),
        ),
      ],
    );
  }
}

class _ProfileBand extends StatelessWidget {
  const _ProfileBand({required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            "Don't see the right role?",
            style: text.headlineMedium?.copyWith(color: AppColors.white),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Send us your profile and CV. We will keep it in mind for future '
          'opportunities that match your experience.',
          style: text.bodyLarge?.copyWith(color: AppColors.onPrimaryMuted),
        ),
      ],
    );
    final button = FilledButton(
      key: const Key('careers-band-submit-profile'),
      onPressed: onSubmit,
      child: const Text('Submit Your Profile'),
    );
    return Container(
      padding: const EdgeInsets.only(left: AppSpacing.lg),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.accent, width: 3)),
      ),
      child: context.breakpoint.isDesktop
          ? Row(
              children: [
                Expanded(child: copy),
                const SizedBox(width: AppSpacing.xxl),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                copy,
                const SizedBox(height: AppSpacing.lg),
                button,
              ],
            ),
    );
  }
}
