import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';
import 'app_colors.dart';
import 'app_effects.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the Material theme for a given [Breakpoint].
///
/// Themes are cached per breakpoint, so resizing within a breakpoint does
/// not rebuild ThemeData. Every button, field, card, chip and tooltip takes
/// its colours from [AppColors] here — widgets should not restyle them.
abstract final class AppTheme {
  static final Map<Breakpoint, ThemeData> _cache = {};

  /// Text style for typed input (15 px body text). Material 3 fields default
  /// to bodyLarge (the lead-paragraph size); pass this as `style:` so every
  /// single-line input is [AppSpacing.inputHeight] tall.
  static TextStyle? inputText(BuildContext context) => Theme.of(
    context,
  ).textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary);

  /// Wraps a [DropdownMenu] so its trailing arrow button fits inside a
  /// standard [AppSpacing.inputHeight] field (the whole field is the tap
  /// target, so the arrow does not need its own 48 px touch area).
  static Widget compactDropdown(BuildContext context, Widget child) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            minimumSize: const Size(32, 32),
            iconSize: 20,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: _shape,
          ),
        ),
      ),
      child: child,
    );
  }

  static ThemeData forBreakpoint(Breakpoint bp) =>
      _cache.putIfAbsent(bp, () => _build(bp));

  static const _radius = BorderRadius.all(Radius.circular(AppSpacing.radiusSm));
  static const _shape = RoundedRectangleBorder(borderRadius: _radius);

  /// Menus and dropdown panels: white, hairline border, 12 px corners.
  static const _menuStyle = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(AppColors.white),
    surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
    elevation: WidgetStatePropertyAll(6),
    shadowColor: WidgetStatePropertyAll(AppColors.shadowStrong),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        side: BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
      ),
    ),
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

    // Default button size (44 px); see AppButtons for small / large.
    const minSize = Size(AppSpacing.buttonHeight, AppSpacing.buttonHeight);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 18);
    const buttonIconSize = WidgetStatePropertyAll(AppSpacing.icon);

    // One input style for text fields and dropdown menus (DropdownMenu
    // does not fall back to the global input theme on its own).
    final inputs = InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
      focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
      errorBorder: _inputBorder(AppColors.error),
      focusedErrorBorder: _inputBorder(AppColors.error, width: 1.5),
      disabledBorder: _inputBorder(AppColors.border),
    );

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
      // Buttons may be visually 36-44 px; touch targets stay >= 48 px.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),

      // Primary CTA: flat orange fill, NAVY label (6.4:1; white would be
      // 2.6:1). Hover: slightly deeper orange + soft navy shadow.
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _shape,
              textStyle: text.labelLarge,
              elevation: 0,
            ).copyWith(
              iconSize: buttonIconSize,
              animationDuration: AppMotion.fast,
              backgroundColor: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.disabled)) {
                  return AppColors.surfaceMuted;
                }
                if (s.contains(WidgetState.pressed) ||
                    s.contains(WidgetState.hovered) ||
                    s.contains(WidgetState.focused)) {
                  return AppColors.accentPressed;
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
              backgroundBuilder: (context, states, child) {
                final lift =
                    !states.contains(WidgetState.disabled) &&
                    !states.contains(WidgetState.pressed) &&
                    (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused));
                return AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.fast),
                  curve: AppMotion.standard,
                  decoration: BoxDecoration(
                    borderRadius: _radius,
                    boxShadow: lift
                        ? AppEffects.buttonHoverShadow
                        : const <BoxShadow>[],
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
              iconSize: buttonIconSize,
              animationDuration: AppMotion.fast,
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
      // Outline CTA on light surfaces: 1 px navy border, faint navy tint on
      // hover (no full inversion).
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: minSize,
              padding: buttonPadding,
              shape: _shape,
              textStyle: text.labelLarge,
            ).copyWith(
              iconSize: buttonIconSize,
              animationDuration: AppMotion.fast,
              foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.disabled)
                    ? AppColors.textMuted
                    : AppColors.primary,
              ),
              backgroundColor: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.pressed)) {
                  return AppColors.primary.withValues(alpha: 0.10);
                }
                if (s.contains(WidgetState.hovered)) {
                  return AppColors.primary.withValues(alpha: 0.05);
                }
                return Colors.transparent;
              }),
              side: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.disabled)) {
                  return const BorderSide(color: AppColors.border);
                }
                if (s.contains(WidgetState.focused)) {
                  return const BorderSide(color: AppColors.accent, width: 2);
                }
                return const BorderSide(color: AppColors.primary);
              }),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: minSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: _shape,
          textStyle: text.labelLarge,
        ).copyWith(iconSize: buttonIconSize),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(40, 40),
          iconSize: 20,
          shape: _shape,
        ),
      ),

      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusLg)),
        ),
      ),

      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
        ),
        side: const BorderSide(color: AppColors.border),
        backgroundColor: AppColors.white,
        labelStyle: text.labelMedium?.copyWith(color: AppColors.primary),
        selectedColor: AppColors.primary,
        secondaryLabelStyle: text.labelMedium?.copyWith(color: AppColors.white),
        checkmarkColor: AppColors.accent,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),

      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: AppColors.inputBorder, width: 1.5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.primary : null,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.white),
      ),

      // Inputs: 46 px tall (15 px text x 1.6 line height + 2 x 11 px),
      // thin neutral border, 1.5 px navy border on focus.
      inputDecorationTheme: inputs,

      menuTheme: const MenuThemeData(style: _menuStyle),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: _menuStyle,
        inputDecorationTheme: inputs,
        textStyle: text.bodyMedium?.copyWith(color: AppColors.textPrimary),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: AppColors.shadowStrong,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.border),
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
      ),

      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusXs)),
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
