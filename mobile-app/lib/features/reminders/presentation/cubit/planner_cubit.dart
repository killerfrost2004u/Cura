import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../domain/entities/plan.dart';
import '../../domain/usecases/manage_plan.dart';

class PlannerState {
  const PlannerState(this.now,
      {this.plan,
      this.busy = false,
      this.failed = false,
      this.temporary = false});
  final Plan? plan;
  final DateTime now;
  final bool busy, failed, temporary;
  List<Notice> get notices => plan?.notices(now) ?? const [];
  int get unread => notices.where((n) => !plan!.read.contains(n.id)).length;
}

class PlannerCubit extends Cubit<PlannerState> with WidgetsBindingObserver {
  PlannerCubit(this._load, this._save, this._sessions, this._account,
      {DateTime Function()? clock})
      : _session = _sessions.capture(),
        _clock = clock ?? DateTime.now,
        super(PlannerState((clock ?? DateTime.now)().toLocal()));
  final LoadPlan _load;
  final SavePlan _save;
  final String _account;
  final AuthSessionService _sessions;
  final AuthSessionSnapshot _session;
  final DateTime Function() _clock;
  Timer? _timer;
  bool get _current => !isClosed && _sessions.isCurrent(_session);
  DateTime get _now => _clock().toLocal();

  Future<void> load() async {
    if (!_current || state.busy) return;
    emit(PlannerState(_now, busy: true));
    try {
      final data = await _load(_account, _now);
      if (_current) {
        emit(PlannerState(_now, plan: data, temporary: _load.temporary));
      }
    } catch (_) {
      if (_current) emit(PlannerState(_now, failed: true));
    }
  }

  void watchClock() {
    WidgetsBinding.instance.addObserver(this);
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    if (!_current) return;
    final now = _now;
    if (!state.busy && state.plan != null) {
      emit(PlannerState(now,
          plan: state.plan, temporary: state.temporary, failed: state.failed));
    }
    _timer = Timer(
        Duration(seconds: 60 - now.second, milliseconds: -now.millisecond),
        _tick);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _tick();
    } else {
      _timer?.cancel();
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    return super.close();
  }

  Future<bool> _commit(Plan Function(Plan) change) async {
    final previous = state.plan;
    if (!_current || previous == null || state.busy) return false;
    emit(PlannerState(_now,
        plan: previous, busy: true, temporary: _load.temporary));
    try {
      final next = change(previous);
      await _save(_account, next);
      if (!_current) return false;
      emit(PlannerState(_now, plan: next, temporary: _load.temporary));
      return true;
    } catch (_) {
      if (_current) {
        emit(PlannerState(_now,
            plan: previous, failed: true, temporary: _load.temporary));
      }
      return false;
    }
  }

  Future<bool> saveEntry(PlanEntry entry) =>
      _commit((p) => p.replace(entry.id, entry));
  Future<bool> delete(PlanEntry entry) =>
      _commit((p) => p.replace(entry.id, null));
  Future<bool> complete(PlanEntry entry) => saveEntry(
      entry.change(entry.done ? Progress.scheduled : Progress.completed));
  Future<bool> snooze(PlanEntry entry) {
    final next = _now.toUtc().add(const Duration(minutes: 10));
    return saveEntry(entry.change(Progress.snoozed,
        at: DateTime.utc(
            next.year, next.month, next.day, next.hour, next.minute)));
  }

  Future<bool> favorite(Shortcut action) => _commit((p) {
        final order = p.favorites.toList();
        if (!order.remove(action)) order.add(action);
        return p.withFavorites(order);
      });
  Future<bool> move(Shortcut action, int by) => _commit((p) {
        final order = p.favorites.toList();
        final index = order.indexOf(action);
        if (index < 0 || index + by < 0 || index + by >= order.length) {
          throw RangeError.index(index + by, order);
        }
        order.insert(index + by, order.removeAt(index));
        return p.withFavorites(order);
      });
  Future<bool> toggleRead(String id) => _commit((p) {
        final ids = p.read.toSet();
        if (!ids.remove(id)) ids.add(id);
        return p.withRead(ids);
      });
  Future<bool> markAllRead() =>
      _commit((p) => p.withRead(p.notices(_now).map((n) => n.id)));
}

class ScheduleCubit extends Cubit<DateTime> {
  static final firstDay = DateTime(1900);
  static final lastDay = DateTime(2200, 12, 31);
  ScheduleCubit(DateTime today) : super(DateUtils.dateOnly(today));
  void jump(DateTime day) {
    final date = DateUtils.dateOnly(day);
    if (!date.isBefore(firstDay) && !date.isAfter(lastDay)) emit(date);
  }
  void shift(int delta) =>
      jump(DateTime(state.year, state.month, state.day + delta));
}
