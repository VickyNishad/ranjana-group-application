import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/company_info.dart';
import '../../../core/state/site_links_providers.dart';
import '../../../core/utils/contact_links.dart';
import '../domain/enquiry_request.dart';

/// Submission: there is no enquiry backend. A request is handed to the
/// visitor's own email app as a ready-to-send message addressed to
/// [CompanyInfo.enquiryEmail]; the visitor presses Send. Nothing is sent or
/// stored by the website itself, and the UI says so honestly.
sealed class EnquiryFormState {
  const EnquiryFormState();
}

final class EnquiryFormIdle extends EnquiryFormState {
  const EnquiryFormIdle();
}

final class EnquiryFormSubmitting extends EnquiryFormState {
  const EnquiryFormSubmitting();
}

/// The email app was asked to open with the message ready to send.
final class EnquiryFormEmailOpened extends EnquiryFormState {
  const EnquiryFormEmailOpened(this.request);
  final EnquiryRequest request;
}

/// The email app could not be opened (or no enquiry email is configured).
final class EnquiryFormFailed extends EnquiryFormState {
  const EnquiryFormFailed(this.request);
  final EnquiryRequest request;
}

/// The `mailto:` link for [request] (null if no enquiry email is set).
Uri? enquiryMailto(EnquiryRequest request) {
  const to = CompanyInfo.enquiryEmail;
  if (to == null || CompanyInfo.isDemo(to)) return null;
  return ContactLinks.mailto(
    to,
    subject: request.subject,
    body: request.emailBody,
  );
}

class EnquiryFormController extends Notifier<EnquiryFormState> {
  @override
  EnquiryFormState build() => const EnquiryFormIdle();

  Future<void> submit(EnquiryRequest request) async {
    if (state is EnquiryFormSubmitting) return; // no double submissions
    state = const EnquiryFormSubmitting();
    final uri = enquiryMailto(request);
    var opened = false;
    if (uri != null) {
      try {
        opened = await ref.read(externalUrlOpenerProvider)(uri.toString());
      } catch (_) {
        opened = false;
      }
    }
    state = opened
        ? EnquiryFormEmailOpened(request)
        : EnquiryFormFailed(request);
  }

  void reset() => state = const EnquiryFormIdle();
}

/// One controller per form instance (dialog or inline), keyed by an id so
/// two forms on screen never share state.
final enquiryFormControllerProvider = NotifierProvider.autoDispose
    .family<EnquiryFormController, EnquiryFormState, String>(
      (_) => EnquiryFormController(),
    );
