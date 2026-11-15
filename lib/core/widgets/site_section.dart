import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_effects.dart';
import '../../app/theme/app_spacing.dart';
import '../constants/site_images.dart';
import '../responsive/responsive.dart';
import 'reveal.dart';
import 'site_image_view.dart';

/// Background tone of a page section. Child widgets (headings, cards,
/// links) read it via [SectionTone.of] and adapt their colours.
enum SectionTone {
  white(AppColors.white),
  grey(AppColors.surfaceMuted),
  navy(AppColors.primary);

  const SectionTone(this.background);
  final Color background;

  bool get isDark => this == SectionTone.navy;

  /// Primary text colour on this tone.
  Color get foreground => isDark ? AppColors.white : AppColors.textPrimary;

  /// Body text colour on this tone.
  Color get body => isDark ? AppColors.onPrimaryMuted : AppColors.textSecondary;

  /// Eyebrow / accent text colour on this tone (contrast-safe).
  Color get accent => isDark ? AppColors.accent : AppColors.accentText;

  /// Standard card surface on this tone: flat translucent white on navy;
  /// white with a hairline border and a soft shadow on light tones.
  BoxDecoration cardDecoration({double radius = AppSpacing.radiusLg}) =>
      BoxDecoration(
        color: isDark
            ? AppColors.white.withValues(alpha: 0.06)
            : AppColors.white,
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        border: Border.all(
          color: isDark
              ? AppColors.white.withValues(alpha: 0.12)
              : AppColors.border,
        ),
        boxShadow: isDark ? null : AppEffects.cardShadow,
      );

  static SectionTone of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SectionToneScope>()?.tone ??
      SectionTone.white;
}

/// Provides a [SectionTone] to descendants (used by [SiteSection]; also for
/// dark panels inside light sections).
class SectionToneScope extends InheritedWidget {
  const SectionToneScope({super.key, required this.tone, required super.child});
  final SectionTone tone;

  @override
  bool updateShouldNotify(SectionToneScope oldWidget) => tone != oldWidget.tone;
}

/// Full-bleed page section: background, responsive vertical rhythm,
/// centred content column and a one-time reveal animation.
class SiteSection extends StatelessWidget {
  const SiteSection({
    super.key,
    required this.child,
    this.tone = SectionTone.white,
    this.verticalScale = 1,
    this.reveal = true,
    this.semanticLabel,
    this.backgroundImage,
    this.gradient,
  });

  final Widget child;
  final SectionTone tone;

  /// Optional cinematic photo behind the section, under a dark navy overlay.
  /// Forces the dark (navy) tone so text and cards adapt.
  final SiteImage? backgroundImage;

  /// Optional background gradient (use sparingly; flat tones are preferred).
  final Gradient? gradient;

  /// Multiplier for the standard section padding (e.g. 1.25 for a hero).
  final double verticalScale;
  final bool reveal;

  /// Optional landmark label for screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final pad =
        AppSpacing.sectionVertical.resolve(context.breakpoint) * verticalScale;
    Widget content = ContentContainer(child: child);
    if (reveal) content = Reveal(child: content);

    final image = backgroundImage;
    final effectiveTone = image != null ? SectionTone.navy : tone;
    final padded = SectionToneScope(
      tone: effectiveTone,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: pad),
        child: content,
      ),
    );

    final Widget background;
    if (image != null) {
      background = Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: SiteImageView.fill(image: image, semanticLabel: image.alt),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: AppEffects.bandOverlay),
            ),
          ),
          padded,
        ],
      );
    } else {
      background = DecoratedBox(
        decoration: BoxDecoration(
          color: gradient == null ? effectiveTone.background : null,
          gradient: gradient,
        ),
        child: padded,
      );
    }

    return Semantics(
      container: true,
      // Keep headings, text, images and buttons as separate nodes for
      // screen readers instead of merging the section into one label.
      explicitChildNodes: true,
      label: semanticLabel,
      child: background,
    );
  }
}
