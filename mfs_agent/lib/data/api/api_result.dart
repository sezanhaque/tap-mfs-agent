/// Result of a repository call.
///
/// `ApiClient` never throws — it returns a GetConnect `Response` carrying
/// either a real HTTP status or one of its synthetic codes (0 = API error with
/// a null body, 1 = transport failure). Repositories translate that into this
/// type so controllers never touch `response.body`, never cast raw JSON, and
/// stay trivially fakeable in tests.
sealed class ApiResult<T> {
  const ApiResult();

  /// Convenience for `switch` avoidance at call sites that only need the value.
  T? get valueOrNull =>
      this is ApiSuccess<T> ? (this as ApiSuccess<T>).data : null;
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;
}

class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  /// 406 (clear wallet) and 409 (clear and restart) already drive their own
  /// UX from `AuthResponseInterceptor`. Showing another error on top of that
  /// double-reports a single failure, so callers stay silent for these.
  bool get isHandledElsewhere => statusCode == 406 || statusCode == 409;
}
