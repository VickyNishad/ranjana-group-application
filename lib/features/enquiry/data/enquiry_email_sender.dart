import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/emailjs_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/enquiry_request.dart';

/// Shown in a template when an optional field was left empty, so the
/// email never has blank values.
const notProvided = 'Not provided';

/// EmailJS template variables for [request], as expected by the Ranjana
/// Group templates:
///
/// * both: from_name, company_name, from_email, mobile_number,
///   product_name, message
/// * Request a Quote also: quantity, unit, delivery_location
Map<String, String> enquiryTemplateParams(EnquiryRequest request) {
  String orNotProvided(String? v) {
    final t = v?.trim() ?? '';
    return t.isEmpty ? notProvided : t;
  }

  return {
    'from_name': request.fullName.trim(),
    'company_name': orNotProvided(request.companyName),
    'from_email': request.email.trim(),
    'mobile_number': request.mobile.trim(),
    'product_name': request.product.label,
    'message': orNotProvided(request.message),
    if (request.type == RequestType.quote) ...{
      'quantity': orNotProvided(request.quantity),
      'unit': orNotProvided(request.unit?.label),
      'delivery_location': orNotProvided(request.deliveryLocation),
    },
  };
}

/// EmailJS template for each request type; null = not configured (the form
/// then falls back to opening the visitor's email app).
final enquiryTemplateIdsProvider = Provider<Map<RequestType, String?>>(
  (ref) => {
    RequestType.general: EmailJsConfig.generalEnquiryTemplateId.isEmpty
        ? null
        : EmailJsConfig.generalEnquiryTemplateId,
    RequestType.quote: EmailJsConfig.quoteTemplateId.isEmpty
        ? null
        : EmailJsConfig.quoteTemplateId,
  },
);

/// Thrown when EmailJS did not accept an enquiry.
class EnquirySendException implements Exception {
  const EnquirySendException({required this.network, this.detail});

  /// True for connection problems / timeouts; false when EmailJS answered
  /// with an error.
  final bool network;

  /// Technical detail (status code and EmailJS's message only; never the
  /// visitor's details).
  final String? detail;

  @override
  String toString() => 'EnquirySendException(network: $network, $detail)';
}

/// Sends one enquiry email. Nothing is stored anywhere.
abstract interface class EnquiryEmailSender {
  /// Completes when EmailJS confirms it accepted the email; throws
  /// [EnquirySendException] otherwise.
  Future<void> send(EnquiryRequest request, {required String templateId});
}

/// EmailJS REST API (https://www.emailjs.com/docs/rest-api/send/): success
/// is HTTP 200 with body "OK".
class EmailJsEnquirySender implements EnquiryEmailSender {
  EmailJsEnquirySender(this._dio);

  final Dio _dio;

  @override
  Future<void> send(
    EnquiryRequest request, {
    required String templateId,
  }) async {
    final Response<String> response;
    debugPrint(
      'Enquiry email: sending ${request.type.name} via EmailJS '
      '(service ${EmailJsConfig.serviceId}, template $templateId)',
    );
    try {
      response = await _dio.post<String>(
        EmailJsConfig.endpoint,
        data: {
          'service_id': EmailJsConfig.serviceId,
          'template_id': templateId,
          'user_id': EmailJsConfig.publicKey,
          'template_params': enquiryTemplateParams(request),
        },
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
    } on DioException catch (e) {
      debugPrint('Enquiry email: network error (${e.type.name}: ${e.message})');
      throw EnquirySendException(network: true, detail: e.type.name);
    }
    if (response.statusCode == 200) {
      debugPrint('Enquiry email: sent (EmailJS 200 ${response.data})');
      return;
    }
    final detail = 'EmailJS ${response.statusCode}: ${response.data}';
    debugPrint('Enquiry email rejected: $detail');
    throw EnquirySendException(network: false, detail: detail);
  }
}

final enquiryEmailSenderProvider = Provider<EnquiryEmailSender>(
  (ref) => EmailJsEnquirySender(ref.watch(dioProvider)),
);
