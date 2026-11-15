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
/// * labelLarge     — buttons (default size; small/large adjust it)
/// * labelSmall     — eyebrow / overline (uppercase, tracked)
abstract final class AppTypography {
  static const headingFamily = 'Poppins';
  static const bodyFamily = 'Poppins';

  static const _display = ResponsiveValue<double>(
    xs: 32,
    mobile: 34,
    tablet: 42,
    laptop: 50,
    desktop: 56,
    xl: 64,
  );
  static const _h1 = ResponsiveValue<double>(
    xs: 28,
    mobile: 30,
    tablet: 34,
    laptop: 38,
    desktop: 42,
    xl: 46,
  );
  static const _h2 = ResponsiveValue<double>(
    xs: 24,
    mobile: 26,
    tablet: 28,
    laptop: 32,
    desktop: 34,
    xl: 36,
  );
  static const _h3 = ResponsiveValue<double>(
    mobile: 17,
    tablet: 18,
    desktop: 19,
    xl: 20,
  );
  static const _lead = ResponsiveValue<double>(
    mobile: 16,
    tablet: 17,
    laptop: 18,
  );

  static TextTheme textTheme(Breakpoint bp) {
    TextStyle heading(
      double size,
      FontWeight weight, {
      double height = 1.2,
      double tracking = -0.015,
    }) => TextStyle(
      fontFamily: headingFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: tracking * size,
      color: AppColors.textPrimary,
    );

    const body = TextStyle(
      fontFamily: bodyFamily,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.6,
    );

    return TextTheme(
      displayLarge: heading(
        _display.resolve(bp),
        FontWeight.w700,
        height: 1.12,
        tracking: -0.02,
      ),
      headlineLarge: heading(_h1.resolve(bp), FontWeight.w700, height: 1.18),
      headlineMedium: heading(_h2.resolve(bp), FontWeight.w600, height: 1.22),
      headlineSmall: heading(_h3.resolve(bp) + 3, FontWeight.w600, height: 1.3),
      titleLarge: heading(
        _h3.resolve(bp),
        FontWeight.w600,
        height: 1.35,
        tracking: -0.01,
      ),
      titleMedium: heading(15, FontWeight.w600, height: 1.4, tracking: 0),
      titleSmall: heading(14, FontWeight.w600, height: 1.4, tracking: 0),
      bodyLarge: body.copyWith(fontSize: _lead.resolve(bp)),
      bodyMedium: body.copyWith(fontSize: 15),
      bodySmall: body.copyWith(
        fontSize: 13,
        color: AppColors.textMuted,
        height: 1.5,
      ),
      labelLarge: const TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
      ),
      labelMedium: const TextStyle(
        fontFamily: bodyFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      labelSmall: const TextStyle(
        fontFamily: headingFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        height: 1.3,
        color: AppColors.accentText,
      ),
    );
  }
}
