import 'package:dio/dio.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/cubit/app_cubit.dart';
import 'package:personal_ideal_web/core/network/dio_client.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';
import 'package:personal_ideal_web/core/settings/app_settings_repository.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:personal_ideal_web/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:personal_ideal_web/features/auth/domain/repositories/auth_repository.dart';
import 'package:personal_ideal_web/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:personal_ideal_web/features/chat/data/datasources/chat_remote_datasource_impl.dart';
import 'package:personal_ideal_web/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:personal_ideal_web/features/chat/domain/repositories/chat_repository.dart';
import 'package:personal_ideal_web/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Storage
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<AppSettingsRepository>(
    () => AppSettingsRepository(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<SessionCookieService>(
    () => SessionCookieService(),
  );

  // Auth repository first (needed by AuthCubit + Dio force-logout callback)
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: sl<AuthRemoteDataSource>(),
      cookies: sl<SessionCookieService>(),
    ),
  );
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(sl<AuthRepository>()),
  );

  // Network — callbacks resolve AuthCubit lazily to avoid circular init issues
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      cookies: sl<SessionCookieService>(),
      onForceLogout: () => sl<AuthCubit>().forceLogout(),
      onForbidden: AppNavigator.goForbidden,
      onNotFound: AppNavigator.goNotFound,
    ),
  );
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);


  // Chat feature
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(sl<Dio>()),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remote: sl<ChatRemoteDataSource>()),
  );
  sl.registerFactory<ChatCubit>(
    () => ChatCubit(sl<ChatRepository>()),
  );
  // App state
  sl.registerLazySingleton<AppCubit>(
    () => AppCubit(sl<AppSettingsRepository>()),
  );
}
