import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Visual-effect tokens for the cinematic design: glass, gradients,
/// shadows and motion. Colours always come from [AppColors].
///
/// Rules: blur only on small fixed surfaces (header, drawer, hero
/// controls) — never inside scrolling lists; gradients are subtle and
/// always keep text contrast (text sits on the darkest stop).
abstract final class AppEffects {
  // ---- Glass ---------------------------------------------------------------
  /// Backdrop blur sigma for glass surfaces.
  static const double glassBlur = 14;

  /// Navy glass tint (header after scroll, drawer, hero controls).
  static final glassNavy = AppColors.primary.withValues(alpha: 0.78);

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

  /// Glossy orange button fill (navy label ≥ 6:1 on every stop).
  static const glossyOrange = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFF9638), AppColors.accent, AppColors.accentPressed],
    stops: [0, 0.55, 1],
  );

  /// Hovered glossy orange (lighter).
  static const glossyOrangeHover = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFA552), AppColors.accentHover, AppColors.accent],
    stops: [0, 0.55, 1],
  );

  /// Orange accent bar (card tops, header underline).
  static const accentBar = LinearGradient(
    colors: [AppColors.accent, AppColors.highlight],
  );

  // ---- Shadows ---------------------------------------------------------------
  static const cardShadow = [
    BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 6)),
  ];

  static const cardShadowRaised = [
    BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 32,
      offset: Offset(0, 14),
    ),
  ];

  static final ctaShadow = [
    BoxShadow(
      color: AppColors.accent.withValues(alpha: 0.30),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  // ---- Motion ------------------------------------------------------------------
  static const hover = Duration(milliseconds: 220);
  static const reveal = Duration(milliseconds: 600);

  /// One slow hero zoom (Ken Burns) cycle.
  static const heroZoom = Duration(seconds: 14);

  /// Image zoom on hover.
  static const double hoverZoomScale = 1.06;
}
