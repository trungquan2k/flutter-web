import 'package:personal_ideal_web/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:personal_ideal_web/features/chat/domain/entities/chat_entity.dart';
import 'package:personal_ideal_web/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required ChatRemoteDataSource remote,
  }) : _remote = remote;

  final ChatRemoteDataSource _remote;

  @override
  Future<ChatEntity> getChat(String id) async {
    final dto = await _remote.fetchChat(id);
    return dto.toEntity();
  }

  @override
  Future<List<ChatEntity>> getChatList() async {
    final list = await _remote.fetchChatList();
    return list.map((e) => e.toEntity()).toList();
  }
}
