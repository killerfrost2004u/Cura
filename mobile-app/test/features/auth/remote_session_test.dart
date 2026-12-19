import 'package:cura/core/network/api_interceptors.dart';
import 'package:cura/core/error/failures.dart';
import 'package:cura/core/network/dio_client.dart';
import 'package:cura/core/services/token_storage_service.dart';
import 'package:cura/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements TokenStorageService {}

void main() {
  test('registration without a token cannot establish a session', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 201,
              data: {'id': 'demo'},
            ),
          );
        },
      ),
    );
    final storage = _Storage();
    final source = AuthRemoteDataSourceImpl(DioClient(dio), storage);
    await expectLater(
      source.register(
        name: 'Alex',
        email: 'alex@example.com',
        password: 'test-only',
      ),
      throwsA(isA<ServerFailure>()),
    );
    verifyZeroInteractions(storage);
  });

  test(
      'Login skips saved credentials and rejects a token without a valid user ID',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    addTearDown(() => dio.close(force: true));
    final storage = _Storage();
    dio.interceptors.add(AuthInterceptor(storage));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      expect(options.headers.containsKey('Authorization'), isFalse);
      handler.resolve(Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'access_token': 'test-only',
            'user': {'id': '  '}
          }));
    }));
    final source = AuthRemoteDataSourceImpl(DioClient(dio), storage);
    await expectLater(
        source.login(email: 'alex@example.com', password: 'test-only'),
        throwsA(isA<ServerFailure>()));
    verifyZeroInteractions(storage);
  });

  test('Expired live session clears secure tokens before making any request',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
    addTearDown(() => dio.close(force: true));
    final storage = _Storage();
    when(() => storage.getAccessToken()).thenAnswer((_) async => 'expired');
    when(() => storage.isAccessTokenExpired()).thenAnswer((_) async => true);
    when(() => storage.clearTokens()).thenAnswer((_) async {});
    final source = AuthRemoteDataSourceImpl(DioClient(dio), storage);
    await expectLater(
        source.getCurrentUser(), throwsA(isA<UnauthorizedFailure>()));
    verify(() => storage.clearTokens()).called(1);
  });
}
