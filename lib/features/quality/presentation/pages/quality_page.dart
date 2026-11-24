import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/cta_band.dart';
import '../../../../core/widgets/feature_card.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../../../core/widgets/site_image_view.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../../core/widgets/split_layout.dart';
import '../../../manufacturing/presentation/widgets/process_steps_view.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../../domain/certification.dart';
import '../content/quality_content.dart';
import '../providers/certifications_provider.dart';

class QualityPage extends StatelessWidget {
  const QualityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.qualityBanner,
          eyebrow: 'Quality',
          title: AppRoutes.quality.title,
          intro: QualityContent.intro,
        ),
        const SiteSection(
          semanticLabel: 'Quality assurance',
          child: SplitLayout(
            startFlex: 6,
            endFlex: 5,
            start: SectionHeading(
              eyebrow: 'Assurance',
              title: QualityContent.qaTitle,
              intro: QualityContent.qaBody,
            ),
            end: SiteImageView(
              semanticLabel: 'Ranjana Group quality laboratory',
              image: SiteImages.laboratoryHero,
              icon: Icons.biotech_outlined,
            ),
          ),
        ),
        SiteSection(
          tone: SectionTone.grey,
          semanticLabel: 'Laboratory testing',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                eyebrow: 'Laboratory',
                title: QualityContent.labTitle,
                intro: QualityContent.labIntro,
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                columns: GridPresets.features,
                children: [
                  for (final s in QualityContent.labStages)
                    FeatureCard(icon: s.icon, title: s.title, body: s.body),
                ],
              ),
            ],
          ),
        ),
        const SiteSection(
          semanticLabel: 'Quality control',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(
                eyebrow: 'Control',
                title: QualityContent.qcTitle,
                intro: QualityContent.qcIntro,
              ),
              SizedBox(height: AppSpacing.xl),
              ProcessStepsView(steps: QualityContent.qcSteps),
            ],
          ),
        ),
        // Renders nothing until verified certificates are supplied.
        const _CertificationsSection(),
        CtaBand(
          title: 'Need product documentation?',
          body:
              'Technical and safety data sheets are listed on each product '
              'page. Contact us for anything else you need for evaluation.',
          primaryLabel: 'Browse Products',
          primaryPath: AppRoutes.products.path,
          secondaryLabel: 'Contact Us',
          secondaryPath: AppRoutes.contactPath(),
        ),
      ],
    );
  }
}

/// Lists ONLY verified certifications; otherwise an explicit notice.
class _CertificationsSection extends ConsumerWidget {
  const _CertificationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certifications = ref.watch(certificationsProvider);
    if (certifications.isEmpty) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    return SiteSection(
      tone: SectionTone.grey,
      semanticLabel: 'Certifications',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Compliance',
            title: QualityContent.certTitle,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (certifications.isEmpty)
            Container(
              key: const Key('certifications-empty'),
              padding: EdgeInsets.all(
                AppSpacing.cardPadding.resolve(context.breakpoint),
              ),
              decoration: SectionTone.white.cardDecoration(
                radius: AppSpacing.radiusMd,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.workspace_premium_outlined,
                    color: AppColors.accentText,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      QualityContent.certEmpty,
                      style: text.bodyLarge,
                    ),
                  ),
                ],
              ),
            )
          else
            ResponsiveGrid(
              columns: GridPresets.features,
              children: [
                for (final c in certifications) _CertificationCard(cert: c),
              ],
            ),
        ],
      ),
    );
  }
}

class _CertificationCard extends StatelessWidget {
  const _CertificationCard({required this.cert});

  final Certification cert;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rows = <(String, String?)>[
      ('Issued by', cert.issuingBody),
      ('Certificate no.', cert.certificateNumber),
      ('Scope', cert.scope),
      ('Valid until', cert.validUntil),
    ].where((r) => r.$2 != null);

    return FeatureCard(
      icon: Icons.workspace_premium_outlined,
      title: cert.name,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$label: ', style: text.bodySmall),
                    TextSpan(text: value, style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          if (cert.documentUrl != null) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => openExternalUrl(cert.documentUrl!),
              icon: const Icon(Icons.download),
              label: const Text('View certificate'),
            ),
          ],
        ],
      ),
    );
  }
}
