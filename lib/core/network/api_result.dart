/// Sealed result type for API calls.
/// Use [ApiSuccess] for successful responses and [ApiError] for failures.
sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiSuccess<T> extends ApiResult<T> {
  final T data;

  const ApiSuccess(this.data);
}

final class ApiError<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;
  final bool isConnectionError;

  const ApiError({
    required this.message,
    this.statusCode,
    this.isConnectionError = false,
  });

  bool get isServerDown => isConnectionError || statusCode == 503 || statusCode == 500;
  bool get isAuthError => statusCode == 401;
  bool get isClientError => statusCode != null && statusCode! >= 400 && statusCode! < 500 && statusCode != 401;
}
