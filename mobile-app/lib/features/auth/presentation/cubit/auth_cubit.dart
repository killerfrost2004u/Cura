import '../../domain/usecases/update_display_name.dart';
import '../../../../core/error/failures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/recover_password.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
      {UpdateDisplayName? updateDisplayName,
      required Login login,
      required Register register,
      required Logout logout,
      required GetCurrentUser getCurrentUser,
      required RecoverPassword recover})
      : _updateDisplayName = updateDisplayName,
        _login = login,
        _register = register,
        _logout = logout,
        _getCurrentUser = getCurrentUser,
        _recover = recover,
        super(const AuthState());
  final UpdateDisplayName? _updateDisplayName;
  final Login _login;
  final Register _register;
  final Logout _logout;
  final GetCurrentUser _getCurrentUser;
  final RecoverPassword _recover;

  // Keep the authenticated route mounted while saving profile changes.
  Future<bool> updateDisplayName(String name) async {
    final user = state.user;
    final update = _updateDisplayName;
    if (isClosed ||
        state.status != AuthStatus.authenticated ||
        user == null ||
        update == null) {
      return false;
    }
    try {
      final updated = await update(user, name);
      if (isClosed ||
          state.status != AuthStatus.authenticated ||
          !identical(state.user, user)) {
        return false;
      }
      emit(AuthState(status: AuthStatus.authenticated, user: updated));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> checkSession() => _run(_getCurrentUser.call, restoring: true);
  Future<void> login({required String email, required String password}) =>
      _run(() => _login(email: email, password: password));
  Future<void> register(
          {required String name,
          required String email,
          required String password}) =>
      _run(() => _register(name: name, email: email, password: password),
          registering: true);
  Future<void> logout() => _run(() async {
        await _logout();
        return null;
      }, signingOut: true);
  Future<void> recover(String email) => _run(() async {
        await _recover(email);
        return null;
      }, empty: AuthStatus.recovered);

  Future<void> _run(Future<UserEntity?> Function() action,
      {bool registering = false,
      bool restoring = false,
      bool signingOut = false,
      AuthStatus empty = AuthStatus.unauthenticated}) async {
    if (isClosed || state.status == AuthStatus.loading) return;
    emit(AuthState(status: AuthStatus.loading, user: state.user));
    try {
      final user = await action();
      if (!isClosed) {
        emit(AuthState(
            status: user == null ? empty : AuthStatus.authenticated,
            registered: registering,
            user: user));
      }
    } catch (error) {
      if (isClosed) return;
      if (signingOut || (restoring && error is UnauthorizedFailure)) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }
      emit(AuthState(
          status: AuthStatus.failure,
          user: state.user,
          errorMessage:
              error is Failure ? error.message : 'Authentication failed.'));
    }
  }
}
