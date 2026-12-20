import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/entities/plan.dart';
import '../models/plan_model.dart';

/// The account identifiers and free text stay inside the secure value.
/// Unsupported environments use memory only, never SharedPreferences.
class LocalPlanSource {
  LocalPlanSource(this._storage);
  final FlutterSecureStorage _storage;
  static const _key = 'cura.local.plans.v1';
  bool _temporary = false;
  bool get temporary => _temporary;
  String? _memory;
  Future<void> _pending = Future.value();

  Future<Map<String, dynamic>> _read() async {
    String? raw;
    try {
      raw = _temporary ? _memory : await _storage.read(key: _key);
    } on MissingPluginException {
      _temporary = true;
      raw = _memory;
    }
    return raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<PlanModel?> load(String account) async {
    await _pending;
    final record = (await _read())[account];
    return record == null
        ? null
        : PlanModel.fromJson(record as Map<String, dynamic>);
  }

  Future<void> save(String account, PlanModel model) {
    final write = _pending.then((_) async {
      final records = await _read();
      records[account] = model.toJson();
      final encoded = jsonEncode(records);
      if (_temporary) {
        _memory = encoded;
      } else {
        await _storage.write(key: _key, value: encoded);
      }
    });
    _pending = write.catchError((Object _) {});
    return write;
  }
}

class MockPlanSource {
  const MockPlanSource();
  Plan seed(DateTime day) {
    DateTime at(int hour, [int minute = 0]) =>
        DateTime(day.year, day.month, day.day, hour, minute);
    return Plan(entries: [
      PlanEntry(
          id: 'seedR1',
          untouchedSample: true,
          title: 'Take morning medication',
          arabic: 'موعد دواء الصباح',
          at: at(9),
          category: Category.medication),
      PlanEntry(
          id: 'seedR2',
          untouchedSample: true,
          title: 'Drink a glass of water',
          arabic: 'اشرب كوبًا من الماء',
          at: at(11, 30),
          category: Category.wellness),
      PlanEntry(
          id: 'seedE1',
          untouchedSample: true,
          title: 'Morning check-in',
          arabic: 'متابعة الصباح',
          at: at(8),
          kind: EntryKind.event),
      PlanEntry(
          id: 'seedE2',
          untouchedSample: true,
          title: 'Afternoon walk',
          arabic: 'نزهة بعد الظهر',
          at: at(15),
          kind: EntryKind.event,
          category: Category.wellness)
    ]);
  }
}
