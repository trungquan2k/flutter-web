import 'package:equatable/equatable.dart';
import 'package:personal_ideal_web/core/auth/app_permission.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    this.permissions = const {},
  });

  final String id;
  final String email;
  final String displayName;
  final Set<String> permissions;

  bool hasPermission(AppPermission permission) =>
      permissions.contains(permission.code);

  @override
  List<Object?> get props => [id, email, displayName, permissions];
}
