import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFF4F378A),
        onPrimary: Color(0xFFFFFFFF),
        primaryContainer: Color(0xFF6750A4),
        onPrimaryContainer: Color(0xFFE0D2FF),
        secondary: Color(0xFF63597C),
        onSecondary: Color(0xFFFFFFFF),
        secondaryContainer: Color(0xFFE1D4FD),
        onSecondaryContainer: Color(0xFF645A7D),
        tertiary: Color(0xFF765B00),
        onTertiary: Color(0xFFFFFFFF),
        tertiaryContainer: Color(0xFFC9A74D),
        onTertiaryContainer: Color(0xFF503D00),
        error: Color(0xFFBA1A1A),
        onError: Color(0xFFFFFFFF),
        errorContainer: Color(0xFFFFDAD6),
        onErrorContainer: Color(0xFF93000A),
        background: Color(0xFFFDF7FF),
        onBackground: Color(0xFF1D1B20),
        surface: Color(0xFFFDF7FF),
        onSurface: Color(0xFF1D1B20),
        surfaceVariant: Color(0xFFE6E0E9),
        onSurfaceVariant: Color(0xFF494551),
        outline: Color(0xFF7A7582),
        outlineVariant: Color(0xFFCBC4D2),
        inverseSurface: Color(0xFF322F35),
        onInverseSurface: Color(0xFFF5EFF7),
        inversePrimary: Color(0xFFCFBCFF),
        surfaceTint: Color(0xFF6750A4),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFDF7FF),
        foregroundColor: Color(0xFF1D1B20),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFF2ECF4), // surface-container
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0), // ROUND_EIGHT -> 16px en M3 suele ser el estándar
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4F378A),
          foregroundColor: const Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
    );
  }
}
