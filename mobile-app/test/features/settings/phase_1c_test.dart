import 'package:cura/app.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/accessibility/accessibility_state.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/app_colors.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/core/widgets/cura_bottom_nav_bar.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:cura/features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/setup_steps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const email = 'noor.settings@example.com';
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator(useMockData: true);
    await PrefsService.saveMockSession(
        id: 'cura_mock_user', name: 'Alex', email: email);
    await PrefsService.saveModePreferences(
        'demo.$email', const ModePreferences(mode: AppMode.normal).toMap());
  });
  tearDown(() => sl.reset());

  Future<void> open(WidgetTester tester,
      {String route = '/settings', bool contrast = false}) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(
            disableAnimations: true, highContrast: contrast);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    appRouter.go(route);
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester,
      {String route = '/settings'}) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() => sl.reset());
    await initServiceLocator(useMockData: true);
    await open(tester, route: route);
  }

  Future<void> choose(WidgetTester tester, String label, String next) async {
    await tapLabel(tester, label);
    await tester.tap(find.text(next).last);
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Accessibility draft previews changes, resets without saving and applies all preferences',
      (tester) async {
    await open(tester, route: '/accessibility');
    final access = sl<AccessibilityCubit>();
    final sliders = find.byType(Slider);
    expect(sliders, findsNWidgets(2));
    expect(tester.widget<Slider>(sliders.first).divisions, 5);
    expect(tester.widget<Slider>(sliders.last).divisions, 8);
    await tester
        .tapAt(tester.getTopRight(sliders.first) - const Offset(24, -24));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(sliders.first).value, 125);
    expect(access.state.textScale, 1);
    final sample = find.text('This is how your text will look.');
    expect(MediaQuery.textScalerOf(tester.element(sample)).scale(16), 20);
    await tapLabel(tester, 'Reset draft');
    expect(tester.widget<Slider>(sliders.first).value, 100);
    await tester.ensureVisible(sliders.first);
    await tester.pumpAndSettle();
    await tester
        .tapAt(tester.getTopRight(sliders.first) - const Offset(24, -24));
    await tester.tapAt(tester.getTopLeft(sliders.last) + const Offset(24, 24));
    await tester.pumpAndSettle();
    for (final label in [
      'High contrast',
      'Reduce motion',
      'Read page titles aloud',
      'Simplified navigation',
      'Large buttons'
    ]) {
      await tapLabel(tester, label);
    }
    expect(access.state, const AccessibilityState());
    await tapLabel(tester, 'Hear a sample');
    expect(find.text('Speech is unavailable.'), findsOneWidget);
    await tapLabel(tester, 'Apply settings');
    const expected = AccessibilityState(
        textScale: 1.25,
        highContrast: true,
        reduceMotion: true,
        voiceReadTitles: true,
        simpleNav: true,
        largeTargets: true,
        speechSpeed: .6);
    expect(access.state, expected);
    expect(find.text('Settings applied.'), findsOneWidget);
    await tapLabel(tester, 'Reset draft');
    expect(access.state, expected);
    await restart(tester, route: '/home');
    expect(sl<AccessibilityCubit>().state, expected);
    final bar = tester.widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar));
    expect(bar.minTargetHeight, 56);
    expect(bar.destinations.map((e) => e.id), ['home', 'voice', 'more']);
  });

  testWidgets(
      'Theme and locale selectors change the app and survive restoration',
      (tester) async {
    await open(tester);
    await choose(tester, 'System', 'Dark');
    expect(sl<ThemeCubit>().state, ThemeMode.dark);
    await choose(tester, 'Dark', 'Light');
    expect(sl<ThemeCubit>().state, ThemeMode.light);
    await choose(tester, 'English', 'العربية');
    expect(sl<LocaleCubit>().state.languageCode, 'ar');
    await restart(tester);
    final title = tester.element(find.text('الملف والإعدادات'));
    expect(Directionality.of(title), TextDirection.rtl);
    expect(Theme.of(title).brightness, Brightness.light);
    await choose(tester, 'فاتح', 'النظام');
    expect(sl<ThemeCubit>().state, ThemeMode.system);
    await choose(tester, 'العربية', 'English');
    expect(find.text('Save profile'), findsOneWidget);
  });

  testWidgets(
      'Profile validation, trim, session restoration and identity isolation',
      (tester) async {
    await open(tester);
    final session = sl<AuthSessionService>().capture();
    expect(find.text(email), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  ');
    await tapLabel(tester, 'Save profile');
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(PrefsService.mockUserName, 'Alex');
    await tester.enterText(find.byType(TextField), '  Noor  ');
    await tapLabel(tester, 'Save profile');
    expect(find.text('Profile updated for this session.'), findsOneWidget);
    expect(sl<AuthCubit>().state.user?.name, 'Noor');
    expect(sl<AuthSessionService>().isCurrent(session), isTrue);
    expect(PrefsService.mockUserEmail, email);
    await restart(tester);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Noor');
    expect(sl<ModeCubit>().state.selected, AppMode.normal);
  });

  testWidgets(
      'Privacy and settings share a revocable notification choice, mode link switches interface',
      (tester) async {
    await open(tester);
    await tapLabel(tester, 'Demo notification preference');
    expect(sl<ModeCubit>().state.preferences.allowed,
        {ConsentOption.notifications});
    await tapLabel(tester, 'Permissions & privacy');
    expect(find.byType(Checkbox), findsNWidgets(5));
    expect(
        tester.widgetList<Checkbox>(find.byType(Checkbox)).elementAt(1).value,
        isTrue);
    await tapLabel(tester, 'Notifications');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tapLabel(tester, 'Choose a mode');
    await tapLabel(tester, 'ADHD');
    await tapLabel(tester, 'Use this mode');
    expect(sl<ModeCubit>().state.selected, AppMode.adhd);
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
  });

  testWidgets(
      'More opens settings, cancellation keeps the session and confirmed logout clears it',
      (tester) async {
    await open(tester, route: '/home');
    await tapLabel(tester, 'More');
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Profile & settings');
    await tapLabel(tester, 'End demo session');
    await tapLabel(tester, 'Cancel');
    expect(sl<AuthSessionService>().isAuthenticated, isTrue);
    await tapLabel(tester, 'End demo session');
    await tapLabel(tester, 'Sign out');
    expect(find.text('Continue with demo'), findsOneWidget);
    expect(sl<AuthSessionService>().isAuthenticated, isFalse);
    expect(PrefsService.mockUserId, isNull);
    expect(await sl<AuthCubit>().updateDisplayName('Noor'), isFalse);
    await restart(tester);
    expect(find.text('Continue with demo'), findsOneWidget);
  });

  testWidgets(
      'Arabic narrow settings and preview honor system accessibility floors',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.7;
    await sl<LocaleCubit>().setArabic();
    await sl<ThemeCubit>().setDarkMode();
    await open(tester, contrast: true);
    expect(find.text('الملف والإعدادات'), findsOneWidget);
    await tapLabel(tester, 'إمكانية الوصول');
    final preview = tester.element(find.text('هكذا سيظهر النص.'));
    expect(Directionality.of(preview), TextDirection.rtl);
    expect(MediaQuery.textScalerOf(preview).scale(10), 17);
    expect(MediaQuery.disableAnimationsOf(preview), isTrue);
    expect(Theme.of(preview).colorScheme.outline, AppColors.darkText);
    await tapLabel(tester, 'استمع إلى عينة');
    expect(find.text('النطق غير متاح.'), findsOneWidget);
    await tapLabel(tester, 'تطبيق الإعدادات');
    expect(find.text('تم تطبيق الإعدادات.'), findsOneWidget);
  });

  testWidgets('A signed-out deep link cannot display the profile',
      (tester) async {
    await PrefsService.clearMockSession();
    await open(tester);
    expect(appRouter.state.uri.path, '/login');
    expect(appRouter.state.uri.queryParameters['from'], '/settings');
    expect(find.text(email), findsNothing);
    expect(find.text('Save profile'), findsNothing);
    await tester.enterText(find.byType(TextField).first, email);
    await tester.enterText(find.byType(TextField).last, 'demo1234');
    await tapLabel(tester, 'Continue with demo');
    expect(appRouter.state.uri.path, '/settings');
    expect(find.text('Save profile'), findsOneWidget);
    expect(find.text(email), findsOneWidget);
  });

  testWidgets(
      'More opens accessibility and settings exposes unavailable services without changing the session',
      (tester) async {
    await open(tester, route: '/home');
    final session = sl<AuthSessionService>().capture();
    await tapLabel(tester, 'More');
    await tester.drag(find.byType(ListView).last, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Accessibility');
    expect(find.byType(Slider), findsNWidgets(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    appRouter.go('/settings');
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Device management');
    expect(find.textContaining('biometric sign-in are unavailable'),
        findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Splash screen');
    await tapLabel(tester, 'Back to settings');
    expect(sl<AuthSessionService>().isCurrent(session), isTrue);
    expect(find.text('Profile & settings'), findsOneWidget);
  });
}
