import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/app.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/bloc/app_bloc_observer.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';

Future<void> bootstrap(AppFlavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlavorConfig.initialize(flavor);
  AppLogger.i(
    '[Bootstrap] Starting ${FlavorConfig.instance.appName} '
    '(${FlavorConfig.instance.name}) -> ${FlavorConfig.instance.apiBaseUrl}',
  );

  Bloc.observer = AppBlocObserver();

  await configureDependencies();
  await sl<AuthCubit>().restoreSession();

  runApp(const PersonalIdealApp());
}
