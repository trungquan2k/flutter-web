import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/features/auth/presentation/cubit/login_cubit.dart';
import 'package:personal_ideal_web/gen/colors.gen.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final flavor = FlavorConfig.instance;
    final loginCubit = context.read<LoginCubit>();
    final authCubit = context.read<AuthCubit>();

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.formMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: BlocConsumer<AuthCubit, AuthState>(
              listenWhen: (prev, next) =>
                  prev.errorMessage != next.errorMessage &&
                  next.errorMessage != null,
              listener: (context, state) {
                final msg = state.errorMessage;
                if (msg != null) context.showSnack(msg, isError: true);
              },
              builder: (context, authState) {
                return BlocBuilder<LoginCubit, LoginFormState>(
                  builder: (context, form) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppText.headline(
                          AppConfig.appName,
                          textAlign: TextAlign.center,
                          fontWeight: FontWeight.w700,
                          color: ColorName.nexusPrimary,
                        ),
                        const AppSizedBox.xs(),
                        AppText.body(
                          'Sign in · ${flavor.name}',
                          textAlign: TextAlign.center,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const AppSizedBox.xl(),
                        AppTextField(
                          key: WidgetKey.loginEmail.key,
                          label: 'Email',
                          hint: AuthCubit.fakeEmail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: AppValidators.email,
                          onChanged: loginCubit.emailChanged,
                        ),
                        const AppSizedBox.md(),
                        AppTextField(
                          key: WidgetKey.loginPassword.key,
                          label: 'Password',
                          hint: AuthCubit.fakePassword,
                          obscureText: form.obscurePassword,
                          textInputAction: TextInputAction.done,
                          validator: AppValidators.password,
                          onChanged: loginCubit.passwordChanged,
                          onSubmitted: (_) => loginCubit.submit(authCubit),
                          suffixIcon: IconButton(
                            onPressed: loginCubit.toggleObscurePassword,
                            icon: Icon(
                              form.obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        const AppSizedBox.lg(),
                        AppButton.primary(
                          key: WidgetKey.loginSubmit.key,
                          label: 'Sign in',
                          isLoading: authState.isSubmitting,
                          onPressed: form.canSubmit && !authState.isSubmitting
                              ? () => loginCubit.submit(authCubit)
                              : null,
                        ),
                        const AppSizedBox.md(),
                        AppText.bodySmall(
                          'Demo: ${AuthCubit.fakeEmail} / ${AuthCubit.fakePassword}\n'
                          'Session cookie: `${AppConfig.sessionCookieName}`',
                          textAlign: TextAlign.center,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
