import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/features/profile/presentation/cubit/profile_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..loadList(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('Profile'),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.status == ProfileStatus.loading) {
            return const Center(child: AppLoading());
          }

          if (state.status == ProfileStatus.failure) {
            return Center(
              child: AppText.body(state.errorMessage ?? 'Something went wrong'),
            );
          }

          if (state.items.isEmpty) {
            return const Center(
              child: AppText.body('No profile items yet'),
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
