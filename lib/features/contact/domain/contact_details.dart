import '../../../core/constants/company_info.dart';

/// Company contact channels. Null = not yet supplied (shown as a
/// placeholder and never rendered as a link).
class ContactDetails {
  const ContactDetails({
    this.phone,
    this.whatsapp,
    this.email,
    this.address,
    this.officeHours,
    this.mapsQuery,
    this.gstin,
  });

  factory ContactDetails.fromCompanyInfo() => const ContactDetails(
    phone: CompanyInfo.businessPhone,
    whatsapp: CompanyInfo.whatsappDisplay,
    email: CompanyInfo.enquiryEmail,
    address: CompanyInfo.registeredAddress,
    officeHours: CompanyInfo.officeHours,
    mapsQuery: CompanyInfo.mapsQuery,
    gstin: CompanyInfo.gstin,
  );

  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? address;
  final String? officeHours;
  final String? gstin;

  /// Google Maps search text for the location (usually the address).
  final String? mapsQuery;

  /// Location to show on a map: explicit query, else the address.
  String? get mapLocation => mapsQuery ?? address;
}
