import 'package:personal_ideal_web/features/chat/domain/entities/chat_entity.dart';

abstract class ChatRepository {
  Future<ChatEntity> getChat(String id);

  Future<List<ChatEntity>> getChatList();
}
