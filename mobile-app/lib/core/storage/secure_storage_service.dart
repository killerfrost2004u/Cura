import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService(this._storage);
  final FlutterSecureStorage _storage;
  Future<void> saveAccessToken(String token) => _storage.write(key: 'access_token', value: token);
  Future<String?> readAccessToken() => _storage.read(key: 'access_token');
  Future<void> deleteTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
}
