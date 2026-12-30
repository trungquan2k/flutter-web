import 'package:flutter/material.dart';
import 'package:personal_ideal_web/common/common.dart';
import 'package:personal_ideal_web/core/router/app_navigator.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                  '404',
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
                ),
                const AppSizedBox.sm(),
                const AppText.headline(
                  'Page not found',
                  textAlign: TextAlign.center,
                ),
                const AppSizedBox.xs(),
                AppText.body(
                  'The page or API resource you requested does not exist.',
                  textAlign: TextAlign.center,
                  color: context.colors.onSurfaceVariant,
                ),
                const AppSizedBox.xl(),
                AppButton.primary(
                  label: 'Back to home',
                  onPressed: AppNavigator.goHome,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
