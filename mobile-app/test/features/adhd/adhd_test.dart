import 'dart:async';
import 'package:cura/core/services/auth_session_service.dart';
import 'package:cura/features/adhd/data/datasources/local_adhd_source.dart';
import 'package:cura/features/adhd/data/repositories/local_adhd_repository.dart';
import 'package:cura/features/adhd/domain/entities/adhd_workspace.dart';
import 'package:cura/features/adhd/domain/usecases/manage_adhd.dart';
import 'package:cura/features/adhd/presentation/cubit/adhd_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  final day = DateTime(2030, 1, 2);
  const storage = FlutterSecureStorage();
  LocalAdhdRepository repository([FlutterSecureStorage db = storage]) =>
      LocalAdhdRepository(LocalAdhdSource(db), const MockAdhdSource());
  late ManageAdhd manage;
  late AdhdCubit c;
  late AuthSessionService session;
  bool allowed = true;
  setUp(() {
    allowed = true;
    session = AuthSessionService.mock(initialUid: 'shared');
    manage = ManageAdhd(repository(), clock: () => day);
    c = AdhdCubit(manage, 'demo.a', session, () => allowed);
  });
  tearDown(() async {
    if (!c.isClosed) await c.close();
    await session.dispose();
  });
  AdhdWorkspace data() => c.state.workspace!;
  test('seeds bilingual tasks once and restores intentionally empty lists',
      () async {
    await c.load();
    expect(data().tasks.map((t) => t.minutes), [25, 15]);
    expect(data().tasks.map((t) => t.label(true)),
        ['خطط للأسبوع القادم', 'رتّب المكتب']);
    for (final task in data().tasks) {
      await c.submit(manage.changeTask(task.id, delete: true));
    }
    final restored = await repository().transact('demo.a', day, () => true);
    expect(restored.tasks, isEmpty);
    expect(restored.thoughts, isEmpty);
  });
  test('validates trimmed titles and duration boundaries, edits persist',
      () async {
    await c.load();
    for (final n in [0, 241]) {
      expect(await c.submit(manage.save(name: 'name', minutes: n)), false);
    }
    expect(await c.submit(manage.save(name: '  ', minutes: 1)), false);
    expect(await c.submit(manage.save(name: '  alpha ', minutes: 1)), true);
    expect(data().tasks.last.name, 'alpha');
    expect(data().scheduled.first.name, 'alpha');
    expect(data().current!.id, 't1');
    await c.submit(manage.save(
        id: data().tasks.last.id,
        name: 'beta',
        minutes: 240,
        high: true,
        category: TaskCategory.wellness,
        steps: 'first\nsecond'));
    await c.load();
    final t = data().tasks.last;
    expect([t.name, t.high, t.minutes, t.category, t.steps],
        ['beta', true, 240, TaskCategory.wellness, 'first\nsecond']);
  });
  test('pause, advance, finish and undo by stored order', () async {
    await c.load();
    c.toggleRunning();
    expect(c.state.running, 't1');
    c.toggleRunning();
    expect(c.state.running, isNull);
    c.toggleRunning();
    await c.submit(manage.changeTask('t1'));
    expect(c.state.running, isNull);
    expect(data().current!.id, 't2');
    await c.submit(manage.changeTask('t2'));
    expect(data().current, isNull);
    expect(data().completed, 2);
    await c.submit(manage.changeTask('t1'));
    expect(data().current!.id, 't1');
    expect(data().completed, 1);
  });
  test('deleting running task clears running identity', () async {
    await c.load();
    c.toggleRunning();
    await c.submit(manage.changeTask('t1', delete: true));
    expect(c.state.running, isNull);
    expect(data().current!.id, 't2');
  });
  test('newest first, multiline thoughts and duplicate submission guard',
      () async {
    await c.load();
    expect(await c.submit(manage.capture('   ')), false);
    final first = c.submit(manage.capture('one'));
    expect(await c.submit(manage.capture('one')), false);
    expect(await first, true);
    await c.submit(manage.capture(' two\nlines '));
    expect(data().thoughts.map((n) => n.text), ['two\nlines', 'one']);
  });
  test('conversion survives reload exactly once with local defaults', () async {
    await c.load();
    await c.submit(manage.capture('idea'));
    final convert = manage.convert(data().thoughts.single.id);
    final result = c.submit(convert);
    expect(await c.submit(convert), false);
    expect(await result, true);
    expect(await c.submit(convert), false);
    await c.load();
    expect(data().thoughts, isEmpty);
    expect(data().tasks.length, 3);
    final t = data().tasks.last;
    expect([t.name, t.category, t.high, t.minutes, t.date, t.time, t.done],
        ['idea', TaskCategory.personal, false, 25, day, null, false]);
  });
  test(
      'failed conversion leaves persisted thought intact and retry writes one aggregate',
      () async {
    final db = _Storage();
    String? raw;
    bool fail = false;
    int writes = 0;
    when(() => db.read(key: LocalAdhdSource.key)).thenAnswer((_) async => raw);
    when(() => db.write(key: LocalAdhdSource.key, value: any(named: 'value')))
        .thenAnswer((call) async {
      writes++;
      if (fail) throw StateError('unavailable');
      raw = call.namedArguments[#value] as String;
    });
    final a = ManageAdhd(repository(db), clock: () => day);
    final other = AdhdCubit(a, 'demo.a', session, () => true);
    addTearDown(other.close);
    await other.load();
    await other.submit(a.capture('retain'));
    final before = raw;
    final convert = a.convert(other.state.workspace!.thoughts.single.id);
    fail = true;
    expect(await other.submit(convert), false);
    expect(raw, before);
    expect(other.state.failed, true);
    expect(other.state.workspace!.thoughts.single.text, 'retain');
    fail = false;
    expect(await other.submit(convert), true);
    expect(writes, 4);
    expect(other.state.workspace!.tasks.length, 3);
    expect(other.state.workspace!.thoughts, isEmpty);
  });
  test(
      'serialized changes survive cross-account and same-account overlap without touching plans',
      () async {
    await storage.write(key: 'cura.local.plans.v1', value: 'unchanged');
    final r = manage.repository;
    await Future.wait([
      for (final key in ['demo.a', 'demo.b', 'demo.a'])
        r.transact(key, day, () => true, manage.capture(key))
    ]);
    await c.load();
    expect(data().thoughts.map((n) => n.text), ['demo.a', 'demo.a']);
    expect(
        (await repository().transact('demo.b', day, () => true))
            .thoughts
            .single
            .text,
        'demo.b');
    expect(await storage.read(key: 'cura.local.plans.v1'), 'unchanged');
  });
  test('corrupt storage is never reseeded and load can recover', () async {
    for (final bad in ['{', '{"demo.a":null}', '{"demo.a":{"tasks":[]}}']) {
      await storage.write(key: LocalAdhdSource.key, value: bad);
      expect(await c.load(), false);
      expect(c.state.failed, true);
      expect(await storage.read(key: LocalAdhdSource.key), bad);
    }
    await storage.delete(key: LocalAdhdSource.key);
    expect(await c.load(), true);
  });
  for (final event in ['logout', 'mode change', 'dispose']) {
    test('queued save cancelled on $event', () async {
      await c.load();
      final pending = c.submit(manage.capture('cancel'));
      if (event == 'logout') session.clearSession();
      if (event == 'mode change') allowed = false;
      if (event == 'dispose') await c.close();
      expect(await pending, false);
      expect((await repository().transact('demo.a', day, () => true)).thoughts,
          isEmpty);
    });
  }
  test('account change during secure read prevents stale seed write', () async {
    final db = _Storage();
    final read = Completer<String?>();
    final started = Completer<void>();
    when(() => db.read(key: LocalAdhdSource.key)).thenAnswer((_) {
      started.complete();
      return read.future;
    });
    final other =
        AdhdCubit(ManageAdhd(repository(db)), 'demo.a', session, () => true);
    addTearDown(other.close);
    final pending = other.load();
    await started.future;
    session.setSessionUid('other');
    read.complete(null);
    expect(await pending, false);
    expect(other.state.workspace, isNull);
    verifyNever(
        () => db.write(key: LocalAdhdSource.key, value: any(named: 'value')));
  });
}
