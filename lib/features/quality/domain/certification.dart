/// A VERIFIED certification held by Ranjana Group.
///
/// Only add entries backed by a genuine certificate document; every field
/// should be copied from that document.
class Certification {
  const Certification({
    required this.name,
    required this.issuingBody,
    this.certificateNumber,
    this.scope,
    this.validUntil,
    this.documentUrl,
  });

  /// e.g. the standard or licence name, exactly as on the certificate.
  final String name;
  final String issuingBody;
  final String? certificateNumber;
  final String? scope;

  /// Expiry date as printed on the certificate (display string).
  final String? validUntil;

  /// Link to the certificate PDF, if it may be published.
  final String? documentUrl;
}
