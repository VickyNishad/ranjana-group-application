import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../data/mock_enquiry_repository.dart';
import '../domain/enquiry.dart';

/// Repository binding — swap MockEnquiryRepository for the real backend
/// implementation here when it exists.
final enquiryRepositoryProvider = Provider<EnquiryRepository>(
  (ref) => const MockEnquiryRepository(),
);

sealed class EnquiryState {
  const EnquiryState();
}

final class EnquiryIdle extends EnquiryState {
  const EnquiryIdle();
}

final class EnquirySubmitting extends EnquiryState {
  const EnquirySubmitting();
}

final class EnquirySubmitted extends EnquiryState {
  const EnquirySubmitted(this.enquiry, this.submission);
  final Enquiry enquiry;
  final EnquirySubmission submission;
}

final class EnquiryFailed extends EnquiryState {
  const EnquiryFailed(this.failure);
  final Failure failure;
}

class EnquiryController extends Notifier<EnquiryState> {
  @override
  EnquiryState build() => const EnquiryIdle();

  Future<void> submit(Enquiry enquiry) async {
    if (state is EnquirySubmitting) return; // no double submissions
    state = const EnquirySubmitting();
    final result = await ref.read(enquiryRepositoryProvider).submit(enquiry);
    state = switch (result) {
      Ok(:final value) => EnquirySubmitted(enquiry, value),
      Err(:final failure) => EnquiryFailed(failure),
    };
  }

  void reset() => state = const EnquiryIdle();
}

final enquiryControllerProvider =
    NotifierProvider.autoDispose<EnquiryController, EnquiryState>(
      EnquiryController.new,
    );
