/// Single source of truth for company facts.
///
/// RULE: never put unverified information here, except dummy values listed in
/// [CompanyInfo.demoValues] (labelled DEMO DATA, never linked). Every other
/// value that the business has not yet supplied is `null` and the UI renders
/// [kBusinessDataPlaceholder] instead. Because contact values are null,
/// no `tel:`, `mailto:` or WhatsApp links are generated for fake numbers.
// Fields stay nullable so any value can be set back to null (placeholder).
// ignore_for_file: unnecessary_nullable_for_final_variable_declarations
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

  // ---- Supplied by Ranjana Group (use verbatim) ----------------------------
  static const String? legalEntityName =
      'Ranjana Group of Industries Pvt. Ltd.';

  /// Recognition line shown with the legal name.
  static const String recognition = '(A National Award Winner Industries)';

  static const String? yearEstablished = '2020';

  /// Postal address (plant at MIDC Butibori), one line per row for display.
  static const String? registeredAddress =
      'Plot No. B-95 & B-96, MIDC - Butibori,\n'
      'Village - Tembhari, Taluka - Hingana,\n'
      'Dist - Nagpur - 441122, Maharashtra';
  static const String? plantAddress = registeredAddress;
  static const String? gstin = '27AAKCR0736P1ZT';

  // ---- PLACEHOLDER — BUSINESS DATA REQUIRED --------------------------------
  static const String? cin = null;

  // ---- Contact details supplied by Ranjana Group (Nov 2026) ---------------
  /// Business phone (shown as a tap-to-call link).
  static const String? businessPhone = '+91 87968 79876';

  /// WhatsApp number, E.164 digits only (no +), for `https://wa.me/` links.
  static const String? whatsappNumber = '917897789731';

  /// The same WhatsApp number formatted for display.
  static const String? whatsappDisplay = '+91 78977 89731';

  /// Enquiry email (shown as a mailto: link).
  static const String? enquiryEmail = 'info@rgoipl.com';
  static const String? officeHours = null;

  /// Google Maps search query or place URL for the plant/office.
  static const String? mapsQuery =
      'Plot No. B-95 & B-96, MIDC Butibori, Tembhari, Hingana, Nagpur 441122, '
      'Maharashtra';

  // Social media profile URLs: see social_links.dart (SocialMediaConfig).

  /// Dummy values currently in use. They are tagged DEMO DATA in the UI and
  /// are never rendered as tel: / mailto: / WhatsApp links. Remove a value
  /// from this set when replacing it with the real one.
  static const Set<String> demoValues = {};

  /// Whether [value] is a dummy placeholder value.
  static bool isDemo(String? value) =>
      value != null && demoValues.contains(value);

  /// Returns [value] or the standard placeholder text.
  static String display(String? value) => value ?? kBusinessDataPlaceholder;
}
