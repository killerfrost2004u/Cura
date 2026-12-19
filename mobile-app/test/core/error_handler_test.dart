import 'package:cura/core/error/error_handler.dart';
import 'package:cura/core/error/failures.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorHandler', () {
    final options = RequestOptions(path: '/test');

    test('maps connectionTimeout and connectionError to NetworkFailure', () {
      final timeout = ErrorHandler.handle(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ),
      ).failure;
      expect(timeout, isA<NetworkFailure>());

      final offline = ErrorHandler.handle(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ).failure;
      expect(offline, isA<NetworkFailure>());
    });

    test('maps HTTP 401 and 403 to UnauthorizedFailure', () {
      for (final code in [401, 403]) {
        final failure = ErrorHandler.handle(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: code),
          ),
        ).failure;
        expect(failure, isA<UnauthorizedFailure>());
      }
    });

    test('maps HTTP 400 and 422 to ValidationFailure', () {
      for (final code in [400, 422]) {
        final failure = ErrorHandler.handle(
          DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: options, statusCode: code),
          ),
        ).failure;
        expect(failure, isA<ValidationFailure>());
      }
    });

    test('maps HTTP 500 to ServerFailure', () {
      final failure = ErrorHandler.handle(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: options, statusCode: 500),
        ),
      ).failure;
      expect(failure, isA<ServerFailure>());
    });

    test('maps ArgumentError to ValidationFailure', () {
      final failure = ErrorHandler.handle(ArgumentError('Bad field')).failure;
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'Bad field');
    });
  });
}
