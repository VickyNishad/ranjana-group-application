import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_effects.dart';
import '../../app/theme/app_spacing.dart';
import 'site_section.dart';

/// Content for a [FeatureCard]: icon, title, body.
typedef FeatureItem = ({IconData icon, String title, String body});

/// Icon + title + body card with a hairline border. Adapts to dark tones.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.title,
    this.body,
    this.icon,
    this.leading,
    this.footer,
  });

  final String title;
  final String? body;
  final IconData? icon;

  /// Custom leading widget (overrides [icon]), e.g. a step number.
  final Widget? leading;

  /// Optional widget at the bottom (e.g. a placeholder notice or link).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    final dark = tone.isDark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark
            ? null
            : (tone == SectionTone.grey
                  ? AppColors.white
                  : AppColors.surfaceMuted),
        // Dark bands: translucent glass card; light: soft shadow.
        gradient: dark ? AppEffects.darkCardSurface : null,
        boxShadow: dark ? null : AppEffects.cardShadow,
        border: Border(
          top: const BorderSide(color: AppColors.accent, width: 2),
          left: BorderSide(
            color: dark ? AppEffects.glassBorder : AppColors.border,
          ),
          right: BorderSide(
            color: dark ? AppEffects.glassBorder : AppColors.border,
          ),
          bottom: BorderSide(
            color: dark ? AppEffects.glassBorder : AppColors.border,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null)
              leading!
            else if (icon != null)
              Icon(
                icon,
                size: 32,
                color: dark ? AppColors.accent : AppColors.accentText,
              ),
            if (leading != null || icon != null)
              const SizedBox(height: AppSpacing.md),
            Semantics(
              container: true,
              header: true,
              child: Text(
                title,
                style: text.titleLarge?.copyWith(color: tone.foreground),
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(body!, style: text.bodyMedium?.copyWith(color: tone.body)),
            ],
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.md),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
