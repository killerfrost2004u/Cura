import 'package:cura/core/services/auth_session_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthSessionService', () {
    test('tracks session identity and increments generation on change',
        () async {
      final service = AuthSessionService.mock();
      expect(service.isMock, isTrue);
      expect(service.isAuthenticated, isFalse);
      expect(service.generation, 0);

      service.setSessionUid('user-1');
      expect(service.isAuthenticated, isTrue);
      expect(service.currentUid, 'user-1');
      expect(service.generation, 1);

      final snap = service.capture();
      expect(service.isCurrent(snap), isTrue);

      service.clearSession();
      expect(service.isAuthenticated, isFalse);
      expect(service.isCurrent(snap), isFalse);
      expect(() => service.ensureCurrent(snap),
          throwsA(isA<AuthSessionChangedException>()));

      await service.dispose();
    });

    test('blocks concurrent authentication transitions', () async {
      final service = AuthSessionService();
      final first = service.runAuthenticationTransition(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return 'ok';
      });

      expect(
        () => service.runAuthenticationTransition(() async => 'second'),
        throwsA(isA<AuthSessionChangedException>()),
      );

      expect(await first, 'ok');
      await service.dispose();
    });
  });
}
