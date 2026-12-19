import 'package:cura/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthState', () {
    test('defaults to initial', () {
      const state = AuthState();
      expect(state.status, AuthStatus.initial);
      expect(state.user, isNull);
    });
    test('can represent a failure', () {
      const state = AuthState(status: AuthStatus.failure, errorMessage: 'Invalid input');
      expect(state.status, AuthStatus.failure);
      expect(state.errorMessage, 'Invalid input');
    });
  });
}
