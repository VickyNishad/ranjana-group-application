import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/responsive/responsive_value.dart';
import 'app_colors.dart';

/// Typography tokens. Headings: Montserrat. Body: Inter (both bundled).
///
/// Sizes scale per [Breakpoint]; the theme is rebuilt when the breakpoint
/// changes, so widgets just use `Theme.of(context).textTheme.*`.
///
/// Role mapping used across the site:
/// * displayLarge   — hero headline
/// * headlineLarge  — page title (H1)
/// * headlineMedium — section title (H2)
/// * titleLarge     — card / sub-section title (H3)
/// * titleMedium    — small heading, nav items
/// * bodyLarge      — lead paragraphs
/// * bodyMedium     — default body
/// * bodySmall      — captions, meta
/// * labelLarge     — buttons
/// * labelSmall     — eyebrow / overline (uppercase, tracked)
abstract final class AppTypography {
  static const headingFamily = 'Montserrat';
  static const bodyFamily = 'Inter';

  static const _display = ResponsiveValue<double>(
    xs: 30,
    mobile: 34,
    tablet: 44,
    laptop: 52,
    desktop: 58,
    xl: 64,
  );
  static const _h1 = ResponsiveValue<double>(
    xs: 26,
    mobile: 28,
    tablet: 34,
    laptop: 40,
    desktop: 44,
    xl: 48,
  );
  static const _h2 = ResponsiveValue<double>(
    xs: 22,
    mobile: 24,
    tablet: 28,
    laptop: 32,
    desktop: 34,
    xl: 36,
  );
  static const _h3 = ResponsiveValue<double>(
    xs: 18,
    mobile: 19,
    tablet: 20,
    laptop: 22,
    xl: 24,
  );
  static const _lead = ResponsiveValue<double>(mobile: 17, laptop: 18, xl: 20);

  static TextTheme textTheme(Breakpoint bp) {
    TextStyle heading(double size, FontWeight weight, {double height = 1.2}) =>
        TextStyle(
          fontFamily: headingFamily,
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: -0.01 * size,
          color: AppColors.navy,
        );

    const body = TextStyle(
      fontFamily: bodyFamily,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
      height: 1.6,
    );

    return TextTheme(
      displayLarge: heading(_display.resolve(bp), FontWeight.w800, height: 1.1),
      headlineLarge: heading(_h1.resolve(bp), FontWeight.w700, height: 1.15),
      headlineMedium: heading(_h2.resolve(bp), FontWeight.w700),
      headlineSmall: heading(_h3.resolve(bp) + 2, FontWeight.w700),
      titleLarge: heading(_h3.resolve(bp), FontWeight.w600, height: 1.3),
      titleMedium: heading(16, FontWeight.w600, height: 1.4),
      titleSmall: heading(14, FontWeight.w600, height: 1.4),
      bodyLarge: body.copyWith(fontSize: _lead.resolve(bp)),
      bodyMedium: body.copyWith(fontSize: 16),
      bodySmall: body.copyWith(
        fontSize: 14,
        color: AppColors.inkMuted,
        height: 1.5,
      ),
      labelLarge: const TextStyle(
        fontFamily: bodyFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.2,
      ),
      labelMedium: const TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      labelSmall: const TextStyle(
        fontFamily: headingFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        height: 1.3,
        color: AppColors.goldText,
      ),
    );
  }
}
