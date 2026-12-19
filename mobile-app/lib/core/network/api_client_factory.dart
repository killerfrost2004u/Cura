import 'package:dio/dio.dart';
import '../config/app_config.dart';

class ApiClientFactory {
  const ApiClientFactory._();

  static Dio create({
    required String baseUrl,
    Map<String, dynamic>? headers,
  }) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout:
            const Duration(seconds: AppConfig.connectTimeoutSeconds),
        receiveTimeout:
            const Duration(seconds: AppConfig.receiveTimeoutSeconds),
        sendTimeout: const Duration(seconds: AppConfig.sendTimeoutSeconds),
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          ...?headers,
        },
      ),
    );
  }
}
