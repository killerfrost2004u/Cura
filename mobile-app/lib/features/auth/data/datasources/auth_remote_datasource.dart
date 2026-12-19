import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_interceptors.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/token_storage_service.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  });
  Future<UserModel?> getCurrentUser();
  Future<UserModel> updateDisplayName(String email, String name);
  Future<void> recover(String email);
  Future<void> logout();
}

/// Live remote authentication data source.
///
/// Never falls back silently to mock data.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client, this._tokenStorage);

  final DioClient _client;
  final TokenStorageService _tokenStorage;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required.');
    }

    final response = await _client.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'email': trimmedEmail, 'password': password},
      options: Options(extra: const {AuthInterceptor.skipAuthKey: true}),
    );

    return _saveSession(response.data);
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty || password.length < 8) {
      throw ArgumentError(
        'Provide a name, email and password of at least 8 characters.',
      );
    }

    final response = await _client.post<Map<String, dynamic>>(
      ApiConstants.register,
      data: {
        'name': trimmedName,
        'email': trimmedEmail,
        'password': password,
      },
      options: Options(extra: const {AuthInterceptor.skipAuthKey: true}),
    );

    return _saveSession(response.data);
  }

  UserModel _parseUser(Map<String, dynamic> body) {
    final data = body['user'] ?? body;
    if (data is! Map<String, dynamic>) {
      throw const ServerFailure('Invalid user response.');
    }
    final id = data['id'];
    if ((id is! String && id is! int) || id.toString().trim().isEmpty) {
      throw const ServerFailure('Missing user ID in authentication response.');
    }
    return UserModel.fromJson(data);
  }

  Future<UserModel> _saveSession(Map<String, dynamic>? data) async {
    final body = data ?? const <String, dynamic>{};
    final access = body['access_token'] ?? body['accessToken'];
    if (access is! String || access.trim().isEmpty) {
      throw const ServerFailure(
          'Missing access token in authentication response.');
    }
    final user = _parseUser(body);
    await _tokenStorage.saveTokens(
      accessToken: access,
      refreshToken: (body['refresh_token'] ?? body['refreshToken']) as String?,
    );
    return user;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = await _tokenStorage.getAccessToken();
    if (token == null || token.trim().isEmpty) return null;

    if (await _tokenStorage.isAccessTokenExpired()) {
      await _tokenStorage.clearTokens();
      throw const UnauthorizedFailure('Your session has expired.');
    }

    final response = await _client.get<Map<String, dynamic>>(
      ApiConstants.currentUser,
    );
    final body = response.data;
    if (body == null) return null;
    return _parseUser(body);
  }

  @override
  Future<UserModel> updateDisplayName(String email, String name) async {
    throw const ServerFailure('Display name updates are unavailable.');
  }

  @override
  Future<void> recover(String email) async {
    // Phase 1A explicitly offers a preview only. Never send a reset request.
    throw const ServerFailure('Recovery preview requires demo mode.');
  }

  @override
  Future<void> logout() async {
    try {
      if (await _tokenStorage.hasAccessToken()) {
        await _client.post<void>(ApiConstants.logout);
      }
    } finally {
      await _tokenStorage.clearTokens();
    }
  }
}
