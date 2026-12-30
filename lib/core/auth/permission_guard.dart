import 'package:personal_ideal_web/core/auth/app_permission.dart';

/// Pure permission checks — unit-testable without Flutter.
abstract final class PermissionGuard {
  static bool can(
    Iterable<String> userPermissions,
    AppPermission? required,
  ) {
    if (required == null) return true;
    return userPermissions.contains(required.code);
  }

  static bool canAny(
    Iterable<String> userPermissions,
    Iterable<AppPermission> required,
  ) {
    if (required.isEmpty) return true;
    return required.any((p) => userPermissions.contains(p.code));
  }

  static bool canAll(
    Iterable<String> userPermissions,
    Iterable<AppPermission> required,
  ) {
    if (required.isEmpty) return true;
    return required.every((p) => userPermissions.contains(p.code));
  }
}
