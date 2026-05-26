import 'result.dart';

/// Base contract for all use cases.
///
/// P = input parameter type.
/// R = value type returned on success.
abstract interface class UseCase<P, R> {
  Future<Result<R>> execute(P params);
}

/// Marker type for use cases that take no parameters.
final class NoParams {
  const NoParams();
  static const instance = NoParams();
}
