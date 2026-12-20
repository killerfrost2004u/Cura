import 'package:cura/app.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/router/route_names.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/core/widgets/cura_bottom_nav_bar.dart';
import 'package:cura/features/adhd/data/datasources/local_adhd_source.dart';
import 'package:cura/features/adhd/presentation/screens/current_task_screen.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:cura/features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/setup_steps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const email = 'adhd@example.com';
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator(useMockData: true);
    await PrefsService.saveMockSession(
        id: 'cura_mock_user', name: 'Alex', email: email);
    await PrefsService.saveModePreferences(
        'demo.$email', const ModePreferences(mode: AppMode.adhd).toMap());
  });
  tearDown(() => sl.reset());
  String path() =>
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation;
  Future<void> open(WidgetTester t,
      {String route = '/home', bool ar = false}) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true, highContrast: ar);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    if (ar) {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 800);
      t.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(t.view.reset);
      await sl<LocaleCubit>().setArabic();
      await sl<ThemeCubit>().setDarkMode();
      final access = sl<AccessibilityCubit>();
      await access.update(access.state.copyWith(
          largeTargets: true,
          highContrast: true,
          reduceMotion: true,
          simpleNav: true));
    } else {
      await sl<ThemeCubit>().setLightMode();
    }
    appRouter.go(route);
    await t.pumpWidget(const CuraApp());
    await t.pumpAndSettle();
  }

  testWidgets('ADHD landing, task-only running state, completion and undo',
      (t) async {
    await open(t);
    expect(find.byType(CurrentTaskScreen), findsOneWidget);
    expect(find.text('Plan the week ahead'), findsOneWidget);
    expect(
        t
            .widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar))
            .destinations
            .map((d) => d.id),
        ['current', 'planner', 'timer', 'more']);
    await tapLabel(t, 'Start task');
    expect(path(), '/home');
    await tapLabel(t, 'Pause task');
    await tapLabel(t, 'Complete task');
    expect(find.text('Organize desk'), findsOneWidget);
    await tapLabel(t, 'Complete task');
    expect(find.text('You’re all caught up'), findsOneWidget);
    expect(find.text('2 / 2 tasks completed'), findsOneWidget);
    await tapLabel(t, 'Plan');
    expect(path(), '/planner');
    await t.tap(find.text('Undo').first);
    await t.pumpAndSettle();
    await tapLabel(t, 'Current task');
    expect(find.text('1 / 2 tasks completed'), findsOneWidget);
  });
  testWidgets('editor validates, adds, edits and deletes with sample steps',
      (t) async {
    await open(t, route: '/planner');
    await tapLabel(t, 'Add');
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(1), '241');
    await tapLabel(t, 'Save');
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.textContaining('whole number'), findsOneWidget);
    await t.enterText(fields.first, '  Draw  ');
    await t.enterText(fields.at(1), '240');
    await tapLabel(t, 'Use sample breakdown');
    await tapLabel(t, 'Save');
    expect(find.text('Draw'), findsOneWidget);
    expect(find.textContaining('Gather what you need'), findsOneWidget);
    await t.tap(find.text('Edit').first);
    await t.pumpAndSettle();
    await t.enterText(fields.first, 'Sketch');
    await tapLabel(t, 'Save');
    expect(find.text('Sketch'), findsOneWidget);
    await t.tap(find.text('Edit').first);
    await t.pumpAndSettle();
    await tapLabel(t, 'Delete');
    expect(find.text('Sketch'), findsNothing);
  });
  testWidgets(
      'More, blank validation, sample capture and conversion navigation',
      (t) async {
    await open(t);
    await tapLabel(t, 'More');
    await tapLabel(t, 'Brain dump');
    expect(path(), '/brain');
    await tapLabel(t, 'Capture thought');
    expect(find.text('Enter a thought.'), findsOneWidget);
    await tapLabel(t, 'Use voice sample');
    await tapLabel(t, 'Capture thought');
    expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    await tapLabel(t, 'Turn into task');
    expect(path(), '/planner');
    expect(find.text('Plan a quiet afternoon'), findsOneWidget);
    appRouter.pop();
    await t.pumpAndSettle();
    expect(find.text('Turn into task'), findsNothing);
  });
  testWidgets(
      'failed thought save keeps input and supports retry after recovery',
      (t) async {
    await open(t, route: '/brain');
    final db = sl<FlutterSecureStorage>();
    final original = await db.read(key: LocalAdhdSource.key);
    await db.write(key: LocalAdhdSource.key, value: 'broken');
    await t.enterText(find.byType(TextField), 'first\nsecond');
    await tapLabel(t, 'Capture thought');
    expect(find.textContaining('Couldn’t save'), findsOneWidget);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text,
        'first\nsecond');
    await db.write(key: LocalAdhdSource.key, value: original);
    await tapLabel(t, 'Capture thought');
    expect(find.text('Turn into task'), findsOneWidget);
  });
  testWidgets('corrupt load can retry without losing original data', (t) async {
    final db = sl<FlutterSecureStorage>();
    await db.write(key: LocalAdhdSource.key, value: 'broken');
    await open(t);
    expect(find.textContaining('Couldn’t load'), findsOneWidget);
    await db.delete(key: LocalAdhdSource.key);
    await tapLabel(t, 'Retry');
    expect(find.text('Start task'), findsOneWidget);
  });
  testWidgets(
      'mode guards reject cross-mode links and preserve safe login redirect',
      (t) async {
    await open(t, route: '/brain');
    expect(path(), '/brain');
    appRouter.go('/reminders');
    await t.pumpAndSettle();
    expect(path(), '/home');
    await sl<ModeCubit>().select(AppMode.normal);
    await t.pumpAndSettle();
    for (final route in ['/planner', '/brain']) {
      expect(RouteNames.isSafeInternalRedirect(route), true);
      appRouter.go(route);
      await t.pumpAndSettle();
      expect(path(), '/home');
    }
    expect(RouteNames.isSafeInternalRedirect('//evil/brain'), false);
    appRouter.go('/reminders');
    await t.pumpAndSettle();
    expect(path(), '/reminders');
    await sl<AuthCubit>().logout();
    await t.pumpAndSettle();
    appRouter.go('/brain');
    await t.pumpAndSettle();
    expect(path(), '/login');
    expect(
        appRouter
            .routerDelegate.currentConfiguration.uri.queryParameters['from'],
        '/brain');
  });
  testWidgets(
      'Arabic RTL dark simplified navigation, 180% text, large controls and editor',
      (t) async {
    await open(t, ar: true);
    final bar = t.widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar));
    expect(bar.destinations.map((d) => d.id), ['current', 'planner', 'more']);
    expect(bar.minTargetHeight, 56);
    expect(Directionality.of(t.element(find.byType(CurrentTaskScreen))),
        TextDirection.rtl);
    expect(find.text('خطط للأسبوع القادم'), findsOneWidget);
    await tapLabel(t, 'التخطيط');
    await tapLabel(t, 'إضافة');
    await t.enterText(find.byType(TextFormField).first, 'مهمة');
    await t.enterText(find.byType(TextFormField).at(1), '٢٥');
    await tapLabel(t, 'استخدم تقسيمًا تجريبيًا');
    await tapLabel(t, 'حفظ');
    expect(find.textContaining('جهّز ما تحتاج إليه'), findsOneWidget);
    await tapLabel(t, 'المزيد');
    await tapLabel(t, 'تدوين الأفكار');
    await tapLabel(t, 'استخدام عينة صوتية');
    await tapLabel(t, 'احفظ الفكرة');
    expect(find.text('خطط لظهيرة هادئة'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('planner deep link resumes after privacy and ADHD selection',
      (t) async {
    await PrefsService.saveModePreferences(
        'demo.$email', const ModePreferences(reviewPrivacy: true).toMap());
    await open(t, route: '/planner');
    expect(path(), '/privacy');
    await tapLabel(t, 'Continue to modes');
    expect(path(), '/modes');
    await tapLabel(t, 'ADHD');
    await tapLabel(t, 'Use this mode');
    expect(path(), '/planner');
    expect(find.text('Plan the week ahead'), findsOneWidget);
  });
  testWidgets(
      'editor keeps draft and retries after storage failure with keyboard insets',
      (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 640);
    addTearDown(t.view.reset);
    await open(t, route: '/planner');
    final db = sl<FlutterSecureStorage>();
    final original = await db.read(key: LocalAdhdSource.key);
    await tapLabel(t, 'Add');
    t.view.viewInsets = const FakeViewPadding(bottom: 240);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Retained');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Save'));
    await t.pumpAndSettle();
    expect(t.getBottomLeft(find.text('Save')).dy, lessThanOrEqualTo(400));
    await db.write(key: LocalAdhdSource.key, value: 'broken');
    await tapLabel(t, 'Save');
    expect(find.text('Retained'), findsOneWidget);
    expect(find.textContaining('Couldn’t save'), findsWidgets);
    await db.write(key: LocalAdhdSource.key, value: original);
    await tapLabel(t, 'Save');
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Retained'), findsOneWidget);
  });
  testWidgets('switching locale preserves draft and stored user text',
      (t) async {
    await open(t, route: '/brain');
    await t.enterText(find.byType(TextField), 'My draft');
    await sl<LocaleCubit>().setArabic();
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text,
        'My draft');
    await tapLabel(t, 'احفظ الفكرة');
    expect(find.text('My draft'), findsOneWidget);
  });
}
