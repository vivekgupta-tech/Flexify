import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../core/bootstrap/firebase_bootstrap.dart';
import '../core/di/service_locator.dart';
import '../core/observability/error_reporter.dart';
import '../core/observability/logger.dart';
import '../core/observability/metrics.dart';
import '../core/network/connectivity_monitor.dart';
import '../core/update/app_update_service.dart';
import 'app_theme.dart';

Future<void> bootstrap(Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseBootstrap.registerBackgroundHandler();
  await Firebase.initializeApp();

  Logger.init();
  await ErrorReporter.init();
  await Metrics.init();
  AppTheme.init();
  _configureErrorWidget();
  await setupServiceLocator();

  await sl<ConnectivityMonitor>().init();
  await sl<AppUpdateService>().checkAndPrompt();

  runApp(app);
}

void _configureErrorWidget() {
  ErrorWidget.builder = (FlutterErrorDetails details) {
    bool isDebug = false;
    assert(isDebug = true);

    if (isDebug) {
      return ErrorWidget(details.exception);
    }

    return const Center(
      child: Text(
        'Something went wrong',
        style: TextStyle(color: Colors.grey),
      ),
    );
  };
}
