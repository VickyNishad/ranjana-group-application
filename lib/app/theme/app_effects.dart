import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Visual-effect tokens: glass, photo overlays, surfaces and shadows.
/// Motion lives in [AppMotion] (app_motion.dart). Colours always come from [AppColors].
///
/// Rules: restrained. Blur only on the scrolled header; buttons are flat;
/// gradients only as photo overlays (text sits on the darkest stop);
/// shadows are soft and navy-tinted.
abstract final class AppEffects {
  // ---- Glass ---------------------------------------------------------------
  /// Backdrop blur sigma for glass surfaces.
  static const double glassBlur = 14;

  /// Navy glass tint (header after scroll, drawer, hero controls).
  static final glassNavy = AppColors.primary.withValues(alpha: 0.90);

  /// Lighter navy glass for small panels over imagery.
  static final glassNavySoft = AppColors.primary.withValues(alpha: 0.45);

  /// Hairline highlight on glass edges.
  static final glassBorder = AppColors.white.withValues(alpha: 0.14);

  // ---- Overlays on photography ----------------------------------------------
  /// Hero / banner overlay, wide screens: dark on the text side (left),
  /// lighter towards the right so the image stays visible.
  static final heroOverlayWide = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      AppColors.primaryDark.withValues(alpha: 0.94),
      AppColors.primary.withValues(alpha: 0.78),
      AppColors.primary.withValues(alpha: 0.30),
    ],
    stops: const [0, 0.5, 1],
  );

  /// Hero / banner overlay, narrow screens: text covers the full width, so
  /// the overlay is uniformly strong, darkest at the bottom.
  static final heroOverlayNarrow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primaryDark.withValues(alpha: 0.80),
      AppColors.primary.withValues(alpha: 0.82),
      AppColors.primaryDark.withValues(alpha: 0.95),
    ],
  );

  /// Top fade under a transparent header so nav text stays readable.
  static final headerScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primaryDark.withValues(alpha: 0.70),
      AppColors.primaryDark.withValues(alpha: 0),
    ],
  );

  /// Dark photo band (achievements, enquiry): uniformly dark.
  static final bandOverlay = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryDark.withValues(alpha: 0.93),
      AppColors.primary.withValues(alpha: 0.88),
      AppColors.secondary.withValues(alpha: 0.86),
    ],
  );

  // ---- Surfaces --------------------------------------------------------------
  /// Premium light section background (white → light grey).
  static const lightSurface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.white, AppColors.surfaceMuted],
  );

  /// Deep navy gradient (footer, dark sections without photos).
  static const navySurface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primary, AppColors.primaryDark],
  );

  /// Glass card on dark bands.
  static final darkCardSurface = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.white.withValues(alpha: 0.10),
      AppColors.white.withValues(alpha: 0.04),
    ],
  );

  /// Orange accent bar (card tops, header underline).
  static const accentBar = LinearGradient(
    colors: [AppColors.accent, AppColors.highlight],
  );

  // ---- Shadows ---------------------------------------------------------------
  /// Resting card: barely-there lift that separates it from the page.
  static const cardShadow = [
    BoxShadow(color: Color(0x0F071D3A), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A071D3A), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// Hovered / focused card.
  static const cardShadowRaised = [
    BoxShadow(color: Color(0x1A071D3A), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Hovered primary button: soft navy shadow (no coloured glow).
  static const buttonHoverShadow = [
    BoxShadow(color: Color(0x24071D3A), blurRadius: 10, offset: Offset(0, 3)),
  ];

  /// Menus, dropdowns and floating panels.
  static const menuShadow = [
    BoxShadow(color: Color(0x1F071D3A), blurRadius: 32, offset: Offset(0, 12)),
  ];
}
