import 'failure.dart';

/// Success-or-failure return type for repositories and use cases.
///
/// ```dart
/// switch (await repo.getProduct(slug)) {
///   case Ok(:final value): ...
///   case Err(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  /// Returns the value or throws the failure. Use only where a failure is a
  /// programming error (e.g. inside Riverpod providers that surface errors
  /// through AsyncValue).
  T getOrThrow() => switch (this) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final failure) => Err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
