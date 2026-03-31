import 'package:flutter/material.dart';

class AppColors {
  static const Color background   = Color(0xFFF5F5F3);
  static const Color surface      = Color(0xFFFFFFFF);
  static const Color surfaceMid   = Color(0xFFF0EFED);
  static const Color surfaceDark  = Color(0xFFE8E7E4);
  static const Color textPrimary  = Color(0xFF1C1C1A);
  static const Color textSecondary= Color(0xFF6B6A67);
  static const Color textHint     = Color(0xFFAAABA8);
  static const Color accent       = Color(0xFF3D3D3A);
  static const Color accentLight  = Color(0xFF5C5C58);
  static const Color navBg        = Color(0xCCFFFFFF);
  AppColors._();
}

class AppTextStyles {
  static const String _font = 'Georgia'; // font sistem, tidak perlu package

  static TextStyle heading1 = const TextStyle(
    fontFamily: _font,
    fontSize: 32, fontWeight: FontWeight.w800,
    color: AppColors.textPrimary, letterSpacing: -1.0, height: 1.1,
  );

  static TextStyle heading2 = const TextStyle(
    fontFamily: _font,
    fontSize: 22, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.4,
  );

  static TextStyle heading3 = const TextStyle(
    fontFamily: _font,
    fontSize: 17, fontWeight: FontWeight.w700,
    color: AppColors.textPrimary, letterSpacing: -0.2,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.6,
  );

  static const TextStyle label = TextStyle(
    fontSize: 9, fontWeight: FontWeight.w600,
    color: AppColors.textSecondary, letterSpacing: 1.5,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11, fontWeight: FontWeight.w400,
    color: AppColors.textSecondary, height: 1.5,
  );

  AppTextStyles._();
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 19, fontWeight: FontWeight.w800,
        color: AppColors.textPrimary, letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: AppColors.accentLight),
    ),
  );
  AppTheme._();
}