import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/auth/permission_guard.dart';

/// Shows [child] only when the current user has [permission].
/// Optionally render [fallback] (default: empty).
class PermissionGate extends StatelessWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
    this.requireAll = true,
  }) : permissions = null;

  const PermissionGate.any({
    super.key,
    required List<AppPermission> this.permissions,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  })  : permission = null,
        requireAll = false;

  const PermissionGate.all({
    super.key,
    required List<AppPermission> this.permissions,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  })  : permission = null,
        requireAll = true;

  final AppPermission? permission;
  final List<AppPermission>? permissions;
  final Widget child;
  final Widget fallback;
  final bool requireAll;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (prev, next) => prev.user?.permissions != next.user?.permissions,
      builder: (context, state) {
        final userPermissions = state.user?.permissions ?? const <String>{};
        final allowed = permission != null
            ? PermissionGuard.can(userPermissions, permission)
            : requireAll
                ? PermissionGuard.canAll(userPermissions, permissions ?? const [])
                : PermissionGuard.canAny(userPermissions, permissions ?? const []);
        return allowed ? child : fallback;
      },
    );
  }
}
