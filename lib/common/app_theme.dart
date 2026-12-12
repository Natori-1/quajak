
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
  static const darkPink = Color(0xFF76504F);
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
        onPrimary: Colors.white,
        secondary: AppColors.pink,
        surface: Colors.white,
        onSurface: AppColors.dark,
        error: const Color(0xFFCC5555),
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

      iconTheme: const IconThemeData(
        color: AppColors.brown,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: AppColors.gray),
        labelStyle: const TextStyle(color: AppColors.brown),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cream),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cream),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.brown,
            width: 1.5,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brown,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.cream,
        thickness: 1,
      ),

      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.white,
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.brown;
          }
          return Colors.transparent;
        }),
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
        onPrimary: AppColors.darkBackground,
        secondary: AppColors.darkPink,
        surface: AppColors.darkCard,
        onSurface: AppColors.darkText,
        error: const Color(0xFFFF8A80),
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

      iconTheme: const IconThemeData(
        color: AppColors.darkBrown,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        hintStyle: const TextStyle(color: AppColors.darkGray),
        labelStyle: const TextStyle(color: AppColors.darkBrown),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBrown),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF59483F)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.darkBrown,
            width: 1.5,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkBrown,
          foregroundColor: AppColors.darkBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: Color(0xFF59483F),
        thickness: 1,
      ),

      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.darkCard,
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.darkBrown;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(
          AppColors.darkBackground,
        ),
      ),
    );
  }
}
