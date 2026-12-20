import 'package:cura/features/reminders/data/datasources/local_plan_source.dart';
import 'package:cura/features/reminders/data/models/plan_model.dart';
import 'package:cura/features/reminders/domain/entities/plan.dart';
import 'package:cura/features/reminders/presentation/cubit/planner_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Schedule day stepping stops at both date picker limits', () {
    final days = ScheduleCubit(ScheduleCubit.firstDay);
    addTearDown(days.close);
    days.shift(-1);
    expect(days.state, ScheduleCubit.firstDay);
    days.jump(ScheduleCubit.lastDay);
    days.shift(1);
    expect(days.state, ScheduleCubit.lastDay);
    days.shift(-1);
    expect(days.state, DateTime(2200, 12, 30));
  });

  test(
      'Legacy samples stay quiet until edited and become unread again when due',
      () {
    final now = DateTime(2030, 1, 1);
    final json = PlanModel(const MockPlanSource().seed(now)).toJson();
    for (final row in json['entries'] as List) {
      (row as Map).remove('untouchedSample');
    }
    final plan = PlanModel.fromJson(json).value;
    expect(plan.notices(now).where((n) => n.entry != null), isEmpty);
    final sample = plan.entries.first;
    final edited =
        PlanEntry(id: sample.id, title: 'Bring notes', at: sample.local);
    final next = plan.replace(sample.id, edited);
    final notice = next.notices(now).singleWhere((n) => n.entry != null);
    final restored =
        PlanModel.fromJson(PlanModel(next.withRead([notice.id])).toJson())
            .value;
    expect(restored.notices(now).first.id, notice.id);
    final due = restored
        .notices(sample.local)
        .singleWhere((n) => n.entry?.id == sample.id);
    expect(due.due, isTrue);
    expect(restored.read, isNot(contains(due.id)));
  });

  test(
      'Overlapping writes survive a fresh secure source without crossing accounts',
      () async {
    const storage = FlutterSecureStorage();
    final source = LocalPlanSource(storage);
    PlanModel model(String id) => PlanModel(Plan(entries: [
          PlanEntry(id: id, title: id, at: DateTime.utc(2028, 1, 1, 23, 30))
        ]));
    await Future.wait([
      source.save('demo.a', model('first')),
      source.save('live.a', model('second')),
      source.save('demo.a', model('latest'))
    ]);
    final fresh = LocalPlanSource(storage);
    expect((await fresh.load('demo.a'))!.value.entries.single.title, 'latest');
    expect((await fresh.load('live.a'))!.value.entries.single.title, 'second');
    expect(await fresh.load('demo.b'), isNull);
    expect(fresh.temporary, isFalse);
  });
}
