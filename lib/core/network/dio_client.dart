import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failure.dart';

/// API configuration. No backend exists yet — [baseUrl] stays null and no
/// repository in the app performs network calls until it is configured.
abstract final class ApiConfig {
  /// PLACEHOLDER — BUSINESS DATA REQUIRED: backend base URL.
  static const String? baseUrl = null;

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 20);
}

/// Shared Dio instance, injected via Riverpod so it can be overridden in tests.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl ?? '',
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: const {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Maps transport exceptions to domain [Failure]s in one place.
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return NetworkFailure(e.message ?? 'Network unavailable');
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 404) return const NotFoundFailure();
      return ServerFailure('Server error', statusCode: code);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return UnexpectedFailure(e.message ?? 'Unexpected network error');
  }
}
