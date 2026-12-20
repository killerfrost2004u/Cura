import '../../domain/entities/adhd_workspace.dart';

class AdhdWorkspaceModel {
  static Map<String, dynamic> encode(AdhdWorkspace w) => {
        'nextId': w.nextId,
        'tasks': [
          for (final t in w.tasks)
            {
              'id': t.id,
              'name': t.name,
              'arabic': t.arabic,
              'date': t.date.toIso8601String(),
              'time': t.time,
              'category': t.category.name,
              'high': t.high,
              'minutes': t.minutes,
              'steps': t.steps,
              'completedAt': t.completedAt?.toUtc().toIso8601String()
            }
        ],
        'thoughts': [
          for (final n in w.thoughts)
            {
              'id': n.id,
              'text': n.text,
              'createdAt': n.createdAt.toUtc().toIso8601String()
            }
        ]
      };
  static AdhdWorkspace decode(Map<String, dynamic> data) => AdhdWorkspace([
        for (final t in data['tasks'] as List)
          AdhdTask(
              id: t['id'],
              name: t['name'],
              arabic: t['arabic'],
              date: DateTime.parse(t['date']),
              time: t['time'],
              category: TaskCategory.values.byName(t['category']),
              high: t['high'],
              minutes: t['minutes'],
              steps: t['steps'],
              completedAt: t['completedAt'] == null
                  ? null
                  : DateTime.parse(t['completedAt']).toLocal())
      ], [
        for (final n in data['thoughts'] as List)
          CapturedThought(
              n['id'], n['text'], DateTime.parse(n['createdAt']).toLocal())
      ], nextId: data['nextId'] as int);
}
