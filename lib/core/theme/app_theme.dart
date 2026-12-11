import 'package:flutter/material.dart';

/// Cosmic neon arcade theme matching the Multi Games app icon palette.
class AppTheme {
  const AppTheme._();

  static const Color background = Color(0xFF0B0A1E);
  static const Color backgroundDeep = Color(0xFF070614);
  static const Color backgroundGlow = Color(0xFF17133D);
  static const Color surface = Color(0xFF151336);
  static const Color surfaceElevated = Color(0xFF1E1B4B);
  static const Color border = Color(0xFF312C6E);

  static const Color electricBlue = Color(0xFF00D2FF);
  static const Color neonMagenta = Color(0xFFC926FF);
  static const Color arcadeGold = Color(0xFFFFB800);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color neonRed = Color(0xFFFF4D6D);

  static const Color textPrimary = Color(0xFFF5F4FF);
  static const Color textSecondary = Color(0xFFA8A5D1);

  static const LinearGradient screenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      backgroundDeep,
      background,
      backgroundGlow,
    ],
  );

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: electricBlue,
      brightness: Brightness.dark,
      primary: electricBlue,
      secondary: neonMagenta,
      tertiary: arcadeGold,
      surface: surface,
      error: neonRed,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textPrimary,
        centerTitle: false,
      ),
      textTheme: ThemeData.dark().textTheme.apply(
            bodyColor: textPrimary,
            displayColor: textPrimary,
          ),
    );
  }
}
