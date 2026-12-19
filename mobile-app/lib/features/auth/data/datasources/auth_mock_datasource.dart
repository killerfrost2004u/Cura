import '../../../../core/services/prefs_service.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

/// Isolated mock authentication data source.
///
/// Uses [PrefsService] mock keys only and never touches [TokenStorageService].
class AuthMockDataSource implements AuthRemoteDataSource {
  const AuthMockDataSource();

  static const String _mockUid = 'cura_mock_user';

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty ||
        !trimmedEmail.contains('@') ||
        password.trim().isEmpty ||
        password.length < 8) {
      throw ArgumentError('Valid email and password are required.');
    }
    final name = PrefsService.mockUserEmail == trimmedEmail
        ? PrefsService.mockUserName ?? 'CURA Demo User'
        : 'CURA Demo User';
    await PrefsService.saveMockSession(
      id: _mockUid,
      name: name,
      email: trimmedEmail,
    );
    return UserModel(id: _mockUid, name: name, email: trimmedEmail);
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty ||
        trimmedEmail.isEmpty ||
        !trimmedEmail.contains('@') ||
        password.trim().isEmpty ||
        password.length < 8) {
      throw ArgumentError(
        'Provide a name, valid email and password of at least 8 characters.',
      );
    }
    await PrefsService.saveMockSession(
      id: _mockUid,
      name: trimmedName,
      email: trimmedEmail,
    );
    return UserModel(id: _mockUid, name: trimmedName, email: trimmedEmail);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    await PrefsService.refreshInstance();
    final id = PrefsService.mockUserId;
    final email = PrefsService.mockUserEmail;
    final name = PrefsService.mockUserName;
    if (id != _mockUid ||
        email == null ||
        !email.contains('@') ||
        name == null ||
        name.trim().isEmpty) {
      return null;
    }
    return UserModel(
      id: _mockUid,
      name: name,
      email: email,
    );
  }

  @override
  Future<UserModel> updateDisplayName(String email, String name) async {
    if (PrefsService.mockUserId != _mockUid ||
        PrefsService.mockUserEmail != email) {
      throw StateError('The demo session has changed.');
    }
    await PrefsService.saveMockSession(id: _mockUid, email: email, name: name);
    return UserModel(id: _mockUid, email: email, name: name);
  }

  @override
  Future<void> recover(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!email.contains('@')) throw ArgumentError('Invalid email');
  }

  @override
  Future<void> logout() => PrefsService.clearMockSession();
}
