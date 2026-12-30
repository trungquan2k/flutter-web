import 'package:flutter/material.dart';
import 'package:personal_ideal_web/common/constants/app_breakpoints.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => theme.colorScheme;

  TextTheme get texts => theme.textTheme;

  MediaQueryData get mq => MediaQuery.of(this);

  Size get screenSize => mq.size;

  bool get isMobile => screenSize.width < AppBreakpoints.mobile;

  bool get isTablet =>
      screenSize.width >= AppBreakpoints.mobile &&
      screenSize.width < AppBreakpoints.desktop;

  bool get isDesktop => screenSize.width >= AppBreakpoints.desktop;

  void showSnack(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(this);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? colors.error : null,
        ),
      );
  }
}
