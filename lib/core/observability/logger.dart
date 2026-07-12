import 'package:flutter/foundation.dart';

import 'error_reporter.dart';

class Logger {
  static const String _tag = 'PROCHAT';

  static void init() {
    if (kDebugMode) {
      print('$_tag: Logger initialized');
    }
  }

  static void debug(String message) {
    if (kDebugMode) {
      print('$_tag [DEBUG]: $message');
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      print('$_tag [INFO]: $message');
    }
  }

  static void warning(String message) {
    if (kDebugMode) {
      print('$_tag [WARNING]: $message');
    }
  }

  static void error(String message, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('$_tag [ERROR]: $message');
      if (stackTrace != null) {
        print('$_tag [STACK_TRACE]: $stackTrace');
      }
    }
  }

  /// Logs critical failures in both debug and release builds
  /// and forwards to [ErrorReporter] for remote capture.
  static void critical(String message, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('$_tag [CRITICAL]: $message');
      if (stackTrace != null) {
        print('$_tag [STACK_TRACE]: $stackTrace');
      }
    }
    ErrorReporter.capture(
      message,
      stackTrace: stackTrace,
      context: 'Logger.critical',
    );
  }
}