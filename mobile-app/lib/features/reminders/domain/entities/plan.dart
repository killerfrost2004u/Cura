enum EntryKind { reminder, event }

enum Category { personal, medication, wellness }

enum Progress { scheduled, snoozed, completed }

enum Shortcut { reminders, timer, chat, apps }

enum NoticeCategory { reminders, devices, privacy }

class PlanEntry {
  PlanEntry(
      {required this.id,
      required this.title,
      required DateTime at,
      this.kind = EntryKind.reminder,
      this.category = Category.personal,
      this.high = false,
      this.untouchedSample = false,
      this.progress = Progress.scheduled,
      this.arabic})
      : utc = at.toUtc();
  final String id, title;
  final String? arabic;
  final DateTime utc;
  final EntryKind kind;
  final Category category;
  final Progress progress;
  final bool high;
  final bool untouchedSample;
  DateTime get local => utc.toLocal();
  bool get done => progress == Progress.completed;
  bool onDay(DateTime date) {
    final d = local;
    return d.year == date.year && d.month == date.month && d.day == date.day;
  }

  PlanEntry change(Progress status, {DateTime? at}) => PlanEntry(
      id: id,
      title: title,
      arabic: arabic,
      at: at ?? utc,
      kind: kind,
      category: category,
      high: high,
      progress: status);
}

class Notice {
  const Notice(this.id, this.category, {this.entry, this.due = false});
  final String id;
  final NoticeCategory category;
  final PlanEntry? entry;
  final bool due;
}

/// The inbox projects the latest event for each entry. A new due time, a
/// change or completion replaces that event and starts it unread.
class Plan {
  Plan(
      {required Iterable<PlanEntry> entries,
      Iterable<Shortcut> favorites = Shortcut.values,
      Iterable<String> read = const []})
      : entries = List.unmodifiable(entries),
        favorites = List.unmodifiable(favorites),
        read = Set.unmodifiable(read);
  final List<PlanEntry> entries;
  final List<Shortcut> favorites;
  final Set<String> read;

  List<PlanEntry> items(EntryKind kind, {DateTime? day, Category? category}) =>
      entries
          .where((e) =>
              e.kind == kind &&
              (day == null || e.onDay(day)) &&
              (category == null || e.category == category))
          .toList()
        ..sort((a, b) => a.utc.compareTo(b.utc));

  List<Notice> notices(DateTime now) {
    final result = <Notice>[];
    for (final item in entries) {
      final due = !item.done && !item.utc.isAfter(now);
      if (item.untouchedSample && !due) {
        continue;
      }
      result.add(Notice('${item.id}:${due ? 'due' : item.progress.name}',
          NoticeCategory.reminders,
          entry: item, due: due));
    }
    result.sort((a, b) => b.entry!.utc.compareTo(a.entry!.utc));
    return result
      ..addAll(const [
        Notice('n1', NoticeCategory.reminders),
        Notice('n2', NoticeCategory.devices),
        Notice('n3', NoticeCategory.privacy)
      ]);
  }

  Plan replace(String id, PlanEntry? item) => Plan(
          entries: [
            for (final old in entries)
              if (old.id != id) old,
            if (item != null) item
          ],
          favorites: favorites,
          read: read.where((key) => !key.startsWith('$id:')));
  Plan withFavorites(Iterable<Shortcut> ordered) =>
      Plan(entries: entries, favorites: ordered, read: read);
  Plan withRead(Iterable<String> ids) =>
      Plan(entries: entries, favorites: favorites, read: ids);
}
