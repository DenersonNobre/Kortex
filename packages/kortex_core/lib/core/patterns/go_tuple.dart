import 'result.dart';

/// Go-style `(value, failure)` tuple for pure `domain/` functions.
///
/// Convention: success = `(value, null)`; failure = `(null, failure)`.
/// Keep boundary contracts (ports, commands, queries) as [IResult] for
/// exhaustive `switch`, combinators, and telemetry.
typedef Go<T, E> = (T?, E?);

/// Bridge from boundary [IResult] to pure-domain [Go] tuple.
extension GoResultX<T, F> on IResult<T, F> {
  /// Converts [Success] to `(value, null)` and [Failure] to `(null, failure)`.
  Go<T, F> toGo() => fold(
    onSuccess: (value) => (value, null),
    onFailure: (failure) => (null, failure),
  );
}
