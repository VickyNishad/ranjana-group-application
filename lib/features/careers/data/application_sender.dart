import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/emailjs_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/job_application.dart';

/// Why an application could not be sent.
enum SendFailure {
  /// EmailJS IDs missing from the build (developer setup needed).
  notConfigured,

  /// No connection / timeout.
  network,

  /// EmailJS rejected the request (e.g. plan limits, template errors).
  rejected,
}

class SendException implements Exception {
  const SendException(this.reason, [this.detail]);

  final SendFailure reason;

  /// Technical detail for developers (logged, not shown to applicants).
  final String? detail;

  @override
  String toString() => 'SendException($reason, $detail)';
}

/// Sends a [JobApplication] by email. Nothing is stored anywhere.
abstract interface class ApplicationSender {
  /// Completes when the email service confirms the email was accepted;
  /// throws [SendException] otherwise.
  Future<void> send(JobApplication application);
}

/// EmailJS REST API (https://www.emailjs.com/docs/rest-api/send/): one POST
/// per application; success is HTTP 200 with body "OK".
class EmailJsApplicationSender implements ApplicationSender {
  EmailJsApplicationSender(this._dio);

  final Dio _dio;

  @override
  Future<void> send(JobApplication application) async {
    if (!EmailJsConfig.isConfigured) {
      final detail =
          'EmailJS is not configured: missing ${EmailJsConfig.missing.join(', ')}. '
          'See docs/careers-emailjs-setup.md.';
      debugPrint(detail);
      throw SendException(SendFailure.notConfigured, detail);
    }
    try {
      final response = await _dio.post<String>(
        EmailJsConfig.endpoint,
        data: {
          'service_id': EmailJsConfig.serviceId,
          'template_id': EmailJsConfig.templateId,
          'user_id': EmailJsConfig.publicKey,
          'template_params': application.toTemplateParams(),
        },
        options: Options(
          contentType: Headers.jsonContentType,
          responseType: ResponseType.plain,
          // Inspect every status ourselves instead of throwing.
          validateStatus: (_) => true,
          // A 10 MB CV is ~13 MB on the wire: allow slow connections.
          sendTimeout: const Duration(minutes: 3),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      if (response.statusCode == 200) return;
      final detail = 'EmailJS ${response.statusCode}: ${response.data}';
      debugPrint(detail);
      throw SendException(SendFailure.rejected, detail);
    } on DioException catch (e) {
      throw SendException(SendFailure.network, e.message);
    }
  }
}

final applicationSenderProvider = Provider<ApplicationSender>(
  (ref) => EmailJsApplicationSender(ref.watch(dioProvider)),
);
