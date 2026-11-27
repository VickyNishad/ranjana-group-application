import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/company_info.dart';
import '../../../core/state/site_links_providers.dart';
import '../../../core/utils/contact_links.dart';
import '../data/enquiry_email_sender.dart';
import '../domain/enquiry_request.dart';

/// Submission:
///
/// * When an EmailJS template is configured for the request type (see
///   [enquiryTemplateIdsProvider]), the request is emailed to Ranjana Group
///   through EmailJS. "Sent" is only shown after EmailJS confirms it.
/// * Otherwise the request is handed to the visitor's own email app as a
///   ready-to-send message addressed to [CompanyInfo.enquiryEmail]; the
///   visitor presses Send there.
///
/// Nothing is stored by the website.
sealed class EnquiryFormState {
  const EnquiryFormState();
}

final class EnquiryFormIdle extends EnquiryFormState {
  const EnquiryFormIdle();
}

final class EnquiryFormSubmitting extends EnquiryFormState {
  const EnquiryFormSubmitting();
}

/// EmailJS confirmed the email was accepted.
final class EnquiryFormSent extends EnquiryFormState {
  const EnquiryFormSent(this.request);
  final EnquiryRequest request;
}

/// EmailJS did not accept the email. The form stays filled in for a retry.
final class EnquiryFormSendFailed extends EnquiryFormState {
  const EnquiryFormSendFailed(this.request, {required this.network});
  final EnquiryRequest request;

  /// Connection problem (true) or EmailJS error (false).
  final bool network;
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
    final templateId = ref.read(enquiryTemplateIdsProvider)[request.type];
    debugPrint(
      'Enquiry form: submitted ${request.type.name} -> '
      '${templateId == null ? 'email app (no EmailJS template)' : 'EmailJS'}',
    );
    if (templateId != null) {
      state = await _sendWithEmailJs(request, templateId);
    } else {
      state = await _openEmailApp(request);
    }
  }

  Future<EnquiryFormState> _sendWithEmailJs(
    EnquiryRequest request,
    String templateId,
  ) async {
    try {
      await ref
          .read(enquiryEmailSenderProvider)
          .send(request, templateId: templateId);
      return EnquiryFormSent(request);
    } on EnquirySendException catch (e) {
      return EnquiryFormSendFailed(request, network: e.network);
    } catch (e) {
      debugPrint('Enquiry email: unexpected error (${e.runtimeType})');
      return EnquiryFormSendFailed(request, network: false);
    }
  }

  Future<EnquiryFormState> _openEmailApp(EnquiryRequest request) async {
    final uri = enquiryMailto(request);
    var opened = false;
    if (uri != null) {
      try {
        opened = await ref.read(externalUrlOpenerProvider)(uri.toString());
      } catch (_) {
        opened = false;
      }
    }
    return opened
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
