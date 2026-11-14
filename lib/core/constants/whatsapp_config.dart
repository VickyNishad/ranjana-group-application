import '../utils/contact_links.dart';
import 'company_info.dart';

/// How the floating WhatsApp button is rendered.
enum WhatsAppButtonMode {
  /// A valid number is configured: clickable, opens click-to-chat.
  active,

  /// Preview build without a valid number: visible, disabled, labelled.
  placeholder,

  /// Production build without a valid number: not rendered at all.
  hidden,
}

/// WhatsApp click-to-chat configuration — the single place to edit.
///
/// The number itself lives in [CompanyInfo.whatsappNumber] (shared with the
/// Contact page and footer). PLACEHOLDER — BUSINESS DATA REQUIRED: it is
/// `null` until the verified company number is supplied. No link is ever
/// generated for a missing or invalid number.
abstract final class WhatsAppConfig {
  static const String? number = CompanyInfo.whatsappNumber;

  /// Prefilled chat text.
  static const defaultMessage =
      'Hello Ranjana Group, I would like to enquire about your products.';

  static const tooltip = 'Chat with us on WhatsApp';
  static const placeholderTooltip =
      'WhatsApp number not configured — PLACEHOLDER';

  /// International number as digits only (country code first, no leading
  /// zero, 8–15 digits per E.164), or null if [raw] is not usable.
  /// Accepts common formatting such as `+91 98765 43210`.
  static String? normalise(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (RegExp(r'[^\d\s+()\-.]').hasMatch(trimmed)) return null;
    if (trimmed.indexOf('+') > 0) return null;
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 15) return null;
    if (digits.startsWith('0')) return null; // national format, no country
    if (RegExp(r'^(\d)\1+$').hasMatch(digits)) return null; // 0000…, 9999…
    return digits;
  }

  /// `https://wa.me/<digits>?text=…`, or null without a valid number.
  /// wa.me opens the WhatsApp app on mobile and WhatsApp Web on desktop.
  static Uri? chatUri(String? rawNumber, {String? message = defaultMessage}) {
    final digits = normalise(rawNumber);
    if (digits == null) return null;
    final text = message?.trim();
    return ContactLinks.whatsapp(
      digits,
      text: (text == null || text.isEmpty) ? null : text,
    );
  }

  static WhatsAppButtonMode modeFor(
    String? rawNumber, {
    required bool preview,
  }) {
    if (normalise(rawNumber) != null) return WhatsAppButtonMode.active;
    return preview ? WhatsAppButtonMode.placeholder : WhatsAppButtonMode.hidden;
  }
}
