import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/auth/permission_guard.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';
import 'package:personal_ideal_web/core/router/route_permissions.dart';

void main() {
  group('PermissionGuard', () {
    const userPerms = {'home.view', 'settings.view'};

    test('can / canAny / canAll', () {
      expect(PermissionGuard.can(userPerms, null), isTrue);
      expect(PermissionGuard.can(userPerms, AppPermission.homeView), isTrue);
      expect(PermissionGuard.can(userPerms, AppPermission.adminAccess), isFalse);

      expect(
        PermissionGuard.canAny(userPerms, [
          AppPermission.adminAccess,
          AppPermission.settingsView,
        ]),
        isTrue,
      );
      expect(
        PermissionGuard.canAll(userPerms, [
          AppPermission.homeView,
          AppPermission.adminAccess,
        ]),
        isFalse,
      );
    });
  });

  group('RoutePermissions', () {
    test('admin requires admin.access', () {
      expect(
        RoutePermissions.requiredFor(AppNavigator.admin),
        AppPermission.adminAccess,
      );
      expect(
        RoutePermissions.requiredFor(AppNavigator.home),
        AppPermission.homeView,
      );
      expect(RoutePermissions.requiredFor(AppNavigator.login), isNull);
    });
  });
}
