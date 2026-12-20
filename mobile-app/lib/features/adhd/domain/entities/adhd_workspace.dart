enum TaskCategory { personal, medication, wellness }

class AdhdTask {
  AdhdTask(
      {required this.id,
      required this.name,
      required this.date,
      this.time,
      this.arabic,
      this.category = TaskCategory.personal,
      this.high = false,
      this.minutes = 25,
      this.steps = '',
      this.completedAt}) {
    if (id.isEmpty || name.trim().isEmpty || minutes < 1 || minutes > 240) {
      throw const FormatException('Invalid task');
    }
  }
  final String id, name, steps;
  final String? arabic, time;
  final DateTime date;
  final TaskCategory category;
  final bool high;
  final int minutes;
  final DateTime? completedAt;
  bool get done => completedAt != null;
  String label(bool ar) => ar ? arabic ?? name : name;
  AdhdTask toggle(DateTime now) => AdhdTask(
      id: id,
      name: name,
      arabic: arabic,
      date: date,
      time: time,
      category: category,
      high: high,
      minutes: minutes,
      steps: steps,
      completedAt: done ? null : now);
}

class CapturedThought {
  CapturedThought(this.id, this.text, this.createdAt) {
    if (id.isEmpty || text.trim().isEmpty) {
      throw const FormatException('Invalid thought');
    }
  }
  final String id, text;
  final DateTime createdAt;
}

class AdhdWorkspace {
  AdhdWorkspace(List<AdhdTask> tasks, List<CapturedThought> thoughts,
      {this.nextId = 1})
      : tasks = List.unmodifiable(tasks),
        thoughts = List.unmodifiable(thoughts) {
    final ids = {
      for (final task in tasks) task.id,
      for (final thought in thoughts) thought.id
    };
    if (ids.length != tasks.length + thoughts.length || nextId < 1) {
      throw const FormatException('Invalid workspace');
    }
  }
  final List<AdhdTask> tasks;
  final List<CapturedThought> thoughts;
  final int nextId;
  AdhdTask? get current => tasks.where((t) => !t.done).firstOrNull;
  int get completed => tasks.where((t) => t.done).length;
  List<AdhdTask> get scheduled {
    final order = {for (final (i, task) in tasks.indexed) task.id: i};
    return tasks.toList()
      ..sort((a, b) {
        final day = a.date.compareTo(b.date);
        if (day != 0) return day;
        final time = (a.time ?? '').compareTo(b.time ?? '');
        return time != 0 ? time : order[a.id]!.compareTo(order[b.id]!);
      });
  }
}
