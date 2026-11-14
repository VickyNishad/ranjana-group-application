import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../responsive/responsive.dart';
import 'placeholder_notice.dart';

/// TEMPORARY: lists the sections a page will contain and the phase that
/// builds them. Replaced by real content in Phases 3–6.
class PlannedContentSection extends StatelessWidget {
  const PlannedContentSection({
    super.key,
    required this.phase,
    required this.sections,
  });

  final String phase;
  final List<String> sections;

  @override
  Widget build(BuildContext context) {
    final bp = context.breakpoint;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: AppSpacing.sectionVertical.resolve(bp),
      ),
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PlaceholderNotice(),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Page under construction — content arrives in $phase.',
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Planned sections:', style: text.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final s in sections)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 9),
                      child: SizedBox(
                        width: 8,
                        height: 8,
                        child: ColoredBox(color: AppColors.gold),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(s, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
