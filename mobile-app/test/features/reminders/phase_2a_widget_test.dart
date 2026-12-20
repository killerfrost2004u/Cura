import 'package:cura/app.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:cura/features/reminders/presentation/widgets/plan_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/setup_steps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator(useMockData: true);
    const email = 'planner@example.com';
    await PrefsService.saveMockSession(
        id: 'cura_mock_user', name: 'Alex', email: email);
    await PrefsService.saveModePreferences(
        'demo.$email', const ModePreferences(mode: AppMode.normal).toMap());
  });
  tearDown(() => sl.reset());

  Future<void> open(WidgetTester t, {bool arabic = false}) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(
            disableAnimations: true, highContrast: arabic);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    if (arabic) {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 800);
      addTearDown(t.view.reset);
      t.platformDispatcher.textScaleFactorTestValue = 1.8;
      await sl<LocaleCubit>().setArabic();
      await sl<ThemeCubit>().setDarkMode();
    } else {
      await sl<ThemeCubit>().setLightMode();
    }
    appRouter.go('/home');
    await t.pumpWidget(const CuraApp());
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> back(WidgetTester t) => press(t, find.byType(BackButton));

  testWidgets(
      'Light dashboard opens shortcuts, persists order and hides removed favorites',
      (t) async {
    await open(t);
    expect(Theme.of(t.element(find.byType(PlanPage))).brightness,
        Brightness.light);
    await tapLabel(t, 'Customize');
    await press(t, find.byTooltip('Move up Focus timer'));
    await press(t, find.text('Remove favorite').last);
    await back(t);
    expect(find.text('App control'), findsNothing);
    expect(t.getTopLeft(find.text('Focus timer')).dx,
        lessThan(t.getTopLeft(find.text('Set a reminder')).dx));
    await tapLabel(t, 'Set a reminder');
    expect(find.text('All categories'), findsOneWidget);
    await tapLabel(t, 'Add');
    await tapLabel(t, 'Save');
    expect(find.text('Enter a name.'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), 'Pack bag');
    await tapLabel(t, 'Save');
    expect(find.text('Pack bag'), findsOneWidget);
    await back(t);
    await press(t, find.byTooltip('Notifications'));
    expect(find.text('Pack bag'), findsOneWidget);
    await tapLabel(t, 'Mark all as read');
    await tapLabel(t, 'All');
    await press(t, find.text('Unread').last);
    expect(find.text('No matching notifications.'), findsOneWidget);
  });

  testWidgets(
      'Dashboard schedule opens today and creates an event on the selected day',
      (t) async {
    await open(t);
    await press(t, find.byTooltip('Open schedule'));
    expect(find.text('Morning check-in'), findsOneWidget);
    await press(t, find.byTooltip('Next day'));
    expect(find.text('Nothing scheduled here yet.'), findsOneWidget);
    await tapLabel(t, 'Add');
    await t.enterText(find.byType(TextFormField), 'Visit');
    await tapLabel(t, 'Save');
    expect(find.text('Visit'), findsOneWidget);
    await press(t, find.byTooltip('Previous day'));
    expect(find.text('Visit'), findsNothing);
    expect(find.text('Morning check-in'), findsOneWidget);
  });

  testWidgets(
      'Arabic dark high contrast, large text and reduced motion across all five screens',
      (t) async {
    await open(t, arabic: true);
    for (final pair in const {
      '/home': 'لمحة عن اليوم',
      '/actions': 'إزالة من المفضلة',
      '/schedule': 'متابعة الصباح',
      '/notifications': 'تمييز الكل كمقروء',
      '/reminders': 'موعد دواء الصباح'
    }.entries) {
      appRouter.go(pair.key);
      await t.pumpAndSettle();
      expect(find.text(pair.value), findsWidgets);
      final c = t.element(find.byType(PlanPage));
      expect(Directionality.of(c), TextDirection.rtl);
      expect(Theme.of(c).brightness, Brightness.dark);
      expect(MediaQuery.highContrastOf(c), isTrue);
      expect(MediaQuery.disableAnimationsOf(c), isTrue);
      expect(MediaQuery.textScalerOf(c).scale(10), 18);
      expect(t.takeException(), isNull);
    }
    await tapLabel(t, 'إضافة');
    expect(find.text('تعديل التفاصيل'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
