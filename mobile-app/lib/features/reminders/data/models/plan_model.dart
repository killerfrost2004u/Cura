import '../../domain/entities/plan.dart';

class PlanModel {
  const PlanModel(this.value);
  final Plan value;
  factory PlanModel.fromJson(Map<String, dynamic> data) {
    if (data['schema'] != 1) throw const FormatException('Unknown plan format');
    return PlanModel(Plan(
        entries: (data['entries'] as List).cast<Map<String, dynamic>>().map(
            (e) => PlanEntry(
                id: e['id'] as String,
                // Earlier records identified untouched samples by ID alone.
                untouchedSample: e['untouchedSample'] as bool? ??
                    ((e['id'] as String).startsWith('seed') &&
                        e['progress'] == Progress.scheduled.name),
                title: e['title'] as String,
                arabic: e['ar'] as String?,
                at: DateTime.parse(e['utc'] as String),
                kind: EntryKind.values.byName(e['kind'] as String),
                category: Category.values.byName(e['category'] as String),
                high: e['high'] as bool,
                progress: Progress.values.byName(e['progress'] as String))),
        favorites: (data['favorites'] as List)
            .cast<String>()
            .map(Shortcut.values.byName),
        read: (data['read'] as List).cast<String>()));
  }
  Map<String, dynamic> toJson() => {
        'schema': 1,
        'entries': [
          for (final item in value.entries)
            {
              'id': item.id,
              'untouchedSample': item.untouchedSample,
              'title': item.title,
              'ar': item.arabic,
              'utc': item.utc.toIso8601String(),
              'kind': item.kind.name,
              'category': item.category.name,
              'high': item.high,
              'progress': item.progress.name
            }
        ],
        'favorites': value.favorites.map((f) => f.name).toList(),
        'read': value.read.toList()
      };
}
