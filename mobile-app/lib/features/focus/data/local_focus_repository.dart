import '../../../core/services/secure_collection.dart';
import '../domain/focus_timer.dart';

class FocusModel {
  static FocusTimer decode(Map<String, dynamic> data) {
    final sessions = <int, int>{};
    for (final entry in (data['sessions'] as Map<String, dynamic>).entries) {
      final id = int.parse(entry.key);
      if (id.toString() != entry.key) throw const FormatException();
      final time = entry.value as int;
      DateTime.fromMillisecondsSinceEpoch(time);
      sessions[id] = time;
    }
    final deadline = data['deadline'] as int?;
    if (!data.containsKey('deadline')) throw const FormatException();
    if (deadline != null) DateTime.fromMillisecondsSinceEpoch(deadline);
    return FocusTimer(
        minutes: data['minutes'] as int,
        mode: TimerMode.values.byName(data['mode'] as String),
        id: data['id'] as int,
        remaining: data['remaining'] as int,
        paused: data['paused'] as bool,
        deadline: deadline,
        sessions: sessions);
  }

  static Map<String, dynamic> encode(FocusTimer t) => {
        'minutes': t.minutes,
        'mode': t.mode.name,
        'id': t.id,
        'remaining': t.remaining,
        'paused': t.paused,
        'deadline': t.deadline,
        'sessions': t.sessions.map((id, time) => MapEntry('$id', time))
      };
}

class LocalFocusRepository implements FocusRepository {
  LocalFocusRepository(this.source);
  static const key = 'cura.local.focus.v1';
  final SecureCollection source;
  @override
  Future<FocusTimer> update(String account, bool Function() active,
      FocusTimer Function(FocusTimer) change) {
    late FocusTimer previous;
    return source.transact(account, active, (data) {
      previous = data == null ? FocusTimer() : FocusModel.decode(data);
      return change(previous);
    }, FocusModel.encode,
        writing: false, changed: (next) => !identical(previous, next));
  }
}
