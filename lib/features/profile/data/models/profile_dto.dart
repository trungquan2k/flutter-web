import 'package:personal_ideal_web/features/profile/domain/entities/profile_entity.dart';

class ProfileDto {
  const ProfileDto({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory ProfileDto.fromJson(Map<String, dynamic> json) {
    return ProfileDto(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
      };

  ProfileEntity toEntity() => ProfileEntity(
        id: id,
        title: title,
      );
}
