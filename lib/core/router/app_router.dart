import 'package:flutter/material.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/auth/permission_guard.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';
import 'package:personal_ideal_web/core/router/route_permissions.dart';
import 'package:personal_ideal_web/features/admin/presentation/pages/admin_page.dart';
import 'package:personal_ideal_web/features/auth/presentation/pages/login_page.dart';
import 'package:personal_ideal_web/features/error/presentation/pages/forbidden_page.dart';
import 'package:personal_ideal_web/features/error/presentation/pages/not_found_page.dart';
import 'package:personal_ideal_web/features/home/presentation/pages/home_page.dart';
import 'package:personal_ideal_web/features/settings/presentation/pages/settings_page.dart';
import 'package:personal_ideal_web/features/chat/presentation/pages/chat_page.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppNavigator.home,
    debugLogDiagnostics: true,
    refreshListenable: _AuthRefreshListenable(sl<AuthCubit>()),
    redirect: (context, state) {
      final auth = sl<AuthCubit>().state;
      if (auth.status == AuthStatus.unknown) return null;

      final location = state.matchedLocation;
      final isLogin = location == AppNavigator.login;
      final isPublicError = location == AppNavigator.notFound;
      final isForbidden = location == AppNavigator.forbidden;

      if (!auth.isAuthenticated) {
        if (isLogin || isPublicError) return null;
        return AppNavigator.login;
      }

      if (isLogin) return AppNavigator.home;
      if (isForbidden || isPublicError) return null;

      final required = RoutePermissions.requiredFor(location);
      final permissions = auth.user?.permissions ?? const <String>{};
      if (!PermissionGuard.can(permissions, required)) {
        final code = required?.code;
        if (code == null) return AppNavigator.forbidden;
        return '${AppNavigator.forbidden}?permission=${Uri.encodeQueryComponent(code)}';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppNavigator.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppNavigator.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppNavigator.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppNavigator.admin,
        builder: (context, state) => const AdminPage(),
      ),
      GoRoute(
        path: AppNavigator.chat,
        builder: (context, state) => const ChatPage(),
      ),
      GoRoute(
        path: AppNavigator.forbidden,
        builder: (context, state) => ForbiddenPage(
          missingPermission: state.uri.queryParameters['permission'],
        ),
      ),
      GoRoute(
        path: AppNavigator.notFound,
        builder: (context, state) => const NotFoundPage(),
      ),
      GoRoute(
        path: '/',
        redirect: (context, state) => AppNavigator.home,
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );
}

/// Bridges [AuthCubit] stream → [GoRouter] refresh.
class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(this._auth) {
    _auth.stream.listen((_) => notifyListeners());
  }

  final AuthCubit _auth;
}
