import '../../../../core/error/error_handler.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._sessionService);

  final AuthRemoteDataSource _remote;
  final AuthSessionService _sessionService;

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) {
    return _sessionService.runAuthenticationTransition(() async {
      try {
        final user = await _remote.login(email: email, password: password);
        _sessionService.setSessionUid(user.id);
        return user;
      } catch (error) {
        _sessionService.clearSession();
        throw ErrorHandler.handle(error).failure;
      }
    });
  }

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _sessionService.runAuthenticationTransition(() async {
      try {
        final user = await _remote.register(
          name: name,
          email: email,
          password: password,
        );
        _sessionService.setSessionUid(user.id);
        return user;
      } catch (error) {
        _sessionService.clearSession();
        throw ErrorHandler.handle(error).failure;
      }
    });
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final snapshot = _sessionService.capture(requireAuthenticated: false);
    try {
      final user = await _remote.getCurrentUser();
      _sessionService.ensureCurrent(snapshot, requireAuthenticated: false);
      if (user == null) {
        _sessionService.clearSession();
      } else {
        _sessionService.setSessionUid(user.id);
      }
      return user;
    } catch (error) {
      if (_sessionService.isCurrent(snapshot, requireAuthenticated: false)) {
        _sessionService.clearSession();
      }
      throw ErrorHandler.handle(error).failure;
    }
  }

  @override
  Future<UserEntity> updateDisplayName(UserEntity user, String name) async {
    final snapshot = _sessionService.capture();
    if (snapshot.uid != user.id) throw const AuthSessionChangedException();
    try {
      final updated = await _remote.updateDisplayName(user.email, name);
      _sessionService.ensureCurrent(snapshot);
      return updated;
    } catch (error) {
      throw ErrorHandler.handle(error).failure;
    }
  }

  @override
  Future<void> recover(String email) async {
    try {
      await _remote.recover(email);
    } catch (error) {
      throw ErrorHandler.handle(error).failure;
    }
  }

  @override
  Future<void> logout() {
    return _sessionService.runAuthenticationTransition(() async {
      try {
        await _remote.logout();
      } finally {
        _sessionService.clearSession();
      }
    });
  }
}
