import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/accessibility/accessibility_state.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    PrefsService.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();
  });

  group('ThemeCubit', () {
    test('persists and restores theme mode', () async {
      final cubit = ThemeCubit();
      expect(cubit.state, ThemeMode.system);

      await cubit.setLightMode();
      expect(cubit.state, ThemeMode.light);
      expect(PrefsService.themeMode, 'light');

      await cubit.setDarkMode();
      expect(cubit.state, ThemeMode.dark);
      expect(PrefsService.themeMode, 'dark');
      await cubit.close();
    });
  });

  group('LocaleCubit', () {
    test('persists and restores EN/AR locale', () async {
      final cubit = LocaleCubit();
      expect(cubit.state.languageCode, 'en');

      await cubit.setArabic();
      expect(cubit.state.languageCode, 'ar');
      expect(PrefsService.language, 'ar');

      await cubit.setEnglish();
      expect(cubit.state.languageCode, 'en');
      await cubit.close();
    });
  });

  group('AccessibilityCubit', () {
    test('clamps and persists accessibility preferences', () async {
      final cubit = AccessibilityCubit();
      await cubit.update(
        const AccessibilityState(
          textScale: 2.0,
          highContrast: true,
          reduceMotion: true,
          voiceReadTitles: true,
          speechSpeed: 0.2,
          simpleNav: true,
          largeTargets: true,
        ),
      );

      expect(cubit.state.textScale, 1.25);
      expect(cubit.state.speechSpeed, 0.6);
      expect(cubit.state.highContrast, isTrue);
      expect(cubit.state.minTouchTarget, 56.0);
      expect(PrefsService.accessHighContrast, isTrue);
      expect(PrefsService.accessLargeTargets, isTrue);
      await cubit.close();
    });
  });
}
