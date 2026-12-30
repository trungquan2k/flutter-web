import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:personal_ideal_web/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';

void main() {
  setUp(() {
    FlavorConfig.initialize(AppFlavor.dev);
  });

  test('AuthCubit login via repository + Dio fake fallback', () async {
    final cookies = SessionCookieService();
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://unreachable.personalideal.test',
        connectTimeout: const Duration(milliseconds: 200),
        receiveTimeout: const Duration(milliseconds: 200),
      ),
    );
    final remote = AuthRemoteDataSourceImpl(dio);
    final repo = AuthRepositoryImpl(remote: remote, cookies: cookies);
    final cubit = AuthCubit(repo);

    await cubit.login(
      email: AuthCubit.fakeEmail,
      password: AuthCubit.fakePassword,
    );

    expect(cubit.state.isAuthenticated, isTrue);
    expect(cookies.hasSession, isTrue);
    expect(cubit.state.user?.email, AuthCubit.fakeEmail);

    await cubit.logout();
    expect(cubit.state.isAuthenticated, isFalse);
    expect(cookies.hasSession, isFalse);

    await cubit.close();
  });
}
