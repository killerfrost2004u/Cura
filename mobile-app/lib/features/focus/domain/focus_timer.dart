enum TimerMode { focus, shortBreak, longBreak }

class FocusTimer {
  FocusTimer(
      {this.minutes = 25,
      this.mode = TimerMode.focus,
      this.id = 0,
      int? remaining,
      this.paused = false,
      this.deadline,
      Map<int, int> sessions = const {}})
      : sessions = Map.unmodifiable(sessions),
        remaining = remaining ?? length(mode, minutes) {
    if (minutes < 1 ||
        minutes > 90 ||
        id < 0 ||
        this.remaining < 0 ||
        this.remaining > total ||
        (deadline != null && (id == 0 || this.remaining == 0)) ||
        (paused && (deadline != null || id == 0 || this.remaining == 0)) ||
        (!paused &&
            deadline == null &&
            this.remaining != total &&
            this.remaining != 0) ||
        (id == 0 && this.remaining != total) ||
        sessions.keys.any((key) => key < 1 || key > id) ||
        (sessions.containsKey(id) &&
            (this.remaining != 0 || mode != TimerMode.focus)) ||
        (mode == TimerMode.focus &&
            this.remaining == 0 &&
            !sessions.containsKey(id))) {
      throw const FormatException('Invalid focus snapshot');
    }
  }
  final TimerMode mode;
  final int minutes, id, remaining;
  final int? deadline;
  // Account-local session sequence -> completion instant in epoch milliseconds.
  final Map<int, int> sessions;
  static int length(TimerMode mode, int minutes) => Duration(
              minutes: switch (mode) {
        TimerMode.focus => minutes,
        TimerMode.shortBreak => 5,
        TimerMode.longBreak => 15
      })
          .inMilliseconds;
  int get total => length(mode, minutes);
  int left(int now) =>
      deadline == null ? remaining : (deadline! - now).clamp(0, total);
  final bool paused;
  FocusTimer reset({TimerMode? select, int? duration}) => FocusTimer(
      minutes: duration ?? minutes,
      mode: select ?? mode,
      id: id + 1,
      sessions: sessions);
  FocusTimer reconcile(int now) {
    if (deadline == null || now < deadline!) return this;
    return FocusTimer(
        minutes: minutes,
        mode: mode,
        id: id,
        remaining: 0,
        sessions:
            mode == TimerMode.focus ? {...sessions, id: deadline!} : sessions);
  }

  FocusTimer toggle(int now) {
    if (deadline != null) {
      if (now >= deadline!) return reconcile(now);
      return FocusTimer(
          minutes: minutes,
          mode: mode,
          id: id,
          remaining: left(now),
          paused: true,
          sessions: sessions);
    }
    final span = remaining == 0 ? total : remaining;
    return FocusTimer(
        minutes: minutes,
        mode: mode,
        id: paused ? id : id + 1,
        remaining: span,
        deadline: now + span,
        sessions: sessions);
  }
}

typedef TimerChange = FocusTimer Function(FocusTimer, int);

abstract interface class FocusRepository {
  Future<FocusTimer> update(String account, bool Function() active,
      FocusTimer Function(FocusTimer) change);
}

class ManageTimer {
  ManageTimer(this.repository, this.now);
  final FocusRepository repository;
  final int Function() now;
  Future<FocusTimer> apply(String account, bool Function() active,
      [TimerChange? change]) {
    final instant = now();
    return repository.update(account, active, (stored) {
      final current = stored.reconcile(instant);
      if (change == null) return current;
      return change(current, instant);
    });
  }
}
