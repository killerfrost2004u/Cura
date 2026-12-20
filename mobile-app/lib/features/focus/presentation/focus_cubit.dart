import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/focus_timer.dart';

class FocusState {
  const FocusState(
      {this.timer, this.left = 0, this.busy = false, this.failed = false});
  final FocusTimer? timer;
  final int left;
  final bool busy, failed;
  int get seconds => (left + 999) ~/ 1000;
}

class FocusCubit extends Cubit<FocusState> with WidgetsBindingObserver {
  FocusCubit(this.actions, this.account, this.authorized)
      : super(const FocusState()) {
    WidgetsBinding.instance.addObserver(this);
  }
  final ManageTimer actions;
  final String account;
  final bool Function() authorized;
  bool get active => !isClosed && authorized();
  Timer? _wake;
  bool _background = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _background = state != AppLifecycleState.resumed;
    _wake?.cancel();
    if (!_background && active) tick();
  }

  Future<void> load() => _apply();
  Future<void> toggle() {
    final old = state.timer;
    return _apply((t, now) =>
        t.id != old?.id || t.deadline != old?.deadline ? t : t.toggle(now));
  }

  Future<void> reset({TimerMode? mode, int? minutes}) =>
      _apply((t, _) => t.reset(select: mode, duration: minutes));
  Future<void> _apply([TimerChange? change]) async {
    if (!active ||
        state.busy ||
        change != null && (state.timer == null || state.failed)) {
      return;
    }
    _wake?.cancel();
    final old = state;
    emit(FocusState(timer: old.timer, left: old.left, busy: true));
    try {
      final timer = await actions.apply(account, () => active, change);
      if (!active) return;
      emit(FocusState(timer: timer, left: timer.left(actions.now())));
      tick();
    } catch (_) {
      if (active) {
        emit(FocusState(timer: old.timer, left: old.left, failed: true));
      }
    }
  }

  // Schedule the next visible second boundary, never subtract a tick.
  void tick() {
    _wake?.cancel();
    final t = state.timer;
    if (!active ||
        _background ||
        state.busy ||
        state.failed ||
        t == null ||
        t.deadline == null) {
      return;
    }
    final left = t.left(actions.now());
    if (left == 0) {
      unawaited(load());
      return;
    }
    if (left != state.left) emit(FocusState(timer: t, left: left));
    _wake = Timer(Duration(milliseconds: (left - 1) % 1000 + 1), tick);
  }

  @override
  Future<void> close() {
    _wake?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }
}
