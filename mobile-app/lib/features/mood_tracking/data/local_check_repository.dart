import '../../../core/services/secure_collection.dart';
import '../domain/check_ins.dart';

class CheckModel {
  static CheckIn decode(Map<String, dynamic> row) => CheckIn(
      CheckKind.values.byName(row['kind'] as String),
      row['value'] as int,
      row['note'] as String,
      DateTime.fromMicrosecondsSinceEpoch(row['at'] as int));
  static Map<String, dynamic> encode(CheckIn entry) => {
        'kind': entry.kind.name,
        'value': entry.value,
        'note': entry.note,
        'at': entry.at.microsecondsSinceEpoch
      };
}

class LocalCheckRepository implements CheckRepository {
  LocalCheckRepository(this.source);
  static const key = 'cura.local.checkins.v1';
  final SecureCollection source;
  @override
  Future<List<CheckIn>> access(String account, bool Function() active,
          [CheckIn? add]) =>
      source.transact<List<CheckIn>>(account, active, (data) {
        final rows = <CheckIn>[
          if (add != null) add,
          if (data != null)
            ...(data['entries'] as List)
                .cast<Map<String, dynamic>>()
                .map(CheckModel.decode)
        ];
        // Preserve insertion order for equal timestamps.
        final ordered = rows.indexed.toList()
          ..sort((a, b) {
            final time = b.$2.at.compareTo(a.$2.at);
            return time == 0 ? a.$1.compareTo(b.$1) : time;
          });
        return List.unmodifiable(ordered.map((e) => e.$2));
      }, (rows) => {'entries': rows.map(CheckModel.encode).toList()},
          writing: add != null);
}
