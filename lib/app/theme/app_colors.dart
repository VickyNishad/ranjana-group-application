import 'package:flutter/painting.dart';

/// Ranjana Group brand palette — the ONLY place colours are defined.
///
/// Contrast rules (WCAG 2.1 AA, verified in test/app/theme/app_colors_test.dart):
/// * [gold] is a **decorative / CTA-fill** colour. It fails as text on white
///   (≈2.6:1), so never use it for text on light backgrounds — use
///   [goldText] instead. Gold on [navy] passes (≈6.1:1).
/// * Navy-on-gold button labels pass (≈6.1:1).
abstract final class AppColors {
  // ---- Brand ---------------------------------------------------------------
  /// Primary Navy — headers, footer, dark sections, headings.
  static const navy = Color(0xFF10243A);

  /// Deeper navy for footer base and image overlays.
  static const navyDeep = Color(0xFF0A1828);

  /// Lifted navy for hover/borders on dark sections.
  static const navyLight = Color(0xFF1C3652);

  /// Industrial Gold — CTA fills, accent rules, markers. Not for text on light.
  static const gold = Color(0xFFC99A3B);

  /// Gold hover/pressed state.
  static const goldDark = Color(0xFFB0832A);

  /// Accessible bronze-gold for text/links on white and light grey.
  static const goldText = Color(0xFF8A6420);

  static const white = Color(0xFFFFFFFF);

  /// Light Grey — alternating section backgrounds.
  static const lightGrey = Color(0xFFF3F5F7);

  // ---- Third-party brand ------------------------------------------------
  /// Official WhatsApp green — floating WhatsApp button only.
  static const whatsappGreen = Color(0xFF25D366);

  /// Desaturated fill for the disabled (placeholder) WhatsApp button.
  static const whatsappPlaceholder = Color(0xFF7C8792);

  // ---- Neutrals ------------------------------------------------------------
  /// Body text on light backgrounds.
  static const ink = Color(0xFF2B3A4A);

  /// Secondary text on light backgrounds.
  static const inkMuted = Color(0xFF5A6876);

  /// Hairline borders and dividers on light backgrounds.
  static const border = Color(0xFFD9DEE3);

  /// Secondary text on navy backgrounds.
  static const onNavyMuted = Color(0xFFB8C2CC);

  /// Placeholder image panel fill.
  static const placeholderFill = Color(0xFF1A3049);

  // ---- Feedback ------------------------------------------------------------
  static const error = Color(0xFFB3261E);
  static const success = Color(0xFF1E6B3A);

  /// Background for DEMO / PLACEHOLDER notices.
  static const noticeBg = Color(0xFFFFF4DC);
  static const noticeText = Color(0xFF6B4A0E);
}
