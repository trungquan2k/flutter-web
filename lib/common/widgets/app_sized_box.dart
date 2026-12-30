import 'package:flutter/widgets.dart';
import 'package:personal_ideal_web/common/constants/app_spacing.dart';

/// Typed spacing widget — prefer over raw [SizedBox] for consistent gaps.
class AppSizedBox extends StatelessWidget {
  const AppSizedBox({super.key, this.width, this.height});

  const AppSizedBox.shrink({super.key})
      : width = 0,
        height = 0;

  const AppSizedBox.xxs({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.xxs : null,
        height = horizontal ? null : AppSpacing.xxs;

  const AppSizedBox.xs({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.xs : null,
        height = horizontal ? null : AppSpacing.xs;

  const AppSizedBox.sm({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.sm : null,
        height = horizontal ? null : AppSpacing.sm;

  const AppSizedBox.md({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.md : null,
        height = horizontal ? null : AppSpacing.md;

  const AppSizedBox.lg({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.lg : null,
        height = horizontal ? null : AppSpacing.lg;

  const AppSizedBox.xl({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.xl : null,
        height = horizontal ? null : AppSpacing.xl;

  const AppSizedBox.xxl({super.key, bool horizontal = false})
      : width = horizontal ? AppSpacing.xxl : null,
        height = horizontal ? null : AppSpacing.xxl;

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(width: width, height: height);
}
