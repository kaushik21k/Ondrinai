import 'package:flutter/material.dart';

class AppTheme {
  // Emergency Color Palette
  static const Color emergencyRed = Color(0xFFDC143C);
  static const Color darkCrimson = Color(0xFF8B0000);
  static const Color emergencyBlack = Color(0xFF1A1A1A);
  static const Color darkGrey = Color(0xFF2D2D2D);
  static const Color emergencyWhite = Color(0xFFFFFFFF);
  static const Color emergencyAmber = Color(0xFFFFC107);
  static const Color warningOrange = Color(0xFFFF6B35);
  
  static ThemeData get emergencyTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: emergencyRed,
      scaffoldBackgroundColor: emergencyBlack,
      
      colorScheme: const ColorScheme.dark(
        primary: emergencyRed,
        secondary: emergencyAmber,
        surface: darkGrey,
        onPrimary: emergencyWhite,
        onSecondary: emergencyBlack,
        onSurface: emergencyWhite,
        error: warningOrange,
      ),
      
      appBarTheme: const AppBarTheme(
        backgroundColor: emergencyBlack,
        foregroundColor: emergencyWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: emergencyWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emergencyRed,
          foregroundColor: emergencyWhite,
          minimumSize: const Size(200, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      
      cardTheme: const CardThemeData(
        color: darkGrey,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: emergencyWhite,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: emergencyWhite,
          fontSize: 14,
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkGrey,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: emergencyRed),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: darkGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: emergencyRed, width: 2),
        ),
        labelStyle: const TextStyle(color: emergencyWhite),
        hintStyle: TextStyle(color: emergencyWhite.withOpacity(0.7)),
      ),
    );
  }
}