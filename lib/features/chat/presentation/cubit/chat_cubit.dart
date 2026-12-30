import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/features/chat/domain/entities/chat_entity.dart';
import 'package:personal_ideal_web/features/chat/domain/repositories/chat_repository.dart';

enum ChatStatus { initial, loading, success, failure }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.items = const [],
    this.selected,
    this.errorMessage,
  });

  final ChatStatus status;
  final List<ChatEntity> items;
  final ChatEntity? selected;
  final String? errorMessage;

  ChatState copyWith({
    ChatStatus? status,
    List<ChatEntity>? items,
    ChatEntity? selected,
    String? errorMessage,
    bool clearError = false,
    bool clearSelected = false,
  }) {
    return ChatState(
      status: status ?? this.status,
      items: items ?? this.items,
      selected: clearSelected ? null : (selected ?? this.selected),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, items, selected, errorMessage];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository) : super(const ChatState());

  final ChatRepository _repository;

  Future<void> loadList() async {
    emit(state.copyWith(status: ChatStatus.loading, clearError: true));
    try {
      final items = await _repository.getChatList();
      emit(state.copyWith(status: ChatStatus.success, items: items));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: 'Failed to load chat list',
        ),
      );
    }
  }

  Future<void> loadOne(String id) async {
    emit(state.copyWith(status: ChatStatus.loading, clearError: true));
    try {
      final item = await _repository.getChat(id);
      emit(state.copyWith(status: ChatStatus.success, selected: item));
    } on ApiException catch (error) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: 'Failed to load chat',
        ),
      );
    }
  }
}
