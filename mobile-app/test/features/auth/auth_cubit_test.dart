import 'package:cura/features/auth/domain/usecases/recover_password.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:cura/core/error/failures.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:cura/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cura/features/auth/domain/usecases/get_current_user.dart';
import 'package:cura/features/auth/domain/usecases/login.dart';
import 'package:cura/features/auth/domain/usecases/logout.dart';
import 'package:cura/features/auth/domain/usecases/register.dart';
import 'package:cura/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cura/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthSessionService sessionService;
  late AuthRepositoryImpl repository;
  late AuthCubit cubit;

  setUp(() async {
    PrefsService.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await PrefsService.init();

    sessionService = AuthSessionService.mock();
    repository = AuthRepositoryImpl(
      const AuthMockDataSource(),
      sessionService,
    );
    cubit = AuthCubit(
      recover: RecoverPassword(repository),
      login: Login(repository),
      register: Register(repository),
      logout: Logout(repository),
      getCurrentUser: GetCurrentUser(repository),
    );
  });

  tearDown(() async {
    await cubit.close();
    await sessionService.dispose();
  });

  test('checkSession restores mock user when session exists', () async {
    await PrefsService.saveMockSession(
      id: 'cura_mock_user',
      name: 'Alex',
      email: 'alex@example.com',
    );

    await cubit.checkSession();
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user?.email, 'alex@example.com');
  });

  test('login and logout update state and clear mock session', () async {
    await cubit.login(email: 'alex@example.com', password: 'password123');
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(PrefsService.mockUserEmail, 'alex@example.com');

    await cubit.logout();
    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(PrefsService.mockUserEmail, isNull);
  });

  blocTest<AuthCubit, AuthState>(
    'emits unauthenticated when getCurrentUser throws UnauthorizedFailure',
    build: () {
      final failingGetUser = MockGetCurrentUser();
      when(() => failingGetUser()).thenThrow(const UnauthorizedFailure());
      return AuthCubit(
        recover: RecoverPassword(repository),
        login: Login(repository),
        register: Register(repository),
        logout: Logout(repository),
        getCurrentUser: failingGetUser,
      );
    },
    act: (c) => c.checkSession(),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.unauthenticated),
    ],
  );

  test('Phase 0 split preferences restore once and logout clears both formats',
      () async {
    SharedPreferences.setMockInitialValues({
      'cura_mock_user_id': 'cura_mock_user',
      'cura_mock_user_name': 'Alex',
      'cura_mock_user_email': 'legacy@example.com',
    });
    await PrefsService.init();
    await cubit.checkSession();
    expect(cubit.state.user?.email, 'legacy@example.com');
    expect(sessionService.currentUid, 'cura_mock_user');
    await cubit.logout();
    expect(sessionService.currentUid, isNull);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await cubit.checkSession();
    expect(cubit.state.status, AuthStatus.unauthenticated);
  });

  test('A damaged Phase 1A record cannot revive an older demo session',
      () async {
    SharedPreferences.setMockInitialValues({
      'cura_mock_user_id': 'cura_mock_user',
      'cura_mock_user_name': 'Alex',
      'cura_mock_user_email': 'legacy@example.com',
      'cura.demo.session': '{',
    });
    await PrefsService.init();
    await cubit.checkSession();
    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(sessionService.isAuthenticated, isFalse);
  });
}
