/// Typed failures returned by repositories. UI maps these to user-facing
/// messages; raw exceptions never reach widgets.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Developer-facing description (not shown verbatim to users).
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Connectivity / timeout / HTTP transport problems.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network request failed']);
}

/// Server responded with an error status.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});
  final int? statusCode;
}

/// Requested entity (e.g. product slug) does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found']);
}

/// Input rejected by domain validation.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
}

/// Anything not otherwise classified.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong']);
}
