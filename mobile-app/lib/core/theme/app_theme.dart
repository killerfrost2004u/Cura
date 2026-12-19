import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData build(Brightness brightness, bool arabic,
      {bool highContrast = false}) {
    final dark = brightness == Brightness.dark;
    final base = (dark ? const ColorScheme.dark() : const ColorScheme.light())
        .copyWith(
            primary: dark ? AppColors.darkMint : AppColors.lightMint,
            secondary: dark ? AppColors.darkCyan : AppColors.lightCyan,
            tertiary: dark ? AppColors.darkViolet : AppColors.lightViolet,
            surface: dark ? AppColors.darkSurface : AppColors.lightSurface,
            surfaceContainer:
                dark ? AppColors.darkSurface2 : AppColors.lightSurface2,
            surfaceContainerHigh:
                dark ? AppColors.darkSurface3 : AppColors.lightSurface3,
            onSurface: dark ? AppColors.darkText : AppColors.lightText,
            onSurfaceVariant: dark ? AppColors.darkMuted : AppColors.lightMuted,
            outline: dark ? AppColors.darkLine : AppColors.lightLine,
            error: dark ? AppColors.formErrorText : AppColors.errorTextDark);
    final colors = highContrast
        ? base.copyWith(
            outline: base.onSurface, onSurfaceVariant: base.onSurface)
        : base;
    final family = arabic ? 'IBM Plex Sans Arabic' : 'Inter';
    final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppColors.radiusInput),
        borderSide: BorderSide(color: colors.outline));
    return ThemeData(
        colorScheme: colors,
        fontFamily: family,
        fontFamilyFallback: const ['Inter', 'IBM Plex Sans Arabic'],
        scaffoldBackgroundColor: dark ? AppColors.darkBg : AppColors.lightBg,
        textTheme: TextTheme(
            bodyMedium:
                TextStyle(fontSize: 15, height: 1.55, color: colors.onSurface),
            headlineSmall: TextStyle(
                fontSize: 24.75,
                fontWeight: FontWeight.w700,
                height: 1.25,
                letterSpacing: arabic ? 0 : -.57)),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: colors.surfaceContainer,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
            errorMaxLines: 4,
            enabledBorder: border,
            border: border,
            focusedBorder: border.copyWith(
                borderSide: BorderSide(color: colors.secondary, width: 2))));
  }
}
