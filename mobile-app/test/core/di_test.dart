import 'package:cura/core/di/injection_container.dart';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/core/services/prefs_service.dart';
import 'package:cura/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:cura/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await sl.reset();
    PrefsService.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await sl.reset();
  });

  test('registers AuthMockDataSource when useMockData is true', () async {
    await initServiceLocator(useMockData: true);
    expect(sl<AuthRemoteDataSource>(), isA<AuthMockDataSource>());
    expect(sl<AuthSessionService>().isMock, isTrue);
  });

  test('registers AuthRemoteDataSourceImpl when useMockData is false',
      () async {
    await initServiceLocator(useMockData: false);
    expect(sl<AuthRemoteDataSource>(), isA<AuthRemoteDataSourceImpl>());
    expect(sl<AuthSessionService>().isMock, isFalse);
  });
}
