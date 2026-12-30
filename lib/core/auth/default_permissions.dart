import 'package:personal_ideal_web/core/auth/app_permission.dart';

/// Demo/default permission sets until `/auth/me` returns real claims.
abstract final class DefaultPermissions {
  /// Temporary: grant every [AppPermission]. Tighten when backend claims are ready.
  static final Set<String> demoUser = AppPermission.codesOf(AppPermission.values);

  /// Restricted demo set (home + settings only) — switch back later if needed.
  static final Set<String> limitedDemoUser = AppPermission.codesOf(const [
    AppPermission.homeView,
    AppPermission.settingsView,
  ]);
}
