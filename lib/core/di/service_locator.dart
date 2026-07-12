import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../app/app_router.dart';
import '../api/api_client.dart';
import '../api/user_agent_builder.dart';
import '../auth/auth_service.dart';
import '../auth/current_user_cubit.dart';
import '../auth/session_manager.dart';
import '../navigation/navigation_service.dart';
import '../network/connectivity_monitor.dart';
import '../permissions/permission_manager.dart';
import '../push/push_token_api.dart';
import '../storage/secure_store.dart';
import '../theme/theme_bloc.dart';
import '../update/app_update_service.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // ── Update ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AppUpdateService>(() => AppUpdateService());

  // ── Storage ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SecureStore>(() => SecureStore());

  // ── Theme ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ThemeBloc>(
    () => ThemeBloc(sl()),
    dispose: (c) => c.close(),
  );

  // ── Auth ───────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SessionManager>(() => SessionManager(sl()));
  sl.registerLazySingleton<AuthService>(
    () => AuthService(sl()),
    dispose: (s) => s.dispose(),
  );
  sl.registerLazySingleton<CurrentUserCubit>(
    () => CurrentUserCubit(sl<SessionManager>()),
    dispose: (c) => c.close(),
  );

  // ── API ────────────────────────────────────────────────────────────────────
  final userAgent = await UserAgentBuilder.build();
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(sl(), userAgent: userAgent),
  );

  // ── Navigation ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NavigationService>(
    () => NavigationService(AppRouter.instance),
  );

  // ── Push ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PushTokenApi>(() => PushTokenApi(sl<ApiClient>()));

  // ── Permissions ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<PermissionManager>(() => PermissionManager());

  // ── Connectivity ───────────────────────────────────────────────────────────
  sl.registerLazySingleton<ConnectivityMonitor>(() => ConnectivityMonitor());
}
