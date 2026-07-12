import 'package:dio/dio.dart';

import '../auth/auth_service.dart';
import '../config/app_constants.dart';
import '../config/env.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'package:http_parser/http_parser.dart';

/// Central HTTP client. All feature-level API classes receive this via DI.
class ApiClient {
  ApiClient(AuthService auth, {required String userAgent})
      : _auth = auth,
        _dio  = _build(auth, userAgent);

  final AuthService _auth;
  final Dio         _dio;

  Dio get dio => _dio;

  /// Returns [Options] pre-populated with the current Bearer token.
  Future<Options> authHeaders() async {
    final token = await _auth.accessToken;
    if (token == null || token.isEmpty) {
      
      return Options(headers: {});
    }
    return Options(
      headers: {
        AppConstants.authHeader: '${AppConstants.bearerPrefix}$token',
      },
    );
  }

  // ── CRUD helpers ───────────────────────────────────────────────────────────

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParams,
    Options? options,
    CancelToken? cancelToken,
    void Function(int count, int total)? onReceiveProgress,
  }) =>
      _dio.get<T>(
        path,
        queryParameters:    queryParams,
        options:            options,
        cancelToken:        cancelToken,
        onReceiveProgress:  onReceiveProgress,
      );

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParams,
    Options? options,
    CancelToken? cancelToken,
    void Function(int count, int total)? onSendProgress,
    void Function(int count, int total)? onReceiveProgress,
  }) =>
      _dio.post<T>(
        path,
        data:               data,
        queryParameters:    queryParams,
        options:            options,
        cancelToken:        cancelToken,
        onSendProgress:     onSendProgress,
        onReceiveProgress:  onReceiveProgress,
      );

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
    void Function(int count, int total)? onSendProgress,
    void Function(int count, int total)? onReceiveProgress,
  }) =>
      _dio.put<T>(
        path,
        data:               data,
        options:            options,
        cancelToken:        cancelToken,
        onSendProgress:     onSendProgress,
        onReceiveProgress:  onReceiveProgress,
      );

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
    void Function(int count, int total)? onSendProgress,
    void Function(int count, int total)? onReceiveProgress,
  }) =>
      _dio.patch<T>(
        path,
        data:               data,
        options:            options,
        cancelToken:        cancelToken,
        onSendProgress:     onSendProgress,
        onReceiveProgress:  onReceiveProgress,
      );

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
    CancelToken? cancelToken,
  }) =>
      _dio.delete<T>(
        path,
        data:        data,
        options:     options,
        cancelToken: cancelToken,
      );

  static Dio _build(AuthService auth, String userAgent) {
    final dio = Dio(
      BaseOptions(
        baseUrl:        Env.apiBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        sendTimeout:    AppConstants.sendTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          AppConstants.acceptHeader:    AppConstants.contentTypeJson,
          AppConstants.userAgentHeader: userAgent,
        },
      ),
    );

    dio.interceptors.addAll([
      LoggingInterceptor(),
      AuthInterceptor(auth),
      ErrorInterceptor(),
      RetryInterceptor(dio),
    ]);

    return dio;
  }

  // api_client.dart
// In api_client.dart — replace the postMultipart method

  Future<Response<T>> postMultipart<T>(
      String path, {
        required String filePath,
        required String fileName,
        required String mimeType,
        Options? options,
        void Function(int count, int total)? onSendProgress,
      }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        filePath,
        filename: fileName,
        contentType: MediaType.parse(mimeType), // MediaType from dio/dio.dart — already imported
      ),
    });

    return _dio.post<T>(
      path,
      data: formData,
      options: options,
      onSendProgress: onSendProgress,
    );
  }
}
