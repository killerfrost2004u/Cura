import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/prefs_service.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/app_mode.dart';

class ModeState {
  const ModeState(this.preferences, {this.saving = false, this.failed = false});
  final ModePreferences preferences;
  final bool saving, failed;
  AppMode? get selected => preferences.mode;
  bool get needsPrivacy => preferences.reviewPrivacy;
}

class ModeCubit extends Cubit<ModeState> {
  ModeCubit(AuthCubit auth, {required bool mock})
      : _mock = mock,
        super(const ModeState(ModePreferences())) {
    _subscription = auth.stream.listen(_sync);
    _sync(auth.state);
  }
  final bool _mock;
  late final StreamSubscription<AuthState> _subscription;
  String? _account;
  int _generation = 0;
  AppMode? _preview;

  void _sync(AuthState auth) {
    if (auth.status == AuthStatus.loading) return;
    final user = auth.user;
    if (auth.status != AuthStatus.authenticated || user == null) {
      if (_account != null) {
        _generation++;
        _account = null;
        _preview = null;
        emit(const ModeState(ModePreferences()));
      }
      return;
    }
    // All mock users share one demo UID. Separate their local choices by sample email.
    final key =
        _mock ? 'demo.${user.email.trim().toLowerCase()}' : 'live.${user.id}';
    if (key == _account) return;
    _account = key;
    _generation++;
    final pending = _preview;
    _preview = null;
    if (auth.registered) {
      const fresh = ModePreferences(reviewPrivacy: true);
      emit(const ModeState(fresh));
      unawaited(_write(fresh));
      return;
    }
    final saved =
        ModePreferences.fromMap(PrefsService.readModePreferences(key));
    emit(ModeState(saved));
    if (pending != null && !saved.reviewPrivacy) {
      unawaited(select(pending));
    }
  }

  void preview(AppMode mode) {
    if (_account == null) _preview = mode;
  }

  Future<bool> select(AppMode mode) {
    if (state.needsPrivacy) return Future.value(false);
    return _write(
        ModePreferences(mode: mode, allowed: state.preferences.allowed));
  }

  Future<bool> toggle(ConsentOption option, bool value) {
    final prefs = state.preferences;
    final choices = {...prefs.allowed};
    if (value) {
      choices.add(option);
    } else {
      choices.remove(option);
    }
    return _write(ModePreferences(
        mode: prefs.mode,
        reviewPrivacy: prefs.reviewPrivacy,
        allowed: Set.unmodifiable(choices)));
  }

  Future<bool> finishPrivacy() => _write(ModePreferences(
      mode: state.selected, allowed: state.preferences.allowed));

  Future<bool> _write(ModePreferences next) async {
    final account = _account;
    if (account == null || state.saving || isClosed) return false;
    final generation = _generation;
    final previous = state.preferences;
    emit(ModeState(previous, saving: true));
    try {
      await PrefsService.saveModePreferences(account, next.toMap());
      if (isClosed || generation != _generation) return false;
      emit(ModeState(next));
      return true;
    } catch (_) {
      if (!isClosed && generation == _generation) {
        emit(ModeState(previous, failed: true));
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription.cancel();
    return super.close();
  }
}
