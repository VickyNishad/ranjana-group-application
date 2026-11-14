import '../../../core/constants/countries.dart';
import '../../../core/errors/result.dart';
import 'quick_enquiry.dart';

/// A B2B purchase / quotation enquiry (domestic or international).
class Enquiry {
  const Enquiry({
    required this.contactPerson,
    required this.companyName,
    required this.email,
    required this.country,
    required this.mobile,
    required this.quantity,
    required this.unit,
    required this.deliveryLocation,
    this.productSlug,
    this.productName,
    this.grade,
    this.packaging,
    this.message,
  });

  final String contactPerson;
  final String companyName;
  final String email;
  final Country country;

  /// National number as entered (without the country dialling code).
  final String mobile;

  /// Null when the buyer chose "Other / not listed".
  final String? productSlug;
  final String? productName;
  final String? grade;
  final double quantity;
  final String unit;
  final String? packaging;
  final String deliveryLocation;
  final String? message;

  /// Mobile in international form, e.g. "+91 98765 43210".
  String get internationalMobile => '${country.dialCode} ${mobile.trim()}';
}

/// Outcome of submitting an enquiry.
class EnquirySubmission {
  const EnquirySubmission({required this.delivered, this.reference});

  /// False in demo mode: nothing was sent or stored.
  final bool delivered;

  /// Server-issued reference number (real backend only).
  final String? reference;
}

/// Enquiry submission contract; the mock implementation is replaced by a
/// real backend integration later without UI changes.
abstract interface class EnquiryRepository {
  /// Detailed B2B quotation enquiry (Contact page).
  Future<Result<EnquirySubmission>> submit(Enquiry enquiry);

  /// Short general enquiry (homepage form).
  Future<Result<EnquirySubmission>> submitQuickEnquiry(QuickEnquiry enquiry);
}
