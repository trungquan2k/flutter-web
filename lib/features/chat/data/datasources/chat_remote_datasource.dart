import 'package:personal_ideal_web/features/chat/data/models/chat_dto.dart';

abstract class ChatRemoteDataSource {
  Future<ChatDto> fetchChat(String id);

  Future<List<ChatDto>> fetchChatList();
}
