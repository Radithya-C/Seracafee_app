import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF245C45);
  static const deepGreen = Color(0xFF183D30);
  static const secondary = Color(0xFF477A5D);
  static const softGreen = Color(0xFFE8F0E9);
  static const warmWhite = Color(0xFFFAFAF6);
  static const white = Color(0xFFFFFFFF);
  static const cream = Color(0xFFE8D8BE);
  static const creamSoft = Color(0xFFF4ECDD);
  static const text = Color(0xFF252A26);
  static const textSecondary = Color(0xFF777D77);
  static const border = Color(0xFFE6E9E4);
  static const error = Color(0xFFC94C4C);
  static const errorSoft = Color(0xFFF8E7E7);
  static const warning = Color(0xFF8A6A2F);
}

const double kRadius = 12;
const double kPad = 16;

InputDecoration fieldDecoration(
  String label, {
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? prefixText,
}) {
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadius),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    prefixText: prefixText,
    filled: true,
    fillColor: AppColors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: b(AppColors.border),
    enabledBorder: b(AppColors.border),
    focusedBorder: b(AppColors.primary, 1.5),
    errorBorder: b(AppColors.error),
    focusedErrorBorder: b(AppColors.error, 1.5),
    labelStyle: const TextStyle(color: AppColors.textSecondary),
  );
}

BoxDecoration cardDecoration({Color color = AppColors.white}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(kRadius),
      border: Border.all(color: AppColors.border),
    );

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      secondaryContainer: AppColors.softGreen,
      onSecondaryContainer: AppColors.deepGreen,
      surface: AppColors.warmWhite,
      onSurface: AppColors.text,
      error: AppColors.error,
      outline: AppColors.border,
      surfaceTint: Colors.transparent,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.warmWhite,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(64, 50),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.softGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 66,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
