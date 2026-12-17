import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF0B3D2E);
  static const Color darkGreen = Color(0xFF07281E);
  static const Color gold = Color(0xFFC8A24D);
  static const Color lightGold = Color(0xFFE5C97B);
  static const Color creamBg = Color(0xFFF6F0E4);
  static const Color mushafPaper = Color(0xFFFAF3E0);
  static const Color darkBg = Color(0xFF0E1B16);
  static const Color darkCard = Color(0xFF152922);

  static ThemeData lightTheme(double fontSize) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: creamBg,
        primaryColor: primaryGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: gold,
          surface: mushafPaper,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryGreen,
          foregroundColor: lightGold,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: mushafPaper,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: gold, width: 1.2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryGreen,
            foregroundColor: lightGold,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: gold, width: 1.2),
            ),
          ),
        ),
      );

  static ThemeData darkTheme(double fontSize) => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        primaryColor: primaryGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          brightness: Brightness.dark,
          primary: gold,
          secondary: lightGold,
          surface: darkCard,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: lightGold,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: darkCard,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: gold, width: 1.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: darkGreen,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );

  static BoxDecoration ornateFrame({bool isDark = false}) {
    return BoxDecoration(
      color: isDark ? darkCard : mushafPaper,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: gold, width: 2.5),
      boxShadow: [
        BoxShadow(
          color: gold.withOpacity(0.18),
          blurRadius: 12,
          spreadRadius: 1,
        ),
      ],
    );
  }
}
