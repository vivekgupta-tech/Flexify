import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../observability/error_reporter.dart';
import '../../observability/logger.dart';

/// Normalises Dio errors into a consistent [ApiException] and forwards
/// unexpected failures to [ErrorReporter].
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Cancelled requests (e.g. after a force-logout) are silently dropped —
    // no logging, no user-facing error, no ErrorReporter capture.
    if (err.type == DioExceptionType.cancel) {
      handler.next(err);
      return;
    }

    final status  = err.response?.statusCode;
    final path    = err.requestOptions.path;
    final message = _message(err);

    Logger.error('API error [$status] $path — $message');

    // Only capture unexpected server errors (5xx) and connectivity failures
    if (status == null || status >= 500) {
      ErrorReporter.capture(
        err,
        stackTrace: err.stackTrace,
        context:    'ErrorInterceptor $path',
        extras:     {'status': status, 'message': message},
      );
    }

    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response:       err.response,
        type:           err.type,
        error:          ApiException(status: status, message: message),
      ),
    );
  }

  static String _message(DioException err) {


    debugPrint('=== ERROR INTERCEPTOR ===');
    debugPrint('response.data type: ${err.response?.data.runtimeType}');
    debugPrint('response.data value: ${err.response?.data}');
    debugPrint('=========================');
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return 'Request timed out. Please check your connection.';
    }
    if (err.type == DioExceptionType.connectionError) {
      return 'No internet connection.';
    }
    if (err.type == DioExceptionType.sendTimeout) {
      return 'Upload timed out. Please try again.';
    }

    //  Read nested 'error.message' first (your API shape),
    // then fall back to top-level 'message' for other endpoints.
    final data = err.response?.data;
    final serverMessage = data is Map
        ? (data['error'] is Map
        ? data['error']['message']?.toString()
        : data['message']?.toString())
        : null;

    if (serverMessage != null && serverMessage.isNotEmpty) return serverMessage;

    return switch (err.response?.statusCode) {
      400 => 'Invalid request. Please check your input.',
      401 => 'Your session has expired. Please log in again.',
      403 => 'You don\'t have permission to perform this action.',
      404 => 'The requested resource was not found.',
      409 => 'A conflict occurred. Please refresh and try again.',
      422 => 'The server could not process your request.',
      429 => 'Too many requests. Please slow down and try again.',
      500 => 'Server error. Please try again later.',
      502 || 503 || 504 => 'Service temporarily unavailable. Please try again.',
      _   => 'Something went wrong. Please try again.',
    };
  }
}

/// Typed exception surfaced from [ErrorInterceptor].
/// Catch this in repositories — not raw [DioException].
class ApiException implements Exception {
  final int?   status;
  final String message;

  const ApiException({this.status, required this.message});

  bool get isUnauthorized  => status == 401;
  bool get isForbidden     => status == 403;
  bool get isNotFound      => status == 404;
  bool get isServerError   => status != null && status! >= 500;
  bool get isNetworkError  => status == null;

  @override
  String toString() => 'ApiException($status): $message';
}