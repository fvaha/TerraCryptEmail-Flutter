import 'package:flutter/material.dart';

class AppTheme {
  // Gold color palette
  static const Color gold_primary = Color(0xFFFFD700);
  static const Color gold_secondary = Color(0xFFFFC107);
  static const Color gold_accent = Color(0xFFFFEB3B);
  static const Color gold_light = Color(0xFFFFF8E1);
  
  // Dark mode colors (gold/black)
  static const Color dark_background = Color(0xFF121212);
  static const Color dark_surface = Color(0xFF1E1E1E);
  static const Color dark_card = Color(0xFF2D2D2D);
  static const Color dark_text = Color(0xFFFFFFFF);
  static const Color dark_text_secondary = Color(0xFFB3B3B3);
  
  // Light mode colors (gold/white)
  static const Color light_background = Color(0xFFFFFFFF);
  static const Color light_surface = Color(0xFFFAFAFA);
  static const Color light_card = Color(0xFFFFFFFF);
  static const Color light_text = Color(0xFF000000);
  static const Color light_text_secondary = Color(0xFF666666);
  
  // Common colors
  static const Color error_color = Color(0xFFD32F2F);
  static const Color success_color = Color(0xFF388E3C);
  static const Color warning_color = Color(0xFFFF8F00);

  static ThemeData get light_theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: gold_primary,
        secondary: gold_secondary,
        surface: light_surface,
        background: light_background,
        error: error_color,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: light_text,
        onBackground: light_text,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: light_background,
      appBarTheme: AppBarTheme(
        backgroundColor: light_surface,
        foregroundColor: light_text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: light_text,
        ),
        iconTheme: IconThemeData(color: light_text),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: light_card,
        shadowColor: Colors.black.withOpacity(0.1),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold_primary,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: gold_primary, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        labelStyle: TextStyle(color: light_text_secondary),
        hintStyle: TextStyle(color: light_text_secondary.withOpacity(0.7)),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey[300],
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(
        color: light_text,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: light_text),
        headlineMedium: TextStyle(color: light_text),
        headlineSmall: TextStyle(color: light_text),
        titleLarge: TextStyle(color: light_text),
        titleMedium: TextStyle(color: light_text),
        titleSmall: TextStyle(color: light_text),
        bodyLarge: TextStyle(color: light_text),
        bodyMedium: TextStyle(color: light_text),
        bodySmall: TextStyle(color: light_text_secondary),
      ),
    );
  }

  static ThemeData get dark_theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: gold_primary,
        secondary: gold_secondary,
        surface: dark_surface,
        background: dark_background,
        error: error_color,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: dark_text,
        onBackground: dark_text,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: dark_background,
      appBarTheme: AppBarTheme(
        backgroundColor: dark_surface,
        foregroundColor: dark_text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: dark_text,
        ),
        iconTheme: IconThemeData(color: dark_text),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: dark_card,
        shadowColor: Colors.black.withOpacity(0.3),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold_primary,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[600]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: gold_primary, width: 2),
        ),
        filled: true,
        fillColor: dark_card,
        labelStyle: TextStyle(color: dark_text_secondary),
        hintStyle: TextStyle(color: dark_text_secondary.withOpacity(0.7)),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.grey[700],
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(
        color: dark_text,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(color: dark_text),
        headlineMedium: TextStyle(color: dark_text),
        headlineSmall: TextStyle(color: dark_text),
        titleLarge: TextStyle(color: dark_text),
        titleMedium: TextStyle(color: dark_text),
        titleSmall: TextStyle(color: dark_text),
        bodyLarge: TextStyle(color: dark_text),
        bodyMedium: TextStyle(color: dark_text),
        bodySmall: TextStyle(color: dark_text_secondary),
      ),
    );
  }
} 