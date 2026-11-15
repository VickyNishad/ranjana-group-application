import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import 'site_section.dart';

/// Eyebrow + H2 title + optional intro. Colours follow the [SectionTone].
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.intro,
    this.trailing,
    this.centered = false,
    this.maxWidth = 720,
  });

  final String title;
  final String? eyebrow;
  final String? intro;

  /// Extra widget under the intro (e.g. a DEMO / PLACEHOLDER badge).
  final Widget? trailing;
  final bool centered;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    final align = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Align(
      alignment: centered ? Alignment.topCenter : Alignment.topLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: align,
          children: [
            if (eyebrow != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 32, height: 2, color: AppColors.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      eyebrow!.toUpperCase(),
                      style: text.labelSmall?.copyWith(color: tone.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Semantics(
              container: true,
              header: true,
              child: Text(
                title,
                textAlign: textAlign,
                style: text.headlineMedium?.copyWith(color: tone.foreground),
              ),
            ),
            if (intro != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                intro!,
                textAlign: textAlign,
                style: text.bodyLarge?.copyWith(color: tone.body),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(height: AppSpacing.md),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
