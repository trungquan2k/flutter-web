import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/auth/permission_guard.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/core/router/app_router.dart';
import 'package:personal_ideal_web/core/router/route_permissions.dart';
import 'package:personal_ideal_web/core/utils/app_logger.dart';

/// Navigation from non-UI layers (Dio interceptors, services, guards).
abstract final class AppNavigator {
  static const login = '/login';
  static const home = '/home';
  static const settings = '/settings';
  static const admin = '/admin';
  static const chat = '/chat';
  static const forbidden = '/forbidden';
  static const notFound = '/not-found';

  static void goLogin() => _go(login);

  static void goHome() => go(home);

  static void goSettings() => go(settings);

  static void goAdmin() => go(admin);

  static void goChat() => go(chat);

  static void goNotFound() => _go(notFound);

  /// Navigate to forbidden page. Optionally pass missing permission code.
  static void goForbidden({String? missingPermission}) {
    if (missingPermission == null || missingPermission.isEmpty) {
      _go(forbidden);
      return;
    }
    _go('$forbidden?permission=${Uri.encodeQueryComponent(missingPermission)}');
  }

  /// Permission-aware navigation.
  ///
  /// Uses [permission] if provided, otherwise [RoutePermissions.requiredFor].
  /// Missing permission → `/forbidden`.
  static void go(
    String location, {
    AppPermission? permission,
  }) {
    final required =
        permission ?? RoutePermissions.requiredFor(location.split('?').first);
    if (!_hasAccess(required)) {
      AppLogger.w(
        '[Navigator] Denied $location — missing ${required?.code}',
      );
      goForbidden(missingPermission: required?.code);
      return;
    }
    _go(location);
  }

  static bool canGo(String location, {AppPermission? permission}) {
    final required =
        permission ?? RoutePermissions.requiredFor(location.split('?').first);
    return _hasAccess(required);
  }

  static bool _hasAccess(AppPermission? required) {
    if (required == null) return true;
    if (!sl.isRegistered<AuthCubit>()) return false;
    final permissions = sl<AuthCubit>().state.user?.permissions ?? const {};
    return PermissionGuard.can(permissions, required);
  }

  static void _go(String location) {
    try {
      final router = AppRouter.router;
      final targetPath = Uri.parse(location).path;
      if (router.state.uri.path == targetPath &&
          router.state.uri.query == Uri.parse(location).query) {
        return;
      }
      router.go(location);
    } catch (error, stackTrace) {
      AppLogger.e('[Navigator] Failed to go $location', error, stackTrace);
    }
  }
}
