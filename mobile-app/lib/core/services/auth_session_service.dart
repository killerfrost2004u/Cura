import 'dart:async';

class AuthSessionChangedException implements Exception {
  const AuthSessionChangedException();

  @override
  String toString() => 'Authentication session changed.';
}

class AuthSessionRequiredException implements Exception {
  const AuthSessionRequiredException();

  @override
  String toString() => 'An authenticated session is required.';
}

class AuthSessionSnapshot {
  const AuthSessionSnapshot._({
    required this.uid,
    required this.generation,
    required Object owner,
  }) : _owner = owner;

  final String? uid;
  final int generation;
  final Object _owner;

  bool get isAuthenticated => uid != null && uid!.trim().isNotEmpty;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthSessionSnapshot &&
            identical(other._owner, _owner) &&
            other.uid == uid &&
            other.generation == generation;
  }

  @override
  int get hashCode => Object.hash(_owner, uid, generation);
}

/// Central authentication session tracker.
///
/// Tracks session identity and generation counters to protect against stale
/// asynchronous authentication transitions, and keeps mock sessions isolated
/// from live token-backed sessions.
class AuthSessionService {
  AuthSessionService({String? initialUid})
      : isMock = false,
        _uid = _normalizeUid(initialUid);

  AuthSessionService.mock({String? initialUid})
      : isMock = true,
        _uid = _normalizeUid(initialUid);

  final bool isMock;
  final Object _owner = Object();
  final StreamController<AuthSessionSnapshot> _changesController =
      StreamController<AuthSessionSnapshot>.broadcast();

  String? _uid;
  int _generation = 0;
  bool _disposed = false;
  bool _isTransitioning = false;
  Future<void>? _disposeFuture;

  bool get isDisposed => _disposed;
  bool get isTransitioning => _isTransitioning;
  bool get isTrackingHealthy => !_disposed && !_isTransitioning;
  String? get currentUid => currentSession.uid;
  int get generation => currentSession.generation;
  bool get isAuthenticated => currentSession.isAuthenticated;

  AuthSessionSnapshot get currentSession {
    _ensureAvailable();
    return _createSnapshot();
  }

  Stream<AuthSessionSnapshot> get changes => _changesController.stream;

  AuthSessionSnapshot capture({bool requireAuthenticated = true}) {
    final snapshot = currentSession;
    if (_isTransitioning) {
      throw const AuthSessionChangedException();
    }
    if (requireAuthenticated && !snapshot.isAuthenticated) {
      throw const AuthSessionRequiredException();
    }
    return snapshot;
  }

  bool isCurrent(
    AuthSessionSnapshot snapshot, {
    bool requireAuthenticated = true,
  }) {
    if (_disposed || _isTransitioning) return false;
    final current = _createSnapshot();
    if (requireAuthenticated && !current.isAuthenticated) return false;
    return current == snapshot;
  }

  void ensureCurrent(
    AuthSessionSnapshot snapshot, {
    bool requireAuthenticated = true,
  }) {
    if (!isCurrent(snapshot, requireAuthenticated: requireAuthenticated)) {
      throw const AuthSessionChangedException();
    }
  }

  void setSessionUid(String? uid) {
    _ensureAvailable();
    final normalized = _normalizeUid(uid);
    if (_uid == normalized) return;
    _uid = normalized;
    _generation++;
    _publishCurrentSession();
  }

  void clearSession() {
    _ensureAvailable();
    if (_uid == null) {
      _generation++;
      _publishCurrentSession();
      return;
    }
    _uid = null;
    _generation++;
    _publishCurrentSession();
  }

  Future<T> runAuthenticationTransition<T>(
    Future<T> Function() operation,
  ) async {
    _ensureAvailable();
    if (_isTransitioning) {
      throw const AuthSessionChangedException();
    }
    _isTransitioning = true;
    _generation++;
    _publishCurrentSession();

    try {
      return await operation();
    } finally {
      if (!_disposed) {
        _isTransitioning = false;
        _generation++;
        _publishCurrentSession();
      }
    }
  }

  static String? _normalizeUid(String? uid) {
    if (uid == null || uid.trim().isEmpty) return null;
    return uid.trim();
  }

  AuthSessionSnapshot _createSnapshot() => AuthSessionSnapshot._(
        uid: _uid,
        generation: _generation,
        owner: _owner,
      );

  void _publishCurrentSession() {
    if (_disposed || _changesController.isClosed) return;
    _changesController.add(_createSnapshot());
  }

  void _ensureAvailable() {
    if (_disposed) {
      throw StateError('AuthSessionService has been disposed.');
    }
  }

  Future<void> dispose() {
    return _disposeFuture ??= _disposeInternal();
  }

  Future<void> _disposeInternal() async {
    _disposed = true;
    _generation++;
    await _changesController.close();
  }
}
