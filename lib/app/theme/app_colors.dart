import 'package:flutter/painting.dart';

/// Ranjana Group design tokens — the ONLY place colours are defined.
///
/// Palette: Deep Navy, Industrial Blue, Vibrant Orange (+ Amber highlight),
/// White and Light Grey. Orange is an ACCENT, not a dominant background.
///
/// Contrast rules (WCAG 2.1 AA, verified in
/// test/app/theme/app_colors_test.dart):
/// * [accent] (#FF7900) is for fills, icons, borders, highlights and text on
///   navy. It fails as text on white (2.6:1) — use [accentText] there.
/// * Labels on [accent] buttons are [primary] navy (6.4:1), never white.
/// * [highlight] amber is for navy backgrounds only.
abstract final class AppColors {
  // ---- Brand ---------------------------------------------------------------
  /// Primary — Deep Navy: header, footer, dark sections, brand identity.
  static const primary = Color(0xFF071D3A);

  /// Darker navy for the footer base and image overlays.
  static const primaryDark = Color(0xFF04142A);

  /// Lifted navy for borders/dividers/hover on dark sections.
  static const primaryLight = Color(0xFF17325A);

  /// Secondary — Industrial Blue: secondary dark surfaces and accents.
  static const secondary = Color(0xFF123F70);

  /// Accent — Vibrant Orange: CTA fills, icons, indicators, highlights.
  static const accent = Color(0xFFFF7900);

  /// Accent hover (navy label 7.2:1).
  static const accentHover = Color(0xFFFF8C1A);

  /// Accent pressed (navy label 5.4:1).
  static const accentPressed = Color(0xFFE86E00);

  /// Accessible orange for text, links and labels on white / light grey.
  static const accentText = Color(0xFFC2410C);

  /// Amber highlight — numbers and highlights on navy only.
  static const highlight = Color(0xFFF59E0B);

  // ---- Surfaces ------------------------------------------------------------
  static const white = Color(0xFFFFFFFF);

  /// Page background.
  static const background = white;

  /// Cards, inputs, dialogs.
  static const surface = white;

  /// Light Grey — alternating section backgrounds, logo frames.
  static const surfaceMuted = Color(0xFFF2F5F9);

  // ---- Text ----------------------------------------------------------------
  /// Headings and strong text on light backgrounds (Dark Text).
  static const textPrimary = Color(0xFF152B4A);

  /// Body text on light backgrounds (Body Text).
  static const textSecondary = Color(0xFF46566B);

  /// Captions, meta, helper text (≥ 4.9:1 on light grey).
  static const textMuted = Color(0xFF5B6B80);

  /// Supporting text on navy backgrounds (light grey).
  static const onPrimaryMuted = Color(0xFFC3CEDC);

  // ---- Lines ---------------------------------------------------------------
  /// Hairline borders and dividers on light backgrounds.
  static const border = Color(0xFFDCE4ED);

  /// Form-field outlines (≥ 3:1 against white, WCAG 1.4.11).
  static const inputBorder = Color(0xFF7D8DA3);

  /// Image placeholder panel fill.
  static const placeholderFill = Color(0xFF123F70);

  // ---- Status --------------------------------------------------------------
  static const success = Color(0xFF15803D);
  static const warning = Color(0xFFB45309);
  static const error = Color(0xFFB42318);

  /// DEMO / PLACEHOLDER notices (orange-tinted, text 8.5:1).
  static const noticeBg = Color(0xFFFFF1E6);
  static const noticeText = Color(0xFF7C2D12);

  // ---- Shadows -------------------------------------------------------------
  /// Subtle navy-tinted shadow for cards.
  static const shadow = Color(0x14071D3A);

  /// Stronger shadow for raised/hovered cards and the condensed header.
  static const shadowStrong = Color(0x29071D3A);

  // ---- Third-party brand ---------------------------------------------------
  /// Official WhatsApp green — floating WhatsApp button only.
  static const whatsappGreen = Color(0xFF25D366);

  /// Desaturated fill for the disabled (placeholder) WhatsApp button.
  static const whatsappPlaceholder = Color(0xFF7C8792);
}
