import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/site_images.dart';
import '../../../../core/widgets/arrow_link.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/site_section.dart';
import '../../../shell/presentation/widgets/site_page.dart';
import '../../data/job_openings.dart';
import '../../domain/job_opening.dart';
import '../widgets/application_form.dart';
import '../widgets/job_openings_section.dart';

/// `/career/<slug>`: full details of one opening and its Apply button.
/// Fields the company has not provided are not shown.
class JobDetailsPage extends ConsumerWidget {
  const JobDetailsPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    JobOpening? job;
    for (final j in ref.watch(jobOpeningsProvider)) {
      if (j.slug == slug) job = j;
    }
    if (job == null) return const _NotFound();
    final j = job;
    final text = Theme.of(context).textTheme;

    Widget block(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: text.titleLarge)),
          const SizedBox(height: AppSpacing.sm),
          ...children,
        ],
      ),
    );

    Widget bullets(List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 8, right: AppSpacing.sm),
                  child: SizedBox.square(
                    dimension: 6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Expanded(child: Text(i, style: text.bodyLarge)),
              ],
            ),
          ),
      ],
    );

    final apply = FilledButton.icon(
      key: const Key('job-detail-apply'),
      onPressed: () => showApplicationDialog(context, job: j),
      icon: const Icon(Icons.send_outlined, size: 18),
      label: const Text('Apply for this Position'),
    );

    return SitePage(
      sections: [
        PageHeader(
          image: SiteImages.productionLine,
          eyebrow: j.department,
          title: j.title,
          actions: [apply],
        ),
        SiteSection(
          semanticLabel: 'Job details',
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSpacing.readingWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ArrowLink(label: 'All openings', path: '/career'),
                const SizedBox(height: AppSpacing.lg),
                if (j.isSample) ...[
                  const SampleBadge(),
                  const SizedBox(height: AppSpacing.md),
                ],
                JobMeta(job: j),
                if (j.experience != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Experience: ${j.experience}',
                    key: const Key('job-detail-experience'),
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                block('Job summary', [Text(j.summary, style: text.bodyLarge)]),
                if (j.responsibilities.isNotEmpty)
                  block('Responsibilities', [bullets(j.responsibilities)]),
                if (j.qualifications.isNotEmpty)
                  block('Qualifications and skills', [
                    bullets(j.qualifications),
                  ]),
                block('How to apply', [
                  Text(
                    j.applicationInstructions ??
                        'Apply online with your CV as a PDF file. Our team '
                            'will contact shortlisted candidates.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  apply,
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SitePage(
      sections: [
        const PageHeader(
          image: SiteImages.productionLine,
          eyebrow: 'Careers at Ranjana',
          title: 'Position not available',
        ),
        SiteSection(
          child: Column(
            key: const Key('job-not-found'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This opening is no longer listed. Please see our current '
                'openings, or submit your profile for future opportunities.',
                style: text.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton(
                    onPressed: () => showApplicationDialog(context),
                    child: const Text('Submit Your Profile'),
                  ),
                  ArrowLink(
                    label: 'Current openings',
                    path: AppRoutes.career.path,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
