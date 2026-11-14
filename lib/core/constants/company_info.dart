/// Single source of truth for company facts.
///
/// RULE: never put unverified information here. Every value that the
/// business has not yet supplied is `null` and the UI renders
/// [kBusinessDataPlaceholder] instead. Because contact values are null,
/// no `tel:`, `mailto:` or WhatsApp links are generated for fake numbers.
library;

/// Shown wherever real business information has not yet been supplied.
const String kBusinessDataPlaceholder = 'PLACEHOLDER — BUSINESS DATA REQUIRED';

/// Label applied to sample catalogue / news content.
const String kDemoDataLabel = 'DEMO DATA';

abstract final class CompanyInfo {
  // ---- Confirmed by brief --------------------------------------------------
  static const String brandName = 'Ranjana Group';

  /// Suggested tagline from the brief — pending final approval.
  static const String tagline = 'Refined Products. Responsible Manufacturing.';

  // ---- PLACEHOLDER — BUSINESS DATA REQUIRED --------------------------------
  static const String? legalEntityName = null;
  static const String? yearEstablished = null;
  static const String? registeredAddress = null;
  static const String? plantAddress = null;
  static const String? gstin = null;
  static const String? cin = null;

  /// E.164 format, e.g. +91XXXXXXXXXX.
  static const String? businessPhone = null;

  /// E.164 digits only (no +), used to build a `https://wa.me/` link.
  static const String? whatsappNumber = null;
  static const String? enquiryEmail = null;
  static const String? officeHours = null;

  /// Google Maps search query or place URL for the plant/office.
  static const String? mapsQuery = null;

  // Social media profile URLs: see social_links.dart (SocialMediaConfig).

  /// Returns [value] or the standard placeholder text.
  static String display(String? value) => value ?? kBusinessDataPlaceholder;
}
