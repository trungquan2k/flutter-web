import 'package:flutter/material.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

class ForbiddenPage extends StatelessWidget {
  const ForbiddenPage({super.key, this.missingPermission});

  final String? missingPermission;

  @override
  Widget build(BuildContext context) {
    final detail = missingPermission == null || missingPermission!.isEmpty
        ? 'You do not have permission to view this resource.'
        : 'Missing permission: `$missingPermission`';

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.formMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText.display(
                  '403',
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w700,
                  color: context.colors.error,
                ),
                const AppSizedBox.sm(),
                const AppText.headline(
                  'Access denied',
                  textAlign: TextAlign.center,
                ),
                const AppSizedBox.xs(),
                AppText.body(
                  detail,
                  textAlign: TextAlign.center,
                  color: context.colors.onSurfaceVariant,
                ),
                const AppSizedBox.xl(),
                AppButton.primary(
                  label: 'Back to home',
                  onPressed: AppNavigator.goHome,
                ),
                const AppSizedBox.sm(),
                AppButton.text(
                  label: 'Sign in again',
                  onPressed: AppNavigator.goLogin,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
