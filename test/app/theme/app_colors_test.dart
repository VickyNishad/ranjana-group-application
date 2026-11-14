import 'package:flutter_test/flutter_test.dart';
import 'package:ranjana_group/app/theme/app_colors.dart';
import 'package:ranjana_group/core/utils/color_contrast.dart';

/// Verifies every foreground/background pairing the design system allows
/// meets WCAG 2.1 AA for normal-size text.
void main() {
  const textPairs = {
    'navy heading on white': (AppColors.navy, AppColors.white),
    'ink body on white': (AppColors.ink, AppColors.white),
    'ink body on light grey': (AppColors.ink, AppColors.lightGrey),
    'muted on white': (AppColors.inkMuted, AppColors.white),
    'muted on light grey': (AppColors.inkMuted, AppColors.lightGrey),
    'gold-text on white': (AppColors.goldText, AppColors.white),
    'gold-text on light grey': (AppColors.goldText, AppColors.lightGrey),
    'white on navy': (AppColors.white, AppColors.navy),
    'gold on navy': (AppColors.gold, AppColors.navy),
    'gold on navy-deep': (AppColors.gold, AppColors.navyDeep),
    'muted on navy': (AppColors.onNavyMuted, AppColors.navy),
    'navy label on gold button': (AppColors.navy, AppColors.gold),
    'navy label on gold hover': (AppColors.navy, AppColors.goldDark),
    'error on white': (AppColors.error, AppColors.white),
    'success on white': (AppColors.success, AppColors.white),
    'notice text on notice bg': (AppColors.noticeText, AppColors.noticeBg),
  };

  textPairs.forEach((name, pair) {
    test('$name meets AA (4.5:1)', () {
      final ratio = contrastRatio(pair.$1, pair.$2);
      expect(
        ratio,
        greaterThanOrEqualTo(WcagAA.normalText),
        reason: '$name = ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  test('raw gold on white is documented as NOT text-safe', () {
    expect(
      contrastRatio(AppColors.gold, AppColors.white),
      lessThan(WcagAA.normalText),
    );
  });

  test('contrastRatio is symmetric and bounded', () {
    expect(contrastRatio(AppColors.white, AppColors.white), closeTo(1, 0.001));
    expect(
      contrastRatio(AppColors.navy, AppColors.white),
      closeTo(contrastRatio(AppColors.white, AppColors.navy), 0.0001),
    );
  });
}
