import 'package:flutter/material.dart';
import 'package:personal_ideal_web/gen/colors.gen.dart';

class AppTheme {
  AppTheme._();

  static const Color _seedColor = ColorName.nexusPrimary;
  static const Color _secondaryColor = ColorName.nexusCyan;

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      secondary: _secondaryColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF0F172A),
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ColorName.nexusDarkBg,
      cardColor: ColorName.nexusSurface,
      appBarColor: const Color(0xFF0F172A),
      inputFillColor: const Color(0xFF0F172A),
      cardBorderAlpha: 0.35,
    );
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      secondary: _secondaryColor,
      brightness: Brightness.light,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      cardColor: Colors.white,
      appBarColor: const Color(0xFFF8FAFC),
      inputFillColor: Colors.white,
      cardBorderAlpha: 0.5,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required Color appBarColor,
    required Color inputFillColor,
    required double cardBorderAlpha,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      cardTheme: CardTheme(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: cardBorderAlpha,
            ),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: appBarColor,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
