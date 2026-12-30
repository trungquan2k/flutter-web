import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/features/chat/presentation/cubit/chat_cubit.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatCubit>()..loadList(),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('Chat'),
      ),
      body: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) {
          if (state.status == ChatStatus.loading) {
            return const Center(child: AppLoading());
          }

          if (state.status == ChatStatus.failure) {
            return Center(
              child: AppText.body(state.errorMessage ?? 'Something went wrong'),
            );
          }

          if (state.items.isEmpty) {
            return const Center(
              child: AppText.body('No chat items yet'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            itemCount: state.items.length,
            separatorBuilder: (_, __) => const AppSizedBox.sm(),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return ListTile(
                title: AppText.body(item.title),
                subtitle: AppText.caption(item.id),
              );
            },
          );
        },
      ),
    );
  }
}
