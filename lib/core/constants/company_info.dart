/// Single source of truth for company facts.
///
/// RULE: never put unverified information here, except dummy values listed in
/// [CompanyInfo.demoValues] (labelled DEMO DATA, never linked). Every other
/// value that the business has not yet supplied is `null` and the UI renders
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
  ///
  /// DEMO (dummy value, requested as a placeholder): "+91 12345 67890" is
  /// not a valid Indian mobile number (those start with 6-9), so it cannot
  /// reach a real person. Listed in [demoValues]: shown with a DEMO DATA
  /// tag and never turned into a tel: link. Replace with the real number.
  // Nullable on purpose: set back to null to show the placeholder again.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? businessPhone = '+91 12345 67890';

  /// E.164 digits only (no +), used to build a `https://wa.me/` link.
  static const String? whatsappNumber = null;

  /// DEMO (dummy value): example.com is reserved for documentation
  /// (RFC 2606), so no real inbox receives it. Listed in [demoValues].
  /// Replace with the real enquiry address.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const String? enquiryEmail = 'info@example.com';
  static const String? officeHours = null;

  /// Google Maps search query or place URL for the plant/office.
  static const String? mapsQuery = null;

  // Social media profile URLs: see social_links.dart (SocialMediaConfig).

  /// Dummy values currently in use. They are tagged DEMO DATA in the UI and
  /// are never rendered as tel: / mailto: / WhatsApp links. Remove a value
  /// from this set when replacing it with the real one.
  static const Set<String> demoValues = {'+91 12345 67890', 'info@example.com'};

  /// Whether [value] is a dummy placeholder value.
  static bool isDemo(String? value) =>
      value != null && demoValues.contains(value);

  /// Returns [value] or the standard placeholder text.
  static String display(String? value) => value ?? kBusinessDataPlaceholder;
}
