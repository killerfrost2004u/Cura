import 'package:flutter/material.dart';

/// Exact CURA color tokens extracted from Figma Make `src/app/cura/palette.ts`.
class AppColors {
  const AppColors._();

  // Dark mode
  static const Color darkBg = Color(0xFF0B1420);
  static const Color darkSurface = Color(0xFF111E2D);
  static const Color darkSurface2 = Color(0xFF162536);
  static const Color darkSurface3 = Color(0xFF1A2B3F);
  static const Color darkLine = Color(0xFF243A4E);
  static const Color darkText = Color(0xFFE8F1F7);
  static const Color darkMuted = Color(0xFFA4B4C1);
  static const Color darkMint = Color(0xFF35D5C8);
  static const Color darkCyan = Color(0xFF36BDE8);
  static const Color darkBlue = Color(0xFF5A8DEE);
  static const Color darkViolet = Color(0xFFAD76EF);

  // Light mode
  static const Color lightBg = Color(0xFFF3F7F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFEDF3F5);
  static const Color lightSurface3 = Color(0xFFE4EDEF);
  static const Color lightLine = Color(0xFFCBD9DE);
  static const Color lightText = Color(0xFF152B39);
  static const Color lightMuted = Color(0xFF526875);
  static const Color lightMint = Color(0xFF087F78);
  static const Color lightCyan = Color(0xFF08799B);
  static const Color lightBlue = Color(0xFF3566BD);
  static const Color lightViolet = Color(0xFF7544A5);

  // Gradients & Brand
  static const Color primaryButtonStart = Color(0xFF39D9CC);
  static const Color primaryButtonEnd = Color(0xFF2BB8DE);
  static const Color deviceFrameStart = Color(0xFF172D3D);
  static const Color deviceFrameEnd = Color(0xFF0D1C29);
  static const Color hardwareDeviceStart = Color(0xFF203D4A);
  static const Color hardwareDeviceEnd = Color(0xFF0C1B28);
  static const Color featureCardDarkStart = Color.fromRGBO(28, 49, 66, 0.72);
  static const Color featureCardDarkEnd = Color.fromRGBO(15, 29, 43, 0.72);

  // Fixed themeVars aliases remain dark-palette values in both themes.
  static const Color ink = darkBg;
  static const Color bright = darkText;
  static const Color orbMint = darkMint;
  static const Color orbCyan = darkCyan;
  static const Color orbBlue = darkBlue;
  static const Color orbViolet = darkViolet;

  // Alert & Semantic colors
  static const Color alertOrange = Color(0xFFFF9B80);
  static const Color alertOrangeDeep = Color(0xFFFF896D);
  static const Color notificationOrange = Color(0xFFF68A63);
  static const Color metricNegative = Color(0xFFED8F74);
  static const Color errorRed = Color(0xFFF87171);
  static const Color errorTextDark = Color(0xFFB42318);
  static const Color formErrorText = Color(0xFFFFB4AD);
  static const Color warningYellow = Color(0xFFDDBB6A);

  // Avatar colors
  static const Color avatarTeal = Color(0xFF256665);
  static const Color avatarTealCyan = Color(0xFF1E6A78);
  static const Color avatarVioletDeep = Color(0xFF5A3F8A);
  static const Color avatarBlueDeep = Color(0xFF2A5394);
  static const Color avatarSlateBlue = Color(0xFF284C62);
  static const Color avatarMauve = Color(0xFF8060A0);
  static const Color avatarSeaGreen = Color(0xFF4C7E84);
  static const Color avatarDeviceTeal = Color(0xFF24575D);

  static const primaryGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primaryButtonStart, primaryButtonEnd]);

  // Radii from cura.css
  static const double radiusPanel = 18;
  static const double radiusButton = 10;
  static const double radiusInput = 9;
  static const double radiusCard = 12;
  static const double minTargetStandard = 44;
  static const double minTargetLarge = 56;
}
