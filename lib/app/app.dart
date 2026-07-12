import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/service_locator.dart';
import '../core/theme/theme_bloc.dart';
import '../core/theme/theme_state.dart';
import 'app_router.dart';
import 'app_theme.dart';

class FlexifyApp extends StatelessWidget {
  const FlexifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<ThemeBloc>(),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: 'Flexify',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: state.mode,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
