import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/di/injection.dart';
import 'package:personal_ideal_web/features/{{name.snakeCase()}}/presentation/cubit/{{name.snakeCase()}}_cubit.dart';

class {{name.pascalCase()}}Page extends StatelessWidget {
  const {{name.pascalCase()}}Page({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<{{name.pascalCase()}}Cubit>()..loadList(),
      child: const _{{name.pascalCase()}}View(),
    );
  }
}

class _{{name.pascalCase()}}View extends StatelessWidget {
  const _{{name.pascalCase()}}View();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppText.title('{{name.pascalCase()}}'),
      ),
      body: BlocBuilder<{{name.pascalCase()}}Cubit, {{name.pascalCase()}}State>(
        builder: (context, state) {
          if (state.status == {{name.pascalCase()}}Status.loading) {
            return const Center(child: AppLoading());
          }

          if (state.status == {{name.pascalCase()}}Status.failure) {
            return Center(
              child: AppText.body(state.errorMessage ?? 'Something went wrong'),
            );
          }

          if (state.items.isEmpty) {
            return const Center(
              child: AppText.body('No {{name.snakeCase()}} items yet'),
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
