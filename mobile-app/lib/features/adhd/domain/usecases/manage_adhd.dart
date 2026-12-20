import '../entities/adhd_workspace.dart';
import '../repositories/adhd_repository.dart';

class ManageAdhd {
  const ManageAdhd(this.repository, {this.clock = DateTime.now});
  final AdhdRepository repository;
  final DateTime Function() clock;
  DateTime get today {
    final d = clock().toLocal();
    return DateTime(d.year, d.month, d.day);
  }

  WorkspaceChange save(
          {String? id,
          required String name,
          required int minutes,
          TaskCategory category = TaskCategory.personal,
          bool high = false,
          String steps = ''}) =>
      (w) {
        final old = id == null ? null : w.tasks.singleWhere((t) => t.id == id);
        final title = name.trim();
        final translated =
            old != null && (old.name == title || old.arabic == title);
        final task = AdhdTask(
            id: id ?? 't${w.nextId}',
            name: translated ? old.name : title,
            arabic: translated ? old.arabic : null,
            date: old?.date ?? today,
            time: old == null ? '09:00' : old.time,
            category: category,
            high: high,
            minutes: minutes,
            steps: steps,
            completedAt: old?.completedAt);
        return AdhdWorkspace([
          for (final t in w.tasks) t.id == id ? task : t,
          if (old == null) task
        ], w.thoughts, nextId: w.nextId + (old == null ? 1 : 0));
      };

  WorkspaceChange changeTask(String id, {bool delete = false}) => (w) {
        final task = w.tasks.singleWhere((t) => t.id == id);
        return AdhdWorkspace([
          for (final t in w.tasks)
            if (t != task) t else if (!delete) t.toggle(clock())
        ], w.thoughts, nextId: w.nextId);
      };

  WorkspaceChange capture(String text) => (w) => AdhdWorkspace(w.tasks,
      [CapturedThought('n${w.nextId}', text.trim(), clock()), ...w.thoughts],
      nextId: w.nextId + 1);

  WorkspaceChange convert(String id) => (w) {
        final note = w.thoughts.singleWhere((n) => n.id == id);
        return AdhdWorkspace([
          ...w.tasks,
          AdhdTask(id: 't${w.nextId}', name: note.text, date: today)
        ], w.thoughts.where((n) => n != note).toList(), nextId: w.nextId + 1);
      };
}
