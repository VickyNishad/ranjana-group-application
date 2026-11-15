import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_colors.dart';
import 'package:ranjana_group/core/utils/color_contrast.dart';

/// Verifies every foreground/background pairing the design system allows
/// meets WCAG 2.1 AA: 4.5:1 for text, 3:1 for UI component boundaries.
void main() {
  const textPairs = {
    // Light surfaces.
    'dark text on white': (AppColors.textPrimary, AppColors.white),
    'dark text on light grey': (AppColors.textPrimary, AppColors.surfaceMuted),
    'body text on white': (AppColors.textSecondary, AppColors.white),
    'body text on light grey': (
      AppColors.textSecondary,
      AppColors.surfaceMuted,
    ),
    'muted text on white': (AppColors.textMuted, AppColors.white),
    'muted text on light grey': (AppColors.textMuted, AppColors.surfaceMuted),
    'navy on white': (AppColors.primary, AppColors.white),
    'orange text (links/labels) on white': (
      AppColors.accentText,
      AppColors.white,
    ),
    'orange text on light grey': (AppColors.accentText, AppColors.surfaceMuted),
    // Dark surfaces.
    'white on navy': (AppColors.white, AppColors.primary),
    'white on deep navy': (AppColors.white, AppColors.primaryDark),
    'white on industrial blue': (AppColors.white, AppColors.secondary),
    'light grey text on navy': (AppColors.onPrimaryMuted, AppColors.primary),
    'light grey text on deep navy': (
      AppColors.onPrimaryMuted,
      AppColors.primaryDark,
    ),
    'orange on navy': (AppColors.accent, AppColors.primary),
    'orange on deep navy': (AppColors.accent, AppColors.primaryDark),
    'amber on navy': (AppColors.highlight, AppColors.primary),
    // Buttons: navy label on every orange state.
    'navy label on orange button': (AppColors.primary, AppColors.accent),
    'navy label on orange hover': (AppColors.primary, AppColors.accentHover),
    'navy label on orange pressed': (
      AppColors.primary,
      AppColors.accentPressed,
    ),
    'white label on navy button': (AppColors.white, AppColors.primary),
    'white label on navy hover (industrial blue)': (
      AppColors.white,
      AppColors.secondary,
    ),
    'disabled label on disabled fill': (
      AppColors.textMuted,
      AppColors.surfaceMuted,
    ),
    // Status.
    'error on white': (AppColors.error, AppColors.white),
    'success on white': (AppColors.success, AppColors.white),
    'warning on white': (AppColors.warning, AppColors.white),
    'notice text on notice bg': (AppColors.noticeText, AppColors.noticeBg),
  };

  textPairs.forEach((name, pair) {
    test('$name meets AA text contrast (4.5:1)', () {
      final ratio = contrastRatio(pair.$1, pair.$2);
      expect(
        ratio,
        greaterThanOrEqualTo(WcagAA.normalText),
        reason: '$name = ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  const uiPairs = {
    'input outline on white': (AppColors.inputBorder, AppColors.white),
    'focus outline (navy) on white': (AppColors.primary, AppColors.white),
    'focus outline (orange) on navy': (AppColors.accent, AppColors.primary),
  };
  uiPairs.forEach((name, pair) {
    test('$name meets AA non-text contrast (3:1)', () {
      expect(contrastRatio(pair.$1, pair.$2), greaterThanOrEqualTo(3));
    });
  });

  test('vibrant orange and amber are documented as NOT text-safe on white', () {
    expect(
      contrastRatio(AppColors.accent, AppColors.white),
      lessThan(WcagAA.normalText),
    );
    expect(
      contrastRatio(AppColors.highlight, AppColors.white),
      lessThan(WcagAA.normalText),
    );
    // …and white labels on orange buttons would fail too.
    expect(
      contrastRatio(AppColors.white, AppColors.accent),
      lessThan(WcagAA.normalText),
    );
  });

  test('approved palette values', () {
    expect(AppColors.primary.toARGB32(), 0xFF071D3A);
    expect(AppColors.secondary.toARGB32(), 0xFF123F70);
    expect(AppColors.accent.toARGB32(), 0xFFFF7900);
    expect(AppColors.highlight.toARGB32(), 0xFFF59E0B);
    expect(AppColors.surfaceMuted.toARGB32(), 0xFFF2F5F9);
    expect(AppColors.textPrimary.toARGB32(), 0xFF152B4A);
    expect(AppColors.textSecondary.toARGB32(), 0xFF46566B);
    expect(AppColors.border.toARGB32(), 0xFFDCE4ED);
    expect(AppColors.accentText.toARGB32(), 0xFFC2410C);
  });

  test('contrastRatio is symmetric and bounded', () {
    expect(contrastRatio(AppColors.white, AppColors.white), closeTo(1, 0.001));
    expect(
      contrastRatio(AppColors.primary, AppColors.white),
      closeTo(contrastRatio(AppColors.white, AppColors.primary), 0.0001),
    );
  });
}
