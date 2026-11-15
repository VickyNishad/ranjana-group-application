import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/responsive/responsive_value.dart';
import 'app_colors.dart';

/// Typography tokens. Poppins for headings and body (bundled, SIL OFL).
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
  static const headingFamily = 'Poppins';
  static const bodyFamily = 'Poppins';

  static const _display = ResponsiveValue<double>(
    xs: 28,
    mobile: 32,
    tablet: 42,
    laptop: 50,
    desktop: 54,
    xl: 60,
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
          letterSpacing: -0.015 * size,
          color: AppColors.textPrimary,
        );

    const body = TextStyle(
      fontFamily: bodyFamily,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.7,
    );

    return TextTheme(
      displayLarge: heading(
        _display.resolve(bp),
        FontWeight.w700,
        height: 1.15,
      ),
      headlineLarge: heading(_h1.resolve(bp), FontWeight.w700, height: 1.2),
      headlineMedium: heading(_h2.resolve(bp), FontWeight.w600, height: 1.25),
      headlineSmall: heading(_h3.resolve(bp) + 2, FontWeight.w600, height: 1.3),
      titleLarge: heading(_h3.resolve(bp), FontWeight.w600, height: 1.3),
      titleMedium: heading(16, FontWeight.w600, height: 1.4),
      titleSmall: heading(14, FontWeight.w600, height: 1.4),
      bodyLarge: body.copyWith(fontSize: _lead.resolve(bp)),
      bodyMedium: body.copyWith(fontSize: 16),
      bodySmall: body.copyWith(
        fontSize: 14,
        color: AppColors.textMuted,
        height: 1.6,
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
        letterSpacing: 1.4,
        height: 1.3,
        color: AppColors.accentText,
      ),
    );
  }
}
