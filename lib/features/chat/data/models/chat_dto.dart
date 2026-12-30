import 'package:personal_ideal_web/features/chat/domain/entities/chat_entity.dart';

class ChatDto {
  const ChatDto({
    required this.id,
    required this.title,
  });

  final String id;
  final String title;

  factory ChatDto.fromJson(Map<String, dynamic> json) {
    return ChatDto(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
      };

  ChatEntity toEntity() => ChatEntity(
        id: id,
        title: title,
      );
}
