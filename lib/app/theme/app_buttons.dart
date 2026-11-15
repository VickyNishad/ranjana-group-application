import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'app_typography.dart';

/// Button size variants. The theme gives every button the DEFAULT size
/// (44 px); pass one of these as `style:` to switch size. They only set
/// dimensions, so colours and states still come from the theme.
///
/// ```dart
/// FilledButton(style: AppButtons.large, ...)
/// OutlinedButton(style: AppButtons.small, ...)
/// ```
abstract final class AppButtons {
  /// 36 px — card actions, inline actions, chips. On touch screens the tap
  /// area is still padded to 48 px by the theme's tap target size.
  static final small = _size(
    height: AppSpacing.buttonHeightSm,
    horizontal: 14,
    fontSize: 13,
    iconSize: AppSpacing.iconSm,
  );

  /// 40 px — compact header call to action.
  static final compact = _size(
    height: 40,
    horizontal: 16,
    fontSize: 14,
    iconSize: AppSpacing.icon,
  );

  /// 44 px — the theme default (forms, header CTA, general use).
  static final medium = _size(
    height: AppSpacing.buttonHeight,
    horizontal: 18,
    fontSize: 14,
    iconSize: AppSpacing.icon,
  );

  /// 48 px — hero and section calls to action.
  static final large = _size(
    height: AppSpacing.buttonHeightLg,
    horizontal: 20,
    fontSize: 15,
    iconSize: AppSpacing.icon,
  );

  static ButtonStyle _size({
    required double height,
    required double horizontal,
    required double fontSize,
    required double iconSize,
  }) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(height, height)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: horizontal),
    ),
    iconSize: WidgetStatePropertyAll(iconSize),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTypography.bodyFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.2,
      ),
    ),
  );
}
