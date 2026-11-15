import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_effects.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/site_section.dart';
import '../../domain/achievement.dart';

/// Key-figure card: icon, value and label.
///
/// Real values count up once (1.2 s, ease-out) when the card is first
/// built; instant when reduced motion is requested. Placeholders show "—"
/// and are announced as "not yet provided".
class AchievementCard extends StatelessWidget {
  const AchievementCard({super.key, required this.achievement});

  final Achievement achievement;

  static const countUpDuration = AppMotion.countUp;

  @override
  Widget build(BuildContext context) {
    final tone = SectionTone.of(context);
    final text = Theme.of(context).textTheme;
    final value = achievement.value;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final valueStyle = TextStyle(
      fontFamily: AppTypography.headingFamily,
      fontWeight: FontWeight.w700,
      fontSize: 40,
      height: 1.1,
      // Real figures are orange on navy; placeholder dashes stay neutral.
      color: tone.isDark && value != null ? AppColors.accent : tone.foreground,
    );

    final Widget valueText = value == null || reduceMotion
        ? Text(achievement.formatValue(), style: valueStyle)
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: countUpDuration,
            curve: AppMotion.standard,
            builder: (context, v, _) => Text(
              achievement.formatValue(
                value is int ? v.round() : double.parse(v.toStringAsFixed(1)),
              ),
              style: valueStyle,
            ),
          );

    return Semantics(
      container: true,
      label:
          '${achievement.label}: '
          '${value == null ? 'not yet provided' : achievement.formatValue()}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 168),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: tone.isDark ? null : AppColors.white,
          // Dark bands: translucent glass card; light: soft shadow.
          gradient: tone.isDark ? AppEffects.darkCardSurface : null,
          boxShadow: tone.isDark ? null : AppEffects.cardShadow,
          border: Border(
            top: const BorderSide(color: AppColors.accent, width: 2),
            left: BorderSide(
              color: tone.isDark ? AppEffects.glassBorder : AppColors.border,
            ),
            right: BorderSide(
              color: tone.isDark ? AppEffects.glassBorder : AppColors.border,
            ),
            bottom: BorderSide(
              color: tone.isDark ? AppEffects.glassBorder : AppColors.border,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(achievement.icon, color: tone.accent, size: 28),
            const SizedBox(height: AppSpacing.md),
            valueText,
            const SizedBox(height: AppSpacing.xs),
            Text(
              achievement.label,
              style: text.bodyMedium?.copyWith(color: tone.body),
            ),
          ],
        ),
      ),
    );
  }
}
