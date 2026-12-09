
import 'package:flutter/material.dart';

class AppColors {
  // 라이트 모드
  static const background = Color(0xFFFFF8F5);
  static const brown = Color(0xFFAD7858);
  static const cream = Color(0xFFF9E9DC);
  static const dark = Color(0xFF49372F);
  static const gray = Color(0xFFB7AAA3);
  static const pink = Color(0xFFFFE5E3);

  // 다크 모드
  static const darkBackground = Color(0xFF24201E);
  static const darkCard = Color(0xFF352D29);
  static const darkBrown = Color(0xFFC18D6D);
  static const darkText = Color(0xFFFFF1E8);
  static const darkGray = Color(0xFFB9AAA1);
}

class AppTheme {
  // 라이트 테마
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brown,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.brown,
        secondary: AppColors.pink,
        surface: Colors.white,
        onSurface: AppColors.dark,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.dark,
        elevation: 0,
        centerTitle: false,
      ),

      cardColor: Colors.white,

      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.dark),
        bodyMedium: TextStyle(color: AppColors.dark),
        bodySmall: TextStyle(color: AppColors.gray),
        titleLarge: TextStyle(
          color: AppColors.dark,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: AppColors.dark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // 다크 테마
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,

      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.darkBrown,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.darkBrown,
        secondary: AppColors.pink,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
      ),

      cardColor: AppColors.darkCard,

      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.darkText),
        bodyMedium: TextStyle(color: AppColors.darkText),
        bodySmall: TextStyle(color: AppColors.darkGray),
        titleLarge: TextStyle(
          color: AppColors.darkText,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: AppColors.darkText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
