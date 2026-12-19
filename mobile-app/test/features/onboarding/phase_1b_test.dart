import 'package:cura/app.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/router/bottom_navigation_handler.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/app_colors.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/core/widgets/cura_bottom_nav_bar.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:cura/features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:cura/features/onboarding/presentation/widgets/mode_style.dart';
import 'package:cura/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/setup_steps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const email = 'alex@example.com';
  Future<void> init() async {
    await initServiceLocator(useMockData: true);
    final access = sl<AccessibilityCubit>();
    await access.update(access.state.copyWith(reduceMotion: true));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await init();
  });
  tearDown(() => sl.reset());
  Future<void> signIn(WidgetTester tester, {String address = email}) async {
    await tester.enterText(find.byType(TextField).first, address);
    await tester.enterText(find.byType(TextField).last, 'demo1234');
    await tapLabel(tester, 'Continue with demo');
  }

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
  }

  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() => sl.reset());
    await init();
    await start(tester);
  }

  Future<void> savedUser() async {
    await PrefsService.saveMockSession(
        id: 'cura_mock_user', name: 'Alex', email: email);
  }

  testWidgets(
      'Registration resumes optional privacy and unfinished mode setup across restarts',
      (tester) async {
    await start(tester);
    await tapLabel(tester, 'Sign in demo');
    await tapLabel(tester, 'Create account');
    for (final (i, value) in ['Alex', email, 'demo1234', 'demo1234'].indexed) {
      await tester.enterText(find.byType(TextField).at(i), value);
    }
    await tapLabel(tester, 'I understand this is a local demo.');
    await tapLabel(tester, 'Continue with demo');
    expect(appRouter.state.uri.path, '/privacy');
    expect(find.byType(Checkbox), findsNWidgets(5));
    expect(
        tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .every((c) => c.value == false),
        isTrue);
    await restart(tester);
    expect(appRouter.state.uri.path, '/privacy');
    await tapLabel(tester, 'Continue to modes');
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
    await restart(tester);
    expect(appRouter.state.uri.path, '/modes');
    await chooseNormal(tester);
    await restart(tester);
    expect(appRouter.state.uri.path, '/home');
    expect(sl<ModeCubit>().state.selected, AppMode.normal);
  });

  testWidgets(
      'Consent persists, is revocable through More and stays isolated across logout',
      (tester) async {
    await savedUser();
    await start(tester);
    await chooseNormal(tester);
    await tapLabel(tester, 'Permissions & privacy');
    await tapLabel(tester, 'Location sharing');
    await tapLabel(tester, 'Data sharing consent');
    expect(sl<ModeCubit>().state.preferences.allowed,
        {ConsentOption.location, ConsentOption.sharing});
    await restart(tester);
    expect(sl<ModeCubit>().state.preferences.allowed,
        {ConsentOption.location, ConsentOption.sharing});
    await tapLabel(tester, 'More');
    final privacy = find.widgetWithText(ListTile, 'Permissions & privacy');
    await tester.drag(find.byType(ListView).last, const Offset(0, -240));
    await tester.pumpAndSettle();
    await tester.ensureVisible(privacy);
    await tester.tap(privacy);
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Location sharing');
    await tapLabel(tester, 'Data sharing consent');
    await restart(tester);
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
    await tapLabel(tester, 'Permissions & privacy');
    await tapLabel(tester, 'Bluetooth');
    await tester.ensureVisible(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(sl<ModeCubit>().state.selected, isNull);
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
    await signIn(tester, address: 'other@example.com');
    expect(appRouter.state.uri.path, '/modes');
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await signIn(tester);
    expect(appRouter.state.uri.path, '/home');
    expect(
        sl<ModeCubit>().state.preferences.allowed, {ConsentOption.bluetooth});
  });

  testWidgets(
      'Onboarding preview requires login, preserves confirmation and allows cancellation',
      (tester) async {
    await start(tester);
    for (final label in [
      'Get started',
      'Continue',
      'Continue',
      'Choose a mode',
      'ADHD',
      'Cancel'
    ]) {
      await tapLabel(tester, label);
    }
    expect(sl<ModeCubit>().state.selected, isNull);
    await tapLabel(tester, 'Caregiver');
    expect(find.textContaining('does not grant access'), findsOneWidget);
    await tapLabel(tester, 'Use this mode');
    expect(appRouter.state.uri.path, '/login');
    expect(sl<AuthSessionService>().isAuthenticated, isFalse);
    await signIn(tester);
    expect(sl<ModeCubit>().state.selected, AppMode.care);
    expect(sl<ModeCubit>().state.preferences.allowed, isEmpty);
    expect(appRouter.state.uri.path, '/home');
    expect(find.text('Location'), findsOneWidget);
    expect(sl<AuthCubit>().state.user?.id, 'cura_mock_user');
    await restart(tester);
    expect(sl<ModeCubit>().state.selected, AppMode.care);
  });

  testWidgets(
      'Four Figma tones, adaptive navigation, simple navigation and switching without session changes',
      (tester) async {
    await savedUser();
    await start(tester);
    final snapshot = sl<AuthSessionService>().capture();
    const bars = [
      ['home', 'voice', 'chat', 'more'],
      ['alz-home', 'family', 'sos', 'more'],
      ['current', 'planner', 'timer', 'more'],
      ['care-home', 'tracking', 'med-manage', 'more']
    ];
    for (final dark in [false, true]) {
      await sl<ThemeCubit>()
          .setThemeMode(dark ? ThemeMode.dark : ThemeMode.light);
      await tester.pumpAndSettle();
      final colors = dark
          ? [
              AppColors.darkMint,
              AppColors.darkCyan,
              AppColors.darkViolet,
              AppColors.darkBlue
            ]
          : [
              AppColors.lightMint,
              AppColors.lightCyan,
              AppColors.lightViolet,
              AppColors.lightBlue
            ];
      for (final mode in AppMode.values) {
        if (sl<ModeCubit>().state.selected != null) {
          await tapLabel(tester, 'Choose a mode');
        }
        final context = tester.element(find.byType(ModeTile).first);
        expect(mode.color(context), colors[mode.index]);
        final simplified = BottomNavigationHandler.primaryDestinations(
            mode: mode, simpleNav: true, l10n: AppLocalizations.of(context));
        expect(simplified.length, mode == AppMode.alz ? 4 : 3);
        await tapLabel(tester, mode.title(context));
        await tapLabel(tester, 'Use this mode');
        final bar =
            tester.widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar));
        expect(bar.accent, colors[mode.index]);
        expect(bar.destinations.map((item) => item.id), bars[mode.index]);
        expect(sl<AuthSessionService>().isCurrent(snapshot), isTrue);
      }
    }
  });

  testWidgets(
      'Arabic narrow layout respects contrast, larger system text, reduced motion and targets',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.7;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await savedUser();
    await sl<LocaleCubit>().setArabic();
    await sl<ThemeCubit>().setDarkMode();
    final access = sl<AccessibilityCubit>();
    await access.update(access.state
        .copyWith(largeTargets: true, highContrast: true, textScale: 1.25));
    await start(tester);
    final context = tester.element(find.text('اختيار الوضع'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).colorScheme.outline, AppColors.darkText);
    expect(MediaQuery.textScalerOf(context).scale(10), 17);
    expect(MediaQuery.disableAnimationsOf(context), isTrue);
    await tapLabel(tester, 'ألزهايمر');
    await tapLabel(tester, 'استخدم هذا الوضع');
    expect(
        tester
            .widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar))
            .minTargetHeight,
        56);
    await tapLabel(tester, 'الأذونات والخصوصية');
    await tapLabel(tester, 'الموافقة على مشاركة البيانات');
    expect(sl<ModeCubit>().state.preferences.allowed, {ConsentOption.sharing});
    await tapLabel(tester, 'متابعة إلى الأوضاع');
    expect(appRouter.state.uri.path, '/modes');
  });

  test('Unrecognized mode and malformed consent values cannot grant anything',
      () {
    final prefs = ModePreferences.fromMap({
      'mode': 'administrator',
      'allowed': [true, 1, 'unknown']
    });
    expect(prefs.mode, isNull);
    expect(prefs.allowed, isEmpty);
  });

  testWidgets(
      'Signed-out users cannot view privacy or bypass registration via Home',
      (tester) async {
    appRouter.go('/privacy');
    await start(tester);
    expect(appRouter.state.uri.path, '/login');
    expect(find.byType(Checkbox), findsNothing);
    final auth = sl<AuthCubit>();
    final register =
        auth.register(name: 'Alex', email: email, password: 'demo1234');
    await tester.pump(const Duration(milliseconds: 200));
    await register;
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/privacy');
    appRouter.go('/home');
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/privacy');
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/login');
    await signIn(tester);
    expect(appRouter.state.uri.path, '/privacy');
  });

  testWidgets(
      'Arabic light confirmation updates the interface in More without logging out',
      (tester) async {
    await savedUser();
    await sl<LocaleCubit>().setArabic();
    await sl<ThemeCubit>().setLightMode();
    await start(tester);
    await tapLabel(tester, 'عادي');
    await tapLabel(tester, 'استخدم هذا الوضع');
    final bar = find.byType(CuraBottomNavBar);
    final l10n = AppLocalizations.of(tester.element(bar));
    await tapLabel(tester, l10n.more);
    await tester.tap(find.widgetWithText(ListTile, l10n.navModes));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'تشتت الانتباه');
    await tapLabel(tester, 'استخدم هذا الوضع');
    expect(tester.widget<CuraBottomNavBar>(bar).accent, AppColors.lightViolet);
    expect(find.text(l10n.navTimer), findsOneWidget);
    expect(sl<AuthSessionService>().isAuthenticated, isTrue);
  });
}
