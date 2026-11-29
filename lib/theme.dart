import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFFAF7F0);
  static const header = Color(0xFFE6EBE1);
  static const ink = Color(0xFF292D27);
  static const muted = Color(0xFF565F54);
  static const gold = Color(0xFF82652D);
  static const cream = Color(0xFFF0E1C7);
  static const green = Color(0xFFE6EBE1);
  static const greenInk = Color(0xFF32583D);
  static const red = Color(0xFFF7DADA);
  static const redInk = Color(0xFFB03A3A);
}

ThemeData buildTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Color(0xFF8A9284)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      primary: AppColors.greenInk,
      surface: AppColors.background,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.header,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
  );
}
