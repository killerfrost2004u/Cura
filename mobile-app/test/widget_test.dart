import 'support/setup_steps.dart';
import 'package:cura/app.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/auth/presentation/cubit/auth_state.dart';
import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/router/app_router.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/features/auth/domain/usecases/get_current_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });
  tearDown(() => sl.reset());

  Future<void> start(WidgetTester tester, {bool arabic = false}) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    tester.platformDispatcher.localesTestValue = [Locale(arabic ? 'ar' : 'en')];
    tester.platformDispatcher.platformBrightnessTestValue =
        arabic ? Brightness.dark : Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
    appRouter.go('/');
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final button = find.text(label);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, List<String> values) async {
    for (final (i, value) in values.indexed) {
      await tester.enterText(find.byType(TextFormField).at(i), value);
    }
  }

  test('Failed mock login clears loading and allows retry', () async {
    final auth = sl<AuthCubit>();
    addTearDown(auth.close);
    final attempt = auth.login(email: 'bad', password: 'invalid');
    expect(auth.state.status, AuthStatus.loading);
    await attempt;
    expect(auth.state.status, AuthStatus.failure);
    expect(sl<AuthSessionService>().isAuthenticated, isFalse);
    await auth.login(email: 'demo@example.com', password: '12345678');
    expect(auth.state.status, AuthStatus.authenticated);
  });

  testWidgets('Restored mock session opens the existing home screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'cura.demo.session':
          '{"id":"cura_mock_user","name":"Alex","email":"alex@example.com"}'
    });
    await tester.pumpWidget(const CuraApp());
    await tester.pumpAndSettle();
    await chooseNormal(tester);
    expect(find.byTooltip('Sign out'), findsOneWidget);
    expect(sl<AuthSessionService>().currentUid, 'cura_mock_user');
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Tour, validation, password reveal, recovery preview, login and logout',
      (tester) async {
    await start(tester);
    await tap(tester, 'Get started');
    await tap(tester, 'Continue');
    await tap(tester, 'Previous');
    expect(find.text('Care that adapts'), findsOneWidget);
    await tap(tester, 'Continue');
    await tap(tester, 'Continue');
    await tap(tester, 'Sign in');
    await tap(tester, 'Continue with demo');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await tap(tester, 'Forgot password?');
    await fill(tester, ['alex@example.com']);
    await tap(tester, 'Preview recovery');
    expect(find.textContaining('No email was sent'), findsOneWidget);
    expect(sl<AuthSessionService>().isAuthenticated, isFalse);
    await tap(tester, 'Back to sign in');
    await fill(tester, ['alex@example.com', 'demo1234']);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).last).obscureText,
        isFalse);
    await tap(tester, 'Continue with demo');
    await chooseNormal(tester);
    expect(find.byTooltip('Sign out'), findsOneWidget);
    expect((await sl<GetCurrentUser>()())?.email, 'alex@example.com');
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    expect(await sl<GetCurrentUser>()(), isNull);
  });

  testWidgets(
      'Arabic dark RTL at narrow width and large text, registration consent and matching passwords',
      (tester) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    await start(tester, arabic: true);
    final context = tester.element(find.text('ابدأ'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
    await tap(tester, 'تجربة تسجيل الدخول');
    await tap(tester, 'إنشاء حساب');
    await fill(tester, ['أحمد', 'alex@example.com', 'demo1234', 'demo1235']);
    await tap(tester, 'متابعة التجربة');
    expect(find.text('يجب أن تتطابق كلمتا المرور.'), findsOneWidget);
    expect(find.text('يرجى التأكيد للمتابعة.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'demo1234');
    await tap(tester, 'أفهم أن هذه تجربة محلية.');
    await tap(tester, 'متابعة التجربة');
    expect(find.text('الأذونات والخصوصية'), findsOneWidget);
    await tap(tester, 'متابعة إلى الأوضاع');
    await tap(tester, 'عادي');
    await tap(tester, 'استخدم هذا الوضع');
    expect(find.byTooltip('تسجيل الخروج'), findsOneWidget);
    expect((await sl<GetCurrentUser>()())?.name, 'أحمد');
    expect(
        (await SharedPreferences.getInstance()).getString('cura.demo.session'),
        isNot(contains('demo1234')));
  });
}
