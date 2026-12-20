import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:cura/core/widgets/cura_orb.dart';
import 'package:cura/core/constants/voice_assistant_status.dart';
import 'package:cura/app.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/localization/locale_cubit.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/core/theme/theme_cubit.dart';
import 'package:cura/features/onboarding/domain/entities/app_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cura/core/accessibility/accessibility_cubit.dart';
import 'package:cura/core/widgets/normal_page.dart';
import 'package:cura/core/widgets/cura_wave.dart';
import 'package:cura/features/reminders/presentation/cubit/planner_cubit.dart';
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
      'Chat retries retained prompt, updates planner count and resets across navigation',
      (t) async {
    await open(t);
    await tapLabel(t, 'Chat');
    expect(find.text('Scripted responses'), findsOneWidget);
    expect(Theme.of(t.element(find.byType(NormalPage))).brightness,
        Brightness.light);
    final send = find.byTooltip('Send message');
    await t.enterText(find.byType(TextField), '   ');
    await t.pump();
    expect(
        t.widget<IconButton>(find.byType(IconButton).last).onPressed, isNull);
    await tapLabel(t, 'My schedule');
    await tapLabel(t, 'Simulate unavailable service');
    await press(t, send);
    await t.pump(const Duration(milliseconds: 650));
    await t.pumpAndSettle();
    expect(find.textContaining('Demo reply failed'), findsOneWidget);
    expect(find.text('What’s on my schedule?'), findsOneWidget);
    await tapLabel(t, 'Simulate unavailable service');
    await press(t, send);
    await t.pump(const Duration(milliseconds: 650));
    await t.pumpAndSettle();
    expect(find.textContaining('2 open reminders'), findsOneWidget);
    final planner = t.element(find.byType(NormalPage)).read<PlannerCubit>();
    await planner.complete(planner.state.plan!.entries.first);
    await t.pumpAndSettle();
    expect(find.textContaining('one open reminder'), findsOneWidget);
    await back(t);
    await tapLabel(t, 'AI chat');
    expect(find.textContaining('one open reminder'), findsOneWidget);
    await tapLabel(t, 'New conversation');
    expect(find.textContaining('open reminder'), findsNothing);
  });
  testWidgets('Dashboard launches voice demo, stop, outcome retry and mute',
      (t) async {
    await open(t);
    await tapLabel(t, 'Talk to CURA');
    await tapLabel(t, 'Start demo');
    expect(find.text('Listening'), findsOneWidget);
    expect(t.widget<CuraWave>(find.byType(CuraWave)).active, isTrue);
    await tapLabel(t, 'Stop');
    expect(find.text('Ready to assist'), findsOneWidget);
    await tapLabel(t, 'Success');
    await press(t, find.text('Error').last);
    await tapLabel(t, 'Start demo');
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    await tapLabel(t, 'Mute');
    expect(find.text('Unmute'), findsOneWidget);
    await back(t);
    await tapLabel(t, 'Voice');
    expect(find.text('Ready to assist'), findsOneWidget);
  });
  testWidgets(
      'App shortcut searches commands, filters and opens the existing schedule',
      (t) async {
    await open(t);
    await tapLabel(t, 'App control');
    final search = find.byType(TextField);
    await t.enterText(search, 'no matches');
    await t.pumpAndSettle();
    expect(find.text('No matching apps.'), findsOneWidget);
    await t.enterText(search, 'play MUSIC');
    await t.pumpAndSettle();
    await tapLabel(t, 'Test command');
    expect(find.textContaining('No command was sent'), findsOneWidget);
    await t.enterText(search, '');
    await t.pumpAndSettle();
    await tapLabel(t, 'All');
    await press(t, find.text('Utilities').last);
    expect(find.text('Spotify'), findsNothing);
    await press(t, find.text('Open preview').last);
    expect(
        find.textContaining('device preview is unavailable'), findsOneWidget);
    await press(t, find.text('Open preview').first);
    expect(find.text('Morning check-in'), findsOneWidget);
  });
  testWidgets('Simple navigation exposes Chat and App control in More',
      (t) async {
    final a = sl<AccessibilityCubit>();
    await a.update(a.state.copyWith(simpleNav: true, largeTargets: true));
    await open(t);
    expect(find.text('Chat'), findsNothing);
    await tapLabel(t, 'More');
    await t.scrollUntilVisible(find.text('Chat'), 140,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first);
    await tapLabel(t, 'Chat');
    expect(find.text('New conversation'), findsOneWidget);
    await tapLabel(t, 'More');
    await t.scrollUntilVisible(find.text('App control'), 140,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first);
    await tapLabel(t, 'App control');
    expect(find.text('Spotify'), findsOneWidget);
  });
  testWidgets(
      'Arabic dark RTL at 180% with high contrast, reduced motion and keyboard',
      (t) async {
    await open(t, arabic: true);
    for (final pair in const {
      '/apps': 'الخرائط',
      '/voice': 'ابدأ التجربة',
      '/chat': 'محادثة جديدة'
    }.entries) {
      appRouter.go(pair.key);
      await t.pumpAndSettle();
      expect(find.text(pair.value), findsOneWidget);
      final context = t.element(find.byType(NormalPage));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(MediaQuery.highContrastOf(context), isTrue);
      expect(MediaQuery.disableAnimationsOf(context), isTrue);
      expect(t.takeException(), isNull);
    }
    await tapLabel(t, 'استخدام عينة صوتية');
    t.view.viewInsets = const FakeViewPadding(bottom: 320);
    await t.pumpAndSettle();
    await press(t, find.byTooltip('إرسال الرسالة'));
    await t.pump(const Duration(milliseconds: 650));
    await t.pumpAndSettle();
    expect(find.textContaining('تذكيران'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'Protected destinations redirect outside Normal Mode and after logout',
      (t) async {
    await open(t);
    await sl<ModeCubit>().select(AppMode.adhd);
    await t.pumpAndSettle();
    for (final route in ['/chat', '/voice', '/apps']) {
      appRouter.go(route);
      await t.pumpAndSettle();
      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/home');
    }
    await sl<ModeCubit>().select(AppMode.normal);
    await t.pumpAndSettle();
    appRouter.go('/chat');
    await t.pumpAndSettle();
    await tapLabel(t, 'My schedule');
    await press(t, find.byTooltip('Send message'));
    await sl<AuthCubit>().logout();
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/login');
    expect(find.textContaining('Demo reply:'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'Orb and wave animate and stop under reduced motion in every state',
      (t) async {
    for (final status in VoiceAssistantStatus.values) {
      for (final reduced in [false, true]) {
        await t.pumpWidget(MaterialApp(
            home: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: Column(children: [
                  CuraOrb(200, state: status),
                  CuraWave(
                      active: status == VoiceAssistantStatus.listening ||
                          status == VoiceAssistantStatus.speaking)
                ]))));
        await t.pump(const Duration(milliseconds: 200));
        if (reduced) expect(t.binding.transientCallbackCount, 0);
        expect(t.takeException(), isNull);
      }
    }
  });
}
