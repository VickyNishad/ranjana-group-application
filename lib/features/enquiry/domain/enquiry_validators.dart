/// Form validation rules for enquiries. Each returns an error message, or
/// null when valid. Messages are written for buyers, not developers.
abstract final class EnquiryValidators {
  static final _email = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
  );

  static String? required(String? value, String field) =>
      (value == null || value.trim().isEmpty) ? 'Please enter $field.' : null;

  static String? email(String? value) {
    final req = required(value, 'your business email');
    if (req != null) return req;
    final v = value!.trim();
    if (v.length > 254 || !_email.hasMatch(v)) {
      return 'Please enter a valid email address, e.g. name@company.com.';
    }
    return null;
  }

  /// National number: digits with optional spaces/hyphens/brackets,
  /// 6–14 digits (E.164 allows at most 15 including the country code).
  static String? mobile(String? value) {
    final req = required(value, 'your mobile number');
    if (req != null) return req;
    final v = value!.trim();
    if (!RegExp(r'^[\d\s\-()]+$').hasMatch(v)) {
      return 'Use digits only (spaces and hyphens are fine).';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6 || digits.length > 14) {
      return 'Please enter a valid mobile number (6–14 digits).';
    }
    return null;
  }

  /// International or national phone number for the quick-enquiry form:
  /// optional leading +, digits with spaces/hyphens/brackets, 7–15 digits
  /// (the E.164 maximum).
  static String? contactNumber(String? value) {
    final req = required(value, 'a contact number');
    if (req != null) return req;
    final v = value!.trim();
    if (!RegExp(r'^\+?[\d\s\-()]+$').hasMatch(v)) {
      return 'Use digits only, optionally starting with + and the country '
          'code (e.g. +91 98765 43210).';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Please enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? quantity(String? value) {
    final req = required(value, 'the required quantity');
    if (req != null) return req;
    final n = parseQuantity(value!);
    if (n == null) return 'Please enter a number, e.g. 500 or 12.5.';
    if (n <= 0) return 'Quantity must be greater than zero.';
    if (n > 1e9) return 'Please check the quantity.';
    return null;
  }

  /// Parses "1,000.5" / "1000" → 1000.5; null if not a number.
  static double? parseQuantity(String value) =>
      double.tryParse(value.trim().replaceAll(',', ''));

  static String? maxLength(String? value, int max, String field) =>
      (value != null && value.length > max)
      ? '$field must be at most $max characters.'
      : null;
}
