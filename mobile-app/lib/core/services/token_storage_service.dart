import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  final FlutterSecureStorage _secureStorage;

  static const String _kAccessToken = 'cura_access_token';
  static const String _kRefreshToken = 'cura_refresh_token';
  static const String _kExpiresAt = 'cura_expires_at';

  TokenStorageService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  Future<String?> getAccessToken() => _secureStorage.read(key: _kAccessToken);

  Future<String?> getRefreshToken() => _secureStorage.read(key: _kRefreshToken);

  Future<DateTime?> getExpiresAt() async {
    final value = await _secureStorage.read(key: _kExpiresAt);
    return value != null ? DateTime.tryParse(value) : null;
  }

  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<bool> isAccessTokenExpired({DateTime? now}) async {
    final expiresAt = await getExpiresAt();
    if (expiresAt == null) return false;
    final current = (now ?? DateTime.now()).toUtc();
    return !expiresAt.isAfter(current);
  }

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) async {
    await _secureStorage.write(key: _kAccessToken, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _secureStorage.write(key: _kRefreshToken, value: refreshToken);
    } else {
      await _secureStorage.delete(key: _kRefreshToken);
    }
    if (expiresAt != null) {
      await _secureStorage.write(
        key: _kExpiresAt,
        value: expiresAt.toUtc().toIso8601String(),
      );
    } else {
      await _secureStorage.delete(key: _kExpiresAt);
    }
  }

  Future<void> updateAccessToken(String newAccessToken) =>
      _secureStorage.write(key: _kAccessToken, value: newAccessToken);

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _kAccessToken);
    await _secureStorage.delete(key: _kRefreshToken);
    await _secureStorage.delete(key: _kExpiresAt);
  }
}
