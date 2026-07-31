import 'package:flutter/material.dart';

class AppTheme {
  // Color Tokens
  static const Color bgDark = Color(0xFF0F172A); // Slate 900
  static const Color surfaceDark = Color(0xFF1E293B); // Slate 800
  static const Color surfaceBorder = Color(0xFF334155); // Slate 700
  static const Color primaryAccent = Color(0xFF6366F1); // Indigo 500
  
  static const Color gainerGreen = Color(0xFF10B981); // Emerald 500
  static const Color gainerBg = Color(0xFF064E3B); // Emerald 950
  
  static const Color loserRed = Color(0xFFF43F5E); // Rose 500
  static const Color loserBg = Color(0xFF4C0519); // Rose 950
  
  static const Color textPrimary = Color(0xFFF8FAFC); // Slate 50
  static const Color textSecondary = Color(0xFF94A3B8); // Slate 400

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        surface: surfaceDark,
        primary: primaryAccent,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: surfaceBorder, width: 1),
        ),
      ),
    );
  }
}
