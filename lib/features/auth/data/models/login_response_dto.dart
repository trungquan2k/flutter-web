import 'package:personal_ideal_web/features/auth/domain/entities/user_entity.dart';

class LoginResponseDto {
  const LoginResponseDto({
    required this.token,
    required this.user,
  });

  final String token;
  final UserDto user;

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return LoginResponseDto(
      token: (json['token'] ?? json['accessToken'] ?? '').toString(),
      user: UserDto.fromJson(
        userJson is Map<String, dynamic>
            ? userJson
            : <String, dynamic>{
                'email': json['email'],
                'displayName': json['displayName'] ?? json['name'],
                'permissions': json['permissions'],
              },
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': user.toJson(),
      };
}

class UserDto {
  const UserDto({
    required this.id,
    required this.email,
    required this.displayName,
    this.permissions = const {},
  });

  final String id;
  final String email;
  final String displayName;
  final Set<String> permissions;

  factory UserDto.fromJson(Map<String, dynamic> json) {
    final email = (json['email'] ?? '').toString();
    return UserDto(
      id: (json['id'] ?? email).toString(),
      email: email,
      displayName: (json['displayName'] ??
              json['name'] ??
              email.split('@').first)
          .toString(),
      permissions: _parsePermissions(json['permissions']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'permissions': permissions.toList(),
      };

  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        displayName: displayName,
        permissions: permissions,
      );

  static Set<String> _parsePermissions(Object? raw) {
    if (raw is! List) return {};
    return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toSet();
  }
}
