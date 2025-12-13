import 'package:flutter/material.dart';

class AppTheme {
  // Colors from mockups
  static const Color primary = Color(0xFF13EC6D);
  static const Color primaryDark = Color(0xFF047857);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF102218);
  static const Color surfaceDark = Color(0xFF1C2E24);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primary,
        primaryContainer: primaryDark,
        surface: Colors.white,
        surfaceContainerHighest: Colors.white,
        onPrimary: backgroundDark,
        onSurface: const Color(0xFF111814),
      ),
      scaffoldBackgroundColor: backgroundLight,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade100, width: 1),
        ),
        color: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF111814),
        centerTitle: true,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w800,
          color: Color(0xFF111814),
        ),
        displayMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          color: Color(0xFF111814),
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: Color(0xFF111814),
        ),
        titleLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          color: Color(0xFF111814),
        ),
        titleMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
          color: Color(0xFF111814),
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w400,
          color: Color(0xFF111814),
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w400,
          color: Color(0xFF475569),
        ),
        labelLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.dark(
        primary: primary,
        primaryContainer: primaryDark,
        surface: surfaceDark,
        surfaceContainerHighest: surfaceDark,
        onPrimary: backgroundDark,
        onSurface: Colors.white,
      ),
      scaffoldBackgroundColor: backgroundDark,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
        color: surfaceDark,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: Colors.white,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w400,
          color: Color(0xFF94A3B8),
        ),
        labelLarge: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }
}

