import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/features/chat/domain/entities/chat_entity.dart';
import 'package:personal_ideal_web/features/chat/domain/repositories/chat_repository.dart';
import 'package:personal_ideal_web/features/chat/presentation/cubit/chat_cubit.dart';

class _FakeChatRepository implements ChatRepository {
  @override
  Future<ChatEntity> getChat(String id) async {
    return ChatEntity(id: id, title: 'Demo');
  }

  @override
  Future<List<ChatEntity>> getChatList() async {
    return const [
      ChatEntity(id: '1', title: 'One'),
      ChatEntity(id: '2', title: 'Two'),
    ];
  }
}

void main() {
  test('ChatCubit loadList success', () async {
    final cubit = ChatCubit(_FakeChatRepository());
    await cubit.loadList();
    expect(cubit.state.status, ChatStatus.success);
    expect(cubit.state.items.length, 2);
    await cubit.close();
  });
}
