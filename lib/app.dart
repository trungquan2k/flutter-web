import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/core/cubit/app_cubit.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/core/router/app_router.dart';
import 'package:personal_ideal_web/core/theme/app_theme.dart';

class PersonalIdealApp extends StatelessWidget {
  const PersonalIdealApp({super.key});

  @override
  Widget build(BuildContext context) {
    final flavorConfig = FlavorConfig.instance;

    return MultiBlocProvider(
      providers: [
        BlocProvider<AppCubit>.value(value: sl<AppCubit>()),
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
      ],
      child: BlocBuilder<AppCubit, AppState>(
        builder: (context, appState) {
          return MaterialApp.router(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            routerConfig: AppRouter.router,
            builder: (context, child) {
              Widget content = child ?? const SizedBox.shrink();
              if (flavorConfig.showFlavorBanner) {
                content = Banner(
                  message: flavorConfig.name,
                  location: BannerLocation.topEnd,
                  color: flavorConfig.bannerColor,
                  child: content,
                );
              }
              return content;
            },
          );
        },
      ),
    );
  }
}
