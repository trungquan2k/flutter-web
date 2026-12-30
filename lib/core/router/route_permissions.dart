import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

/// Maps route path → required permission (`null` = no permission check).
abstract final class RoutePermissions {
  static final Map<String, AppPermission?> requiredByPath = {
    AppNavigator.login: null,
    AppNavigator.home: AppPermission.homeView,
    AppNavigator.settings: AppPermission.settingsView,
    AppNavigator.admin: AppPermission.adminAccess,
    AppNavigator.chat: AppPermission.chatView,
    AppNavigator.forbidden: null,
    AppNavigator.notFound: null,
  };

  static AppPermission? requiredFor(String location) {
    final path = location.split('?').first;
    if (requiredByPath.containsKey(path)) {
      return requiredByPath[path];
    }
    // Nested paths: use longest matching prefix key.
    String? best;
    for (final key in requiredByPath.keys) {
      if (key == '/' ) continue;
      if (path == key || path.startsWith('$key/')) {
        if (best == null || key.length > best.length) best = key;
      }
    }
    return best == null ? null : requiredByPath[best];
  }
}
