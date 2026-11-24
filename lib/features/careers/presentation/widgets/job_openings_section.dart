import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/section_heading.dart';
import '../../data/job_openings.dart';
import '../../domain/job_opening.dart';
import 'application_form.dart';

/// "Current Openings": search, department / location filters, job cards,
/// and clear empty states.
class JobOpeningsSection extends ConsumerStatefulWidget {
  const JobOpeningsSection({super.key});

  static const noOpeningsText =
      'There are no open positions at the moment. You can still submit your '
      'profile for future opportunities.';

  @override
  ConsumerState<JobOpeningsSection> createState() => _JobOpeningsSectionState();
}

class _JobOpeningsSectionState extends ConsumerState<JobOpeningsSection> {
  final _search = TextEditingController();
  String? _department;
  String? _location;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _department = null;
    _location = null;
  });

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(jobOpeningsProvider);
    final departments = {for (final j in jobs) j.department}.toList()..sort();
    final locations = {for (final j in jobs) ?j.location}.toList()..sort();
    final shown = [
      for (final j in jobs)
        if (j.matches(_search.text) &&
            (_department == null || j.department == _department) &&
            (_location == null || j.location == _location))
          j,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          eyebrow: 'Join the team',
          title: 'Current Openings',
          intro:
              'Browse the positions we are hiring for. Select a role to see '
              'its details and apply online.',
        ),
        const SizedBox(height: AppSpacing.xl),
        if (jobs.isEmpty)
          const _EmptyState(
            key: Key('jobs-empty'),
            icon: Icons.work_outline,
            message: JobOpeningsSection.noOpeningsText,
          )
        else ...[
          _Filters(
            search: _search,
            onSearch: (_) => setState(() {}),
            departments: departments,
            department: _department,
            onDepartment: (v) => setState(() => _department = v),
            locations: locations,
            location: _location,
            onLocation: (v) => setState(() => _location = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            liveRegion: true,
            child: Text(
              '${shown.length} of ${jobs.length} '
              '${jobs.length == 1 ? 'opening' : 'openings'}',
              key: const Key('jobs-count'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (shown.isEmpty)
            _EmptyState(
              key: const Key('jobs-no-match'),
              icon: Icons.search_off_outlined,
              message:
                  'No openings match your search. Try other keywords or '
                  'clear the filters.',
              action: TextButton(
                key: const Key('jobs-clear'),
                onPressed: _clear,
                child: const Text('Clear search and filters'),
              ),
            )
          else
            ResponsiveGrid(
              columns: const ResponsiveValue(mobile: 1, laptop: 2),
              children: [for (final j in shown) JobCard(job: j)],
            ),
        ],
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.search,
    required this.onSearch,
    required this.departments,
    required this.department,
    required this.onDepartment,
    required this.locations,
    required this.location,
    required this.onLocation,
  });

  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final List<String> departments;
  final String? department;
  final ValueChanged<String?> onDepartment;
  final List<String> locations;
  final String? location;
  final ValueChanged<String?> onLocation;

  @override
  Widget build(BuildContext context) {
    Widget dropdown({
      required String key,
      required String label,
      required String allLabel,
      required List<String> options,
      required String? value,
      required ValueChanged<String?> onChanged,
    }) => LabeledField(
      label: label,
      child: DropdownButtonFormField<String?>(
        key: Key(key),
        initialValue: value,
        isExpanded: true,
        style: AppTheme.inputText(context),
        items: [
          DropdownMenuItem(value: null, child: Text(allLabel)),
          for (final o in options)
            DropdownMenuItem(
              value: o,
              child: Text(o, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );

    final fields = <Widget>[
      LabeledField(
        label: 'Search',
        child: TextField(
          key: const Key('jobs-search'),
          controller: search,
          onChanged: onSearch,
          style: AppTheme.inputText(context),
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Job title or keyword',
            prefixIcon: Icon(Icons.search, size: 20),
          ),
        ),
      ),
      if (departments.isNotEmpty)
        dropdown(
          key: 'jobs-department',
          label: 'Department',
          allLabel: 'All departments',
          options: departments,
          value: department,
          onChanged: onDepartment,
        ),
      if (locations.isNotEmpty)
        dropdown(
          key: 'jobs-location',
          label: 'Location',
          allLabel: 'All locations',
          options: locations,
          value: location,
          onChanged: onLocation,
        ),
    ];

    if (!context.breakpoint.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            fields[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          Expanded(flex: i == 0 ? 2 : 1, child: fields[i]),
        ],
      ],
    );
  }
}

/// One opening: title, department / location / type, summary and actions.
class JobCard extends StatelessWidget {
  const JobCard({super.key, required this.job});

  final JobOpening job;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: 'Job opening: ${job.title}',
      child: Container(
        key: Key('job-card-${job.slug}'),
        padding: EdgeInsets.all(
          AppSpacing.cardPadding.resolve(context.breakpoint),
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.border),
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radiusMd),
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (job.isSample) ...[
              const SampleBadge(),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(job.title, style: text.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            JobMeta(job: job),
            const SizedBox(height: AppSpacing.sm),
            Text(
              job.summary,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton(
                  key: Key('job-details-${job.slug}'),
                  onPressed: () =>
                      context.go(AppRoutes.careerJobPath(job.slug)),
                  child: const Text('View Details'),
                ),
                FilledButton(
                  key: Key('job-apply-${job.slug}'),
                  onPressed: () => showApplicationDialog(context, job: job),
                  child: const Text('Apply Now'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Department, location and employment type (missing ones are left out).
class JobMeta extends StatelessWidget {
  const JobMeta({super.key, required this.job, this.light = false});

  final JobOpening job;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: light ? AppColors.onPrimaryMuted : AppColors.textMuted,
    );
    final items = [
      (Icons.apartment_outlined, job.department),
      if (job.location != null) (Icons.place_outlined, job.location!),
      if (job.employmentType != null)
        (Icons.schedule_outlined, job.employmentType!),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final (icon, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: light ? AppColors.accent : AppColors.accentText,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Flexible(child: Text(label, style: style)),
            ],
          ),
      ],
    );
  }
}

class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
      ),
      child: Text(
        'SAMPLE — NOT A REAL VACANCY',
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: AppColors.noticeText),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusMd),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.accentText),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          action ??
              FilledButton(
                key: const Key('jobs-empty-submit-profile'),
                onPressed: () => showApplicationDialog(context),
                child: const Text('Submit Your Profile'),
              ),
        ],
      ),
    );
  }
}
