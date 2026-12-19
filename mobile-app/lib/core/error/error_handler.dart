import 'package:dio/dio.dart';
import 'failures.dart';

class ErrorHandler implements Exception {
  ErrorHandler.handle(Object error) : failure = _mapError(error);

  final Failure failure;

  static Failure _mapError(Object error) {
    if (error is ErrorHandler) return error.failure;
    if (error is Failure) return error;
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Invalid input.');
    }
    if (error is! DioException) {
      return const UnknownFailure();
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const NetworkFailure(
            'Connection timeout. Please try again.', -1);
      case DioExceptionType.sendTimeout:
        return const NetworkFailure('Request timeout. Please try again.', -4);
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure('Response timeout. Please try again.', -3);
      case DioExceptionType.connectionError:
        return const NetworkFailure(
          'Unable to connect. Please check your internet connection.',
          -6,
        );
      case DioExceptionType.cancel:
        return const UnknownFailure('Request canceled.', -2);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownFailure(
            'Something went wrong. Please try again.', -7);
      case DioExceptionType.badResponse:
        return _mapStatusCode(error.response?.statusCode);
    }
  }

  static Failure _mapStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
      case 422:
        return ValidationFailure('Invalid request. Please try again.',
            code: statusCode);
      case 401:
        return const UnauthorizedFailure(
            'Authentication required. Please sign in.');
      case 403:
        return const UnauthorizedFailure(
          'You do not have permission to perform this action.',
          403,
        );
      case 404:
        return const ServerFailure(
            'The requested resource was not found.', 404);
      case 408:
        return const NetworkFailure('Response timeout. Please try again.', 408);
      case 429:
        return const ServerFailure(
            'Usage limit reached. Please try again later.', 429);
      case 503:
        return const ServerFailure('Service temporarily unavailable.', 503);
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerFailure(
              'Server error. Please try again later.', statusCode);
        }
        return UnknownFailure(
            'Something went wrong. Please try again.', statusCode);
    }
  }

  @override
  String toString() => failure.message;
}
