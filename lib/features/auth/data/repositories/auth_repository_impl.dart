import 'package:personal_ideal_web/core/auth/default_permissions.dart';
import 'package:personal_ideal_web/core/auth/session_cookie_service.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:personal_ideal_web/features/auth/data/models/login_request_dto.dart';
import 'package:personal_ideal_web/features/auth/domain/entities/user_entity.dart';
import 'package:personal_ideal_web/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required SessionCookieService cookies,
  })  : _remote = remote,
        _cookies = cookies;

  final AuthRemoteDataSource _remote;
  final SessionCookieService _cookies;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _remote.login(
      LoginRequestDto(email: email, password: password),
    );
    if (response.token.isEmpty) {
      throw const ApiException(message: 'Login succeeded without token');
    }

    _cookies.writeSessionToken(response.token);
    AppLogger.i('[AuthRepo] Session cookie written');

    return AuthSession(
      token: response.token,
      user: response.user.toEntity(),
    );
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final token = _cookies.readSessionToken();
    if (token == null || token.isEmpty) return null;

    try {
      final me = await _remote.me();
      return AuthSession(token: token, user: me.toEntity());
    } catch (_) {
      // Offline / no /auth/me yet — restore user from fake token shape.
      final user = _userFromToken(token);
      AppLogger.i('[AuthRepo] Restored local session for ${user.email}');
      return AuthSession(token: token, user: user);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } finally {
      await clearLocalSession();
    }
  }

  @override
  Future<void> clearLocalSession() async {
    _cookies.clearSessionToken();
    AppLogger.i('[AuthRepo] Local session cookie cleared');
  }

  UserEntity _userFromToken(String token) {
    final parts = token.split('.');
    final email = parts.length >= 2 ? parts[1] : 'user@personalideal.dev';
    return UserEntity(
      id: email,
      email: email,
      displayName: email.split('@').first,
      permissions: DefaultPermissions.demoUser,
    );
  }
}
