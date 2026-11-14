import 'failure.dart';

/// User-facing message for any error surfaced to the UI. Technical details
/// are never shown to visitors.
String userMessageFor(Object error) => switch (error) {
  NetworkFailure() =>
    'We could not connect. Please check your internet connection and try again.',
  NotFoundFailure() => 'The requested item could not be found.',
  ServerFailure() =>
    'Our server is having trouble right now. Please try again shortly.',
  ValidationFailure(:final message) => message,
  _ => 'Something went wrong while loading this content. Please try again.',
};
