import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

extension AppThemeColorsX on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get curaBg => isDarkMode ? AppColors.darkBg : AppColors.lightBg;

  Color get curaSurface =>
      isDarkMode ? AppColors.darkSurface : AppColors.lightSurface;

  Color get curaSurface2 =>
      isDarkMode ? AppColors.darkSurface2 : AppColors.lightSurface2;

  Color get curaSurface3 =>
      isDarkMode ? AppColors.darkSurface3 : AppColors.lightSurface3;

  Color get curaLine => Theme.of(this).colorScheme.outline;

  Color get curaText => isDarkMode ? AppColors.darkText : AppColors.lightText;

  Color get curaMuted => Theme.of(this).colorScheme.onSurfaceVariant;

  Color get curaMint => isDarkMode ? AppColors.darkMint : AppColors.lightMint;

  Color get curaCyan => isDarkMode ? AppColors.darkCyan : AppColors.lightCyan;

  Color get curaBlue => isDarkMode ? AppColors.darkBlue : AppColors.lightBlue;

  Color get curaViolet =>
      isDarkMode ? AppColors.darkViolet : AppColors.lightViolet;

  Color get curaDanger =>
      isDarkMode ? AppColors.formErrorText : AppColors.errorTextDark;
}
