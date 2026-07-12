import 'package:dio/dio.dart';

import '../../observability/logger.dart';

/// Retries requests on transient failures (timeouts, connection errors, 5xx)
/// with exponential backoff. Does NOT retry 4xx or cancelled requests.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {this.maxRetries = 3});

  final Dio _dio;
  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra['_retryCount'] as int?) ?? 0;

    if (attempt >= maxRetries || !_isRetryable(err)) {
      handler.next(err);
      return;
    }

    final delayMs = 500 * (1 << attempt); // 500ms → 1s → 2s
    Logger.warning(
      'RetryInterceptor: attempt ${attempt + 1}/$maxRetries '
      'after ${delayMs}ms — ${err.type} ${err.requestOptions.path}',
    );

    await Future<void>.delayed(Duration(milliseconds: delayMs));

    err.requestOptions.extra['_retryCount'] = attempt + 1;

    try {
      final response = await _dio.fetch<dynamic>(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  static bool _isRetryable(DioException err) {
    if (err.type == DioExceptionType.cancel) return false;
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    final status = err.response?.statusCode;
    return status != null && status >= 500;
  }
}