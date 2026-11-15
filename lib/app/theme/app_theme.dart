import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import 'app_colors.dart';
import 'app_effects.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the Material theme for a given [Breakpoint].
///
/// Themes are cached per breakpoint, so resizing within a breakpoint does
/// not rebuild ThemeData. Every button, field, card, chip and tooltip takes
/// its colours from [AppColors] here — widgets should not restyle them.
abstract final class AppTheme {
  static final Map<Breakpoint, ThemeData> _cache = {};

  static ThemeData forBreakpoint(Breakpoint bp) =>
      _cache.putIfAbsent(bp, () => _build(bp));

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
  );

  /// Visible keyboard-focus outline for buttons (navy on light surfaces).
  static WidgetStateProperty<BorderSide?> _focusSide(
    Color color, {
    BorderSide? otherwise,
  }) => WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.focused)
        ? BorderSide(color: color, width: 2)
        : otherwise,
  );

  static ThemeData _build(Breakpoint bp) {
    final text = AppTypography.textTheme(bp);

    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      secondary: AppColors.accent,
      onSecondary: AppColors.primary,
      tertiary: AppColors.secondary,
      onTertiary: AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textSecondary,
      onSurfaceVariant: AppColors.textMuted,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.surfaceMuted,
      surfaceContainer: AppColors.surfaceMuted,
      outline: AppColors.inputBorder,
      outlineVariant: AppColors.border,
    );

    const minSize = Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 28, vertical: 16);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.bodyFamily,
      textTheme: text,
      focusColor: AppColors.accent.withValues(alpha: 0.28),
      hoverColor: AppColors.primary.withValues(alpha: 0.04),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // Primary CTA: orange fill, NAVY label (6.4:1; white would be 2.6:1).
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _shape,
              textStyle: text.labelLarge,
              elevation: 0,
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.disabled)) {
                  return AppColors.surfaceMuted;
                }
                if (s.contains(WidgetState.pressed)) {
                  return AppColors.accentPressed;
                }
                if (s.contains(WidgetState.hovered) ||
                    s.contains(WidgetState.focused)) {
                  return AppColors.accentHover;
                }
                return AppColors.accent;
              }),
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.disabled)
                    ? AppColors.textMuted
                    : AppColors.primary,
              ),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              side: _focusSide(AppColors.primary),
              // Glossy finish: vertical orange gradient + soft orange glow.
              // The solid backgroundColor above stays as the fallback and
              // for the disabled state.
              backgroundBuilder: (context, states, child) {
                if (states.contains(WidgetState.disabled)) {
                  return child ?? const SizedBox.shrink();
                }
                final lit =
                    states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused);
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: states.contains(WidgetState.pressed)
                        ? null
                        : lit
                        ? AppEffects.glossyOrangeHover
                        : AppEffects.glossyOrange,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppSpacing.radiusSm),
                    ),
                    boxShadow: lit ? AppEffects.ctaShadow : null,
                  ),
                  child: child,
                );
              },
            ),
      ),
      // Secondary solid CTA: navy fill, white label.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _shape,
              textStyle: text.labelLarge,
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) =>
                    s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.pressed)
                    ? AppColors.secondary
                    : AppColors.primary,
              ),
              side: _focusSide(AppColors.accent),
            ),
      ),
      // Outline CTA on light surfaces: navy border/label, navy fill on hover.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _shape,
              textStyle: text.labelLarge,
            ).copyWith(
              foregroundColor: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.disabled)) {
                  return AppColors.textMuted;
                }
                return s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.pressed)
                    ? AppColors.white
                    : AppColors.primary;
              }),
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) =>
                    s.contains(WidgetState.hovered) ||
                        s.contains(WidgetState.pressed)
                    ? AppColors.primary
                    : Colors.transparent,
              ),
              side: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.disabled)) {
                  return const BorderSide(color: AppColors.border, width: 1.5);
                }
                if (s.contains(WidgetState.focused)) {
                  return const BorderSide(color: AppColors.accent, width: 2.5);
                }
                return const BorderSide(color: AppColors.primary, width: 1.5);
              }),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: minSize,
          shape: _shape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minSize, shape: _shape),
      ),

      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      ),

      chipTheme: ChipThemeData(
        shape: _shape,
        side: const BorderSide(color: AppColors.border),
        backgroundColor: AppColors.white,
        labelStyle: text.labelMedium?.copyWith(color: AppColors.primary),
        selectedColor: AppColors.primary,
        secondaryLabelStyle: text.labelMedium?.copyWith(color: AppColors.white),
        checkmarkColor: AppColors.accent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),

      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: AppColors.inputBorder, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.primary : null,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.white),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: AppColors.textMuted),
        floatingLabelStyle: text.bodyMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: text.bodyMedium?.copyWith(color: AppColors.textMuted),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall?.copyWith(color: AppColors.error),
        errorMaxLines: 3,
        border: _inputBorder(AppColors.inputBorder),
        enabledBorder: _inputBorder(AppColors.inputBorder),
        focusedBorder: _inputBorder(AppColors.primary, width: 2),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 2),
        disabledBorder: _inputBorder(AppColors.border),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),

      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
        ),
        textStyle: text.bodySmall?.copyWith(
          color: AppColors.white,
          fontSize: 13,
          height: 1.4,
        ),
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
