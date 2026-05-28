/// Result<T> monad — represents the success or failure of an operation.
///
/// Usage:
///   Result<void> r = await useCase.execute(NoParams());
///   r.when(success: (_) => ..., failure: (msg) => ...);
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R when<R>({
    required R Function(T value) success,
    required R Function(String message) failure,
  }) =>
      switch (this) {
        Success<T>(value: final v) => success(v),
        Failure<T>(message: final m) => failure(m),
      };
}

final class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  String toString() => 'Success($value)';
}

final class Failure<T> extends Result<T> {
  final String? _message;

  /// Optional semantic error code. Presentation layer resolves it to a
  /// localized string. `null` for ad-hoc failures created via [Failure].
  final Object? code;

  /// Optional extra detail (network error text, hex error code, etc).
  final String? detail;

  const Failure(String message)
      : _message = message,
        code = null,
        detail = null;

  const Failure.coded(this.code, {this.detail}) : _message = null;

  /// Human-fallback message. Falls back to the code name when only a code
  /// was supplied so logs / tests remain informative.
  String get message => _message ?? code.toString();

  @override
  String toString() => 'Failure($message)';
}

/// Convenience type alias for use cases that return no meaningful value.
typedef VoidResult = Result<void>;

/// Singleton success value with no payload.
const voidSuccess = Success<void>(null);
