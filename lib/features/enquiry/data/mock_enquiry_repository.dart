import '../../../core/errors/result.dart';
import '../domain/enquiry.dart';
import '../domain/quick_enquiry.dart';

/// DEMO MODE enquiry "submission".
///
/// No backend exists yet, so this does NOT send, email or store anything.
/// It reports `delivered: false`, and the UI tells the visitor plainly that
/// their enquiry was not sent. Replace with a real implementation (e.g. a
/// Dio-based API repository) once the enquiry backend is available.
class MockEnquiryRepository implements EnquiryRepository {
  const MockEnquiryRepository();

  @override
  Future<Result<EnquirySubmission>> submit(Enquiry enquiry) async =>
      const Ok(EnquirySubmission(delivered: false));

  @override
  Future<Result<EnquirySubmission>> submitQuickEnquiry(
    QuickEnquiry enquiry,
  ) async => const Ok(EnquirySubmission(delivered: false));
}
