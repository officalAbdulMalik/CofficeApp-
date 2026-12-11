import 'dart:math' as math;

import 'package:dio/dio.dart';

/// Retries idempotent requests with exponential backoff: GETs and anything
/// carrying an `Idempotency-Key` (section 14.8). Others fail at once so an
/// order is never placed twice.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const idempotencyHeader = 'Idempotency-Key';
  static const _attemptKey = 'retry_attempt';

  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;
  final Future<void> Function(Duration) _wait;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries ||
        !_isIdempotent(options) ||
        !_isTransient(err)) {
      return handler.next(err);
    }

    await _wait(baseDelay * math.pow(2, attempt).toInt());
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await dio.fetch<Object?>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool _isIdempotent(RequestOptions options) =>
      options.method.toUpperCase() == 'GET' ||
      options.headers.keys.any(
        (k) => k.toLowerCase() == idempotencyHeader.toLowerCase(),
      );

  static bool _isTransient(DioException err) => switch (err.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.badResponse => const {
      502,
      503,
      504,
    }.contains(err.response?.statusCode),
    _ => false,
  };
}
