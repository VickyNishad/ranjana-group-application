import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../constants/company_info.dart';
import 'site_section.dart';

/// A dated milestone. Null [period] / [title] render as placeholders.
class TimelineEntry {
  const TimelineEntry({this.period, this.title, this.body});

  final String? period;
  final String? title;
  final String? body;
}

/// Vertical timeline with gold markers (company history, milestones).
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.entries});

  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          border: Border.all(color: tone.background, width: 3),
                        ),
                      ),
                      if (i < entries.length - 1)
                        Expanded(
                          child: Container(width: 2, color: AppColors.border),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < entries.length - 1 ? AppSpacing.xl : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].period ?? '—',
                          style: TextStyle(
                            fontFamily: AppTypography.headingFamily,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: tone.accent,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          entries[i].title ?? kBusinessDataPlaceholder,
                          style: entries[i].title == null
                              ? text.labelMedium?.copyWith(
                                  color: tone.accent,
                                  fontWeight: FontWeight.w600,
                                )
                              : text.titleLarge?.copyWith(
                                  color: tone.foreground,
                                ),
                        ),
                        if (entries[i].body != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            entries[i].body!,
                            style: text.bodyMedium?.copyWith(color: tone.body),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
