import 'package:flutter/material.dart';

class AppTheme {
  // Emergency Color Palette
  static const Color emergencyRed = Color(0xFFDC143C);
  static const Color darkCrimson = Color(0xFF8B0000);
  static const Color emergencyBlack = Color(0xFF0D1117);
  static const Color darkGrey = Color(0xFF21262D);
  static const Color lightGrey = Color(0xFF30363D);
  static const Color emergencyWhite = Color(0xFFFFFFFF);
  static const Color emergencyAmber = Color(0xFFFFC107);
  static const Color warningOrange = Color(0xFFFF6B35);
  static const Color successGreen = Color(0xFF28A745);
  static const Color infoBlue = Color(0xFF007BFF);
  static const Color cardBackground = Color(0xFF161B22);
  static const Color borderColor = Color(0xFF30363D);
  
  // Gradients
  static const LinearGradient emergencyGradient = LinearGradient(
    colors: [emergencyRed, darkCrimson],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [emergencyBlack, Color(0xFF1C2128)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static ThemeData get emergencyTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: emergencyRed,
      scaffoldBackgroundColor: emergencyBlack,
      
      colorScheme: const ColorScheme.dark(
        primary: emergencyRed,
        secondary: emergencyAmber,
        surface: cardBackground,
        onPrimary: emergencyWhite,
        onSecondary: emergencyBlack,
        onSurface: emergencyWhite,
        error: warningOrange,
        outline: borderColor,
      ),
      
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: emergencyWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: emergencyWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emergencyRed,
          foregroundColor: emergencyWhite,
          minimumSize: const Size(200, 56),
          elevation: 8,
          shadowColor: emergencyRed.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
      ),
      
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
        headlineMedium: TextStyle(
          color: emergencyWhite,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        titleLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        titleMedium: TextStyle(
          color: emergencyWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          color: emergencyWhite,
          fontSize: 14,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: emergencyWhite,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBackground,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: emergencyRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: warningOrange),
        ),
        labelStyle: const TextStyle(color: emergencyWhite),
        hintStyle: TextStyle(color: emergencyWhite.withOpacity(0.6)),
      ),
      
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardBackground,
        contentTextStyle: const TextStyle(color: emergencyWhite),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      
      dialogTheme: DialogThemeData(
        backgroundColor: cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderColor),
        ),
        titleTextStyle: const TextStyle(
          color: emergencyWhite,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(
          color: emergencyWhite,
          fontSize: 16,
        ),
      ),
    );
  }
  
  // Custom shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get emergencyShadow => [
    BoxShadow(
      color: emergencyRed.withOpacity(0.3),
      blurRadius: 20,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];
  
  // Animation durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
}