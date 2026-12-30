import 'package:personal_ideal_web/features/auth/domain/entities/user_entity.dart';

class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final UserEntity user;
}

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  /// Returns null when no local session cookie exists.
  Future<AuthSession?> restoreSession();

  Future<void> logout();

  /// Clear cookie/session locally without calling remote logout
  /// (used when API returns 401 on a protected endpoint).
  Future<void> clearLocalSession();
}
