import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs every HTTP request/response in debug builds only.
/// Silent in release to avoid leaking sensitive data.
class LoggingInterceptor extends Interceptor {
  // Truncate response bodies longer than this to keep the console readable.
  static const _maxBodyChars = 2000;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      options.extra['_reqTime'] = DateTime.now().millisecondsSinceEpoch;

      final lines = <String>[
        '▶  ${options.method.padRight(6)} ${options.path}',
        'URL     : ${options.uri}',
      ];

      if (options.queryParameters.isNotEmpty) {
        lines.add('Query   : ${_encode(options.queryParameters)}');
      }

      if (options.headers.isNotEmpty) {
        final safe = Map<String, dynamic>.from(options.headers)
          ..remove('Authorization'); // never log tokens
        if (safe.isNotEmpty) lines.add('Headers : ${_encode(safe)}');
      }

      if (options.data != null) {
        lines.add('Body    :');
        lines.addAll(_prettyLines(options.data));
      }

      _box(lines);
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final ms    = _elapsed(response.requestOptions);
      final code  = response.statusCode ?? 0;
      final tick  = code >= 200 && code < 300 ? '✓' : '△';

      final lines = <String>[
        '$tick  $code  ${response.requestOptions.path}  [${ms}ms]',
        'Body    :',
        ..._prettyLines(response.data),
      ];

      _box(lines);
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final ms   = _elapsed(err.requestOptions);
      final code = err.response?.statusCode ?? 0;

      final lines = <String>[
        '✕  ${code > 0 ? code : err.type.name}  ${err.requestOptions.path}  [${ms}ms]',
        'Message : ${err.message ?? '-'}',
      ];

      if (err.response?.data != null) {
        lines.add('Body    :');
        lines.addAll(_prettyLines(err.response!.data));
      }

      _box(lines);
    }
    handler.next(err);
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  int _elapsed(RequestOptions options) {
    final start = options.extra['_reqTime'] as int?;
    if (start == null) return 0;
    return DateTime.now().millisecondsSinceEpoch - start;
  }

  String _encode(dynamic value) {
    try {
      return const JsonEncoder().convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  List<String> _prettyLines(dynamic data) {
    String text;
    try {
      text = const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      text = data.toString();
    }

    if (text.length > _maxBodyChars) {
      text = '${text.substring(0, _maxBodyChars)}\n  … [truncated]';
    }

    return text.split('\n');
  }

  void _box(List<String> lines) {
    final separator = '─' * 56;
    final buffer = StringBuffer();
    buffer.writeln('┌$separator');
    for (final l in lines) {
      buffer.writeln('│ $l');
    }
    buffer.write('└$separator');
    // ignore: avoid_print
    print(buffer);
  }
}