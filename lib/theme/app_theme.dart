import 'package:flutter/material.dart';

class AppTheme {
  static const Color emerald = Color(0xFF0B4B33);
  static const Color emeraldDark = Color(0xFF062C1E);
  static const Color gold = Color(0xFFC5A059);
  static const Color paper = Color(0xFFF7F5EE);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF103829);
  static const Color inkLight = Color(0xFF162620);
  static const Color inkDark = Color(0xFFF3EFE4);

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: paper,
      primaryColor: emerald,
      colorScheme: const ColorScheme.light(
        primary: emerald,
        secondary: gold,
        surface: cardLight,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: inkLight,
      ),
      fontFamily: 'Amiri',
      appBarTheme: const AppBarTheme(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: emeraldDark,
      primaryColor: gold,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        secondary: emerald,
        surface: cardDark,
        onPrimary: emeraldDark,
        onSecondary: Colors.white,
        onSurface: inkDark,
      ),
      fontFamily: 'Amiri',
      appBarTheme: const AppBarTheme(
        backgroundColor: emeraldDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}
