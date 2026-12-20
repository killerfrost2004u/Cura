import 'package:cura/features/adhd/presentation/cubit/adhd_cubit.dart';
import 'package:cura/features/focus/presentation/focus_cubit.dart';
import 'package:cura/features/focus/domain/focus_timer.dart';
import 'package:cura/features/mood_tracking/data/local_check_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cura/app.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/router/route_names.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/core/widgets/cura_bottom_nav_bar.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:cura/features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../support/setup_steps.dart';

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

  testWidgets(
      'standard navigation and focus slider reset without starting a task',
      (t) async {
    await open(t);
    await tapLabel(t, 'Start task');
    await tapLabel(t, 'Timer');
    expect(path(), '/timer');
    expect(find.text('25:00'), findsOneWidget);
    final slider = t.widget<Slider>(find.byType(Slider));
    expect([slider.min, slider.max, slider.divisions], [1, 90, 89]);
    await tapLabel(t, 'Start');
    expect(find.text('Pause'), findsOneWidget);
    await tapLabel(t, 'Short break');
    expect(find.text('05:00'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    await tapLabel(t, 'Focus');
    await t.ensureVisible(find.byType(Slider));
    await t.tap(find.byType(Slider));
    await t.pumpAndSettle();
    expect(find.text('25:00'), findsNothing);
    await tapLabel(t, 'More');
    for (final title in [
      'Current task',
      'Task planner',
      'Timer',
      'Daily progress',
      'Focus levels',
      'Mood check-in',
      'Brain dump'
    ]) {
      expect(find.text(title), findsWidgets);
    }
    await tapLabel(t, 'Daily progress');
    expect(path(), '/progress');
  });
  testWidgets('normal shortcut and restrictions on protected links', (t) async {
    await open(t);
    await sl<ModeCubit>().select(AppMode.normal);
    await t.pumpAndSettle();
    await tapLabel(t, 'Focus timer');
    expect(path(), '/timer');
    expect(find.text('25:00'), findsOneWidget);
    for (final route in ['/progress', '/focus', '/mood']) {
      expect(RouteNames.isSafeInternalRedirect(route), isTrue);
      appRouter.go(route);
      await t.pumpAndSettle();
      expect(path(), '/home');
    }
    await sl<ModeCubit>().select(AppMode.care);
    appRouter.go('/timer');
    await t.pumpAndSettle();
    expect(path(), '/home');
    expect(RouteNames.isSafeInternalRedirect('/timer'), isTrue);
    expect(RouteNames.isSafeInternalRedirect('//host/timer'), isFalse);
  });
  for (final focus in [true, false]) {
    testWidgets(
        'check-in options, failed save, language change and retry focus=$focus',
        (t) async {
      await open(t, route: focus ? '/focus' : '/mood');
      expect(find.text('No check-ins yet.'), findsOneWidget);
      expect(find.text('Choose an option to save.'), findsOneWidget);
      final options = focus
          ? ['Light', 'Steady', 'Deep']
          : ['Struggling', 'Low', 'Okay', 'Good', 'Great'];
      for (final label in options) {
        expect(find.text(label), findsOneWidget);
      }
      await tapLabel(t, options.last);
      const note = 'one\nاثنان';
      await t.enterText(find.byType(TextField), note);
      final db = sl<FlutterSecureStorage>();
      const key = LocalCheckRepository.key;
      final raw = await db.read(key: key);
      await db.write(key: key, value: 'broken');
      await tapLabel(t, 'Save check-in');
      expect(find.textContaining('Couldn’t load'), findsOneWidget);
      expect(await db.read(key: key), 'broken');
      await sl<LocaleCubit>().setArabic();
      await t.pumpAndSettle();
      expect(find.text(note), findsOneWidget);
      await db.write(key: key, value: raw);
      await tapLabel(t, 'احفظ التسجيل');
      expect(find.text('تم حفظ التسجيل'), findsOneWidget);
      expect(find.text(focus ? 'عميق' : 'ممتاز'), findsNWidgets(2));
      expect(find.text(note), findsOneWidget);
      appRouter.go(focus ? '/mood' : '/focus');
      await t.pumpAndSettle();
      expect(find.text(note), findsNothing);
    });
  }
  testWidgets(
      'all-time progress reacts to completion undo deletion and deadline',
      (t) async {
    var clock = 1700000000000;
    final repository = sl<FocusRepository>();
    await sl.unregister<ManageTimer>();
    sl.registerSingleton(ManageTimer(repository, () => clock));
    await open(t, route: '/progress');
    expect(find.textContaining('All time'), findsOneWidget);
    final context = t.element(find.byType(LinearProgressIndicator));
    final tasks = context.read<AdhdCubit>();
    final timer = context.read<FocusCubit>();
    Future<void> change(String id, String expected,
        {bool delete = false}) async {
      await tasks.submit(tasks.actions.changeTask(id, delete: delete));
      await t.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    }

    await change('t1', '1 / 2 · 50%');
    await change('t1', '0 / 2 · 0%');
    await change('t1', '0 / 1 · 0%', delete: true);
    await change('t2', '0 / 0 · 0%', delete: true);
    await timer.toggle();
    clock += 86400000;
    timer.tick();
    await t.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });
  testWidgets(
      'Arabic dark simplified navigation high contrast reduced motion large targets',
      (t) async {
    await open(t, ar: true);
    expect(
        t
            .widget<CuraBottomNavBar>(find.byType(CuraBottomNavBar))
            .destinations
            .map((d) => d.id),
        ['current', 'planner', 'more']);
    await tapLabel(t, 'المزيد');
    await tapLabel(t, 'مستويات التركيز');
    expect(path(), '/focus');
    for (final route in ['/timer', '/progress', '/mood']) {
      appRouter.go(route);
      await t.pumpAndSettle();
      expect(path(), route);
      expect(t.takeException(), isNull);
    }
    t.view.viewInsets = const FakeViewPadding(bottom: 240);
    await t.enterText(find.byType(TextField), 'سطر\nآخر');
    await t.pumpAndSettle();
    expect(Directionality.of(t.element(find.byType(TextField))),
        TextDirection.rtl);
    expect(t.takeException(), isNull);
  });
}
