import 'package:flutter/material.dart';

/// Colours taken from the proposal wireframes.
class AppColors {
  static const background = Color(0xFFF7F5F0);
  static const header = Color(0xFFDDE7EE);
  static const ink = Color(0xFF1F2D3A);
  static const muted = Color(0xFF6B7885);
  static const gold = Color(0xFFC9A24A);
  static const cream = Color(0xFFF5EBD3);
  static const green = Color(0xFFD9EBD9);
  static const greenInk = Color(0xFF2E6B3A);
  static const red = Color(0xFFF7DADA);
  static const redInk = Color(0xFFB03A3A);
}

ThemeData buildTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Color(0xFFC5CED6)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      primary: AppColors.ink,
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
