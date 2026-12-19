import 'support/setup_steps.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/app.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/constants/app_colors.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/route_names.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/app_theme_colors.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    PrefsService.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator(useMockData: true);
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> openLogin(WidgetTester tester) async {
    // Phase 1A made Splash interactive and added a repeating orb animation.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign in demo'));
    await tester.tap(find.text('Sign in demo'));
    await tester.pumpAndSettle();
  }

  test('only registered protected routes can resume after login', () {
    expect(RouteNames.isSafeInternalRedirect('/home?tab=1'), isTrue);
    for (final path in ['/', '/login', '/register', '//host', '/missing']) {
      expect(RouteNames.isSafeInternalRedirect(path), isFalse);
    }
  });

  testWidgets('cold start restores the saved mock user', (tester) async {
    await PrefsService.saveMockSession(
      id: 'cura_mock_user',
      name: 'Alex',
      email: 'alex@example.com',
    );
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
    await chooseNormal(tester);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('live locale, theme and contrast reach the login form',
      (tester) async {
    await sl<ThemeCubit>().setLightMode();
    await openLogin(tester);
    BuildContext form() => tester.element(find.byType(TextField).first);
    expect(Directionality.of(form()), TextDirection.ltr);
    expect(form().curaLine, AppColors.lightLine);
    expect(Theme.of(form()).textTheme.bodyLarge?.fontFamily, 'Inter');

    await sl<LocaleCubit>().setArabic();
    await sl<ThemeCubit>().setDarkMode();
    final access = sl<AccessibilityCubit>();
    await access.update(access.state.copyWith(highContrast: true));
    await tester.pumpAndSettle();
    expect(Directionality.of(form()), TextDirection.rtl);
    expect(form().curaLine, AppColors.darkText);
    expect(form().curaMuted, AppColors.darkText);
    expect(Theme.of(form()).textTheme.bodyLarge?.fontFamily,
        'IBM Plex Sans Arabic');
  });

  testWidgets('unauthenticated startup allows navigation from Splash to Login',
      (tester) async {
    await openLogin(tester);

    expect(find.text('Continue with demo'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('already-authenticated session avoids SplashScreen hang',
      (tester) async {
    await PrefsService.saveMockSession(
      id: 'cura_mock_user',
      name: 'Alex',
      email: 'alex@example.com',
    );
    await sl<AuthCubit>().checkSession();

    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
    await chooseNormal(tester);

    expect(find.text('Your day, made easier'), findsOneWidget);
  });

  testWidgets('login navigates to Home and logout redirects back to Login',
      (tester) async {
    await openLogin(tester);

    await tester.enterText(find.byType(TextField).at(0), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.text('Continue with demo'));
    await tester.pumpAndSettle();
    await chooseNormal(tester);

    expect(find.text('Your day, made easier'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('Continue with demo'), findsOneWidget);
  });

  testWidgets('Protected link waits for authentication and resumes its query',
      (tester) async {
    await sl<AccessibilityCubit>()
        .update(sl<AccessibilityCubit>().state.copyWith(reduceMotion: true));
    appRouter.go('/home?tab=1');
    await tester.pumpWidget(const CuraApp());
    expect(find.byIcon(Icons.logout), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Continue with demo'), findsOneWidget);
    expect(appRouter.state.uri.queryParameters['from'], '/home?tab=1');
    await tester.enterText(find.byType(TextField).first, 'alex@example.com');
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.text('Continue with demo'));
    await tester.pumpAndSettle();
    await chooseNormal(tester);
    expect(appRouter.state.uri.toString(), '/home?tab=1');
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });
}
