import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the Material theme for a given [Breakpoint].
///
/// Themes are cached per breakpoint, so resizing within a breakpoint does
/// not rebuild ThemeData.
abstract final class AppTheme {
  static final Map<Breakpoint, ThemeData> _cache = {};

  static ThemeData forBreakpoint(Breakpoint bp) =>
      _cache.putIfAbsent(bp, () => _build(bp));

  static const _sharp = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
  );

  static ThemeData _build(Breakpoint bp) {
    final text = AppTypography.textTheme(bp);

    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navy,
      onPrimary: AppColors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.navy,
      tertiary: AppColors.goldText,
      onTertiary: AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.lightGrey,
      surfaceContainer: AppColors.lightGrey,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    const minSize = Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 28, vertical: 16);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.white,
      fontFamily: AppTypography.bodyFamily,
      textTheme: text,
      // Clearly visible keyboard focus indicator.
      focusColor: AppColors.gold.withValues(alpha: 0.35),
      hoverColor: AppColors.navy.withValues(alpha: 0.04),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // Primary CTA: gold fill, navy label (≈6.1:1 contrast).
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.navy,
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _sharp,
              textStyle: text.labelLarge,
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) =>
                    s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.pressed)
                    ? AppColors.goldDark
                    : AppColors.gold,
              ),
            ),
      ),
      // Secondary CTA: navy fill, white label.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: minSize,
          padding: buttonPadding,
          shape: _sharp,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy, width: 1.5),
          minimumSize: minSize,
          padding: buttonPadding,
          shape: _sharp,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: minSize,
          shape: _sharp,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minSize, shape: _sharp),
      ),

      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      ),

      chipTheme: ChipThemeData(
        shape: _sharp,
        side: const BorderSide(color: AppColors.border),
        labelStyle: text.labelMedium?.copyWith(color: AppColors.navy),
        selectedColor: AppColors.navy,
        secondaryLabelStyle: text.labelMedium?.copyWith(color: AppColors.white),
        checkmarkColor: AppColors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: AppColors.navy),
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
        errorStyle: text.bodySmall?.copyWith(color: AppColors.error),
        errorMaxLines: 3,
        border: _inputBorder(AppColors.border),
        enabledBorder: _inputBorder(AppColors.border),
        focusedBorder: _inputBorder(AppColors.navy, width: 2),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 2),
      ),

      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(color: AppColors.navy),
        textStyle: TextStyle(color: AppColors.white, fontSize: 13),
      ),

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusSm),
        ),
        borderSide: BorderSide(color: color, width: width),
      );
}
