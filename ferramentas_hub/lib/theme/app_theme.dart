import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color corPrimaria = Color(0xFF0A84FF); // Azul iOS
  static const Color corSecundaria = Color(0xFF34C759); // Verde iOS
  static const Color corAlerta = Color(0xFFFF9F0A);
  static const Color corPerigo = Color(0xFFFF3B30);

  static ThemeData get claro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: corPrimaria,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF2F2F7),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Color(0xFFF2F2F7),
        foregroundColor: Colors.black,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: corPrimaria.withValues(alpha: 0.15),
      ),
    );
  }

  static ThemeData get escuro {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: corPrimaria,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
    );
  }
}
