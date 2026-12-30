import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/auth/app_permission.dart';
import 'package:personal_ideal_web/core/auth/auth_cubit.dart';
import 'package:personal_ideal_web/core/config/app_config.dart';
import 'package:personal_ideal_web/core/config/flavor_config.dart';
import 'package:personal_ideal_web/core/cubit/app_cubit.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final flavor = FlavorConfig.instance;

    return Scaffold(
      appBar: AppBar(
        title: AppText.title(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () => context.read<AppCubit>().toggleTheme(),
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthCubit>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, auth) {
          final user = auth.user;
          final permissions = user?.permissions.toList() ?? const <String>[];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.contentMaxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 64),
                    const AppSizedBox.md(),
                    AppText.headline(
                      'Welcome${user != null ? ', ${user.displayName}' : ''}',
                      textAlign: TextAlign.center,
                    ),
                    const AppSizedBox.xs(),
                    AppText.body(user?.email ?? ''),
                    const AppSizedBox.lg(),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow(label: 'Flavor', value: flavor.name),
                            _InfoRow(label: 'API', value: flavor.apiBaseUrl),
                            _InfoRow(
                              label: 'Cookie',
                              value: AppConfig.sessionCookieName,
                            ),
                            _InfoRow(
                              label: 'Token',
                              value: AppFormatters.maskToken(auth.sessionToken),
                            ),
                            _InfoRow(
                              label: 'Perms',
                              value: permissions.isEmpty
                                  ? '—'
                                  : permissions.join(', '),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const AppSizedBox.lg(),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      children: [
                        PermissionGate(
                          permission: AppPermission.settingsView,
                          child: AppButton.secondary(
                            label: 'Settings',
                            isExpanded: false,
                            onPressed: AppNavigator.goSettings,
                          ),
                        ),
                        // Still show the button so you can demo 403 deny.
                        AppButton.secondary(
                          label: 'Admin',
                          isExpanded: false,
                          onPressed: AppNavigator.goAdmin,
                        ),
                        AppButton.text(
                          label: 'Sign out',
                          icon: Icons.logout,
                          onPressed: () => context.read<AuthCubit>().logout(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: AppText.label(label),
          ),
          Expanded(
            child: AppText.body(value, selectable: true),
          ),
        ],
      ),
    );
  }
}
