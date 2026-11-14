import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/enquiry.dart';
import '../domain/quick_enquiry.dart';
import 'enquiry_controller.dart';

sealed class QuickEnquiryState {
  const QuickEnquiryState();
}

final class QuickEnquiryIdle extends QuickEnquiryState {
  const QuickEnquiryIdle();
}

final class QuickEnquirySubmitting extends QuickEnquiryState {
  const QuickEnquirySubmitting();
}

final class QuickEnquirySent extends QuickEnquiryState {
  const QuickEnquirySent(this.enquiry, this.submission);
  final QuickEnquiry enquiry;
  final EnquirySubmission submission;
}

final class QuickEnquiryFailed extends QuickEnquiryState {
  const QuickEnquiryFailed(this.enquiry, this.failure);

  /// Kept so "Try again" can resend exactly what the user entered.
  final QuickEnquiry enquiry;
  final Failure failure;
}

/// Submits homepage enquiries through the shared [EnquiryRepository]
/// (mock in demo mode). Ignores duplicate submissions while one is in
/// flight.
class QuickEnquiryController extends Notifier<QuickEnquiryState> {
  @override
  QuickEnquiryState build() => const QuickEnquiryIdle();

  bool get isSubmitting => state is QuickEnquirySubmitting;

  Future<void> submit(QuickEnquiry enquiry) async {
    if (isSubmitting) return;
    state = const QuickEnquirySubmitting();
    final result = await ref
        .read(enquiryRepositoryProvider)
        .submitQuickEnquiry(enquiry);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => QuickEnquirySent(enquiry, value),
      Err(:final failure) => QuickEnquiryFailed(enquiry, failure),
    };
  }

  /// Re-sends the enquiry that failed.
  Future<void> retry() async {
    final current = state;
    if (current is QuickEnquiryFailed) await submit(current.enquiry);
  }

  void reset() => state = const QuickEnquiryIdle();
}

final quickEnquiryControllerProvider =
    NotifierProvider.autoDispose<QuickEnquiryController, QuickEnquiryState>(
      QuickEnquiryController.new,
    );
