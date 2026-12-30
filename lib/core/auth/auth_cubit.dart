import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/auth/permission_guard.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';
import 'package:personal_ideal_web/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:personal_ideal_web/features/auth/domain/entities/user_entity.dart';
import 'package:personal_ideal_web/features/auth/domain/repositories/auth_repository.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.email,
    required this.displayName,
    this.permissions = const {},
  });

  factory AuthUser.fromEntity(UserEntity user) => AuthUser(
        email: user.email,
        displayName: user.displayName,
        permissions: user.permissions,
      );

  final String email;
  final String displayName;
  final Set<String> permissions;

  bool hasPermission(AppPermission permission) =>
      PermissionGuard.can(permissions, permission);

  @override
  List<Object?> get props => [email, displayName, permissions];
}

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.sessionToken,
    this.errorMessage,
    this.isSubmitting = false,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? sessionToken;
  final String? errorMessage;
  final bool isSubmitting;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  bool hasPermission(AppPermission permission) =>
      user?.hasPermission(permission) ?? false;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? sessionToken,
    String? errorMessage,
    bool clearError = false,
    bool clearUser = false,
    bool clearToken = false,
    bool? isSubmitting,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      sessionToken: clearToken ? null : (sessionToken ?? this.sessionToken),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        sessionToken,
        errorMessage,
        isSubmitting,
      ];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._authRepository) : super(const AuthState());

  final AuthRepository _authRepository;

  /// Demo credentials (same as [AuthRemoteDataSourceImpl] fake fallback).
  static const fakeEmail = AuthRemoteDataSourceImpl.fakeEmail;
  static const fakePassword = AuthRemoteDataSourceImpl.fakePassword;

  Future<void> restoreSession() async {
    final session = await _authRepository.restoreSession();
    if (session == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
      return;
    }

    AppLogger.i('[Auth] Restored session for ${session.user.email}');
    emit(
      AuthState(
        status: AuthStatus.authenticated,
        user: AuthUser.fromEntity(session.user),
        sessionToken: session.token,
      ),
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));

    try {
      final session = await _authRepository.login(
        email: email,
        password: password,
      );
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          user: AuthUser.fromEntity(session.user),
          sessionToken: session.token,
          isSubmitting: false,
        ),
      );
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          status: AuthStatus.unauthenticated,
          errorMessage: error.message,
          clearUser: true,
          clearToken: true,
        ),
      );
    } catch (error, stackTrace) {
      AppLogger.e('[Auth] login failed', error, stackTrace);
      emit(
        state.copyWith(
          isSubmitting: false,
          status: AuthStatus.unauthenticated,
          errorMessage: 'Login failed. Please try again.',
          clearUser: true,
          clearToken: true,
        ),
      );
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Session expired / 401 on protected API — clear local state only.
  Future<void> forceLogout() async {
    if (state.status == AuthStatus.unauthenticated &&
        state.sessionToken == null) {
      return;
    }
    await _authRepository.clearLocalSession();
    emit(const AuthState(status: AuthStatus.unauthenticated));
    AppLogger.w('[Auth] Force logout (session expired)');
  }
}
