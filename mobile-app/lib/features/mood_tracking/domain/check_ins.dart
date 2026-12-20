enum CheckKind { focus, mood }

enum FocusLevel { light, steady, deep }

enum Mood { struggling, low, okay, good, great }

class CheckIn {
  CheckIn(this.kind, this.value, this.note, this.at) {
    final count =
        kind == CheckKind.focus ? FocusLevel.values.length : Mood.values.length;
    RangeError.checkValueInInterval(value, 0, count - 1);
  }
  final CheckKind kind;
  final int value;
  final String note;
  final DateTime at;
}

abstract interface class CheckRepository {
  Future<List<CheckIn>> access(String account, bool Function() active,
      [CheckIn? add]);
}

class ManageChecks {
  ManageChecks(this.repository, this.now);
  final CheckRepository repository;
  final DateTime Function() now;
  Future<List<CheckIn>> load(String account, bool Function() active) =>
      repository.access(account, active);
  Future<List<CheckIn>> save(String account, bool Function() active,
      CheckKind kind, int? value, String note) async {
    if (value == null) throw const FormatException('Selection required');
    return repository.access(
        account, active, CheckIn(kind, value, note.trim(), now()));
  }
}
