import 'package:cura/core/services/secure_collection.dart';
import 'package:cura/features/focus/domain/focus_timer.dart';
import 'package:cura/features/focus/data/local_focus_repository.dart';
import 'package:cura/features/focus/presentation/focus_cubit.dart';
import 'package:cura/features/mood_tracking/domain/check_ins.dart';
import 'package:cura/features/mood_tracking/data/local_check_repository.dart';
import 'package:cura/features/mood_tracking/presentation/check_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const db = FlutterSecureStorage();
  const key = LocalFocusRepository.key;
  late int now;
  late bool active;
  late ManageTimer timers;
  late ManageChecks checks;
  late FocusCubit c;
  late CheckCubit records;
  bool allowed() => active;
  setUp(() {
    now = 1700000000000;
    active = true;
    timers =
        ManageTimer(LocalFocusRepository(SecureCollection(db, key)), () => now);
    checks = ManageChecks(
        LocalCheckRepository(SecureCollection(db, LocalCheckRepository.key)),
        () => DateTime.fromMillisecondsSinceEpoch(now));
    c = FocusCubit(timers, 'a', allowed);
    records = CheckCubit(checks, 'a', allowed);
  });
  tearDown(() async {
    if (!c.isClosed) await c.close();
    await records.close();
  });
  test('defaults and whole minute bounds', () {
    expect(TimerMode.values.map((m) => FocusTimer(mode: m).total ~/ 60000),
        [25, 5, 15]);
    for (final n in [0, 91]) {
      expect(() => FocusTimer(minutes: n), throwsFormatException);
    }
    for (final n in [1, 90]) {
      expect(FocusTimer(minutes: n).total, n * 60000);
    }
  });
  test('immediate pause restores the same session even at full duration',
      () async {
    await c.load();
    await c.toggle();
    final id = c.state.timer!.id;
    await c.toggle();
    await c.load();
    expect(c.state.timer!.paused, isTrue);
    now += 10000;
    await c.toggle();
    expect(c.state.timer!.id, id);
    expect(c.state.left, 1500000);
  });
  test('reset on deadline saves the session before changing mode', () async {
    await c.load();
    await c.toggle();
    now += 1500000;
    await c.reset(mode: TimerMode.longBreak);
    expect(c.state.timer!.sessions.values, [now]);
    expect(c.state.seconds, 900);
    await c.load();
    expect(c.state.timer!.sessions.values, [now]);
  });
  test('pause preserves partial seconds, resume and reset survive reload',
      () async {
    await c.load();
    await c.toggle();
    final id = c.state.timer!.id;
    now += 1537;
    c.tick();
    expect(c.state.seconds, 1499);
    await c.toggle();
    now += 9999999;
    await c.load();
    expect(c.state.left, 1498463);
    await c.toggle();
    expect(c.state.timer!.id, id);
    expect(c.state.timer!.deadline, now + 1498463);
    await c.reset();
    now += 1600000;
    await c.load();
    expect(c.state.seconds, 1500);
    expect(c.state.timer!.sessions, isEmpty);
  });
  test('mode and duration changes cancel running intervals and exclude breaks',
      () async {
    await c.load();
    await c.toggle();
    await c.reset(minutes: 90);
    expect(c.state.seconds, 5400);
    expect(c.state.timer!.deadline, isNull);
    for (final m in [TimerMode.shortBreak, TimerMode.longBreak]) {
      await c.toggle();
      await c.reset(mode: m);
      expect(c.state.timer!.deadline, isNull);
      await c.toggle();
      now += 10000000;
      await c.load();
      expect(c.state.timer!.sessions, isEmpty);
      expect(c.state.seconds, 0);
    }
    await c.reset(mode: TimerMode.focus);
    expect(c.state.seconds, 5400);
  });
  test('background resume and simultaneous restoration commit once at deadline',
      () async {
    await c.load();
    await c.toggle();
    final deadline = c.state.timer!.deadline!;
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    now += 12345;
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(c.state.left, 1500000 - 12345);
    c.didChangeAppLifecycleState(AppLifecycleState.paused);
    now += 2000000;
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    final restored = await timers.apply('a', allowed);
    expect(restored.sessions.values, [deadline]);
    expect(c.state.timer!.deadline, isNull);
    await c.toggle();
    now += 1500000;
    await c.toggle();
    expect(c.state.timer!.sessions.length, 2);
    expect(c.state.timer!.deadline, isNull);
  });
  test('restoring running timer after disposal is account specific', () async {
    await c.load();
    await c.toggle();
    await c.close();
    now += 17456;
    final a = await timers.apply('a', allowed);
    expect(a.left(now), 1500000 - 17456);
    expect((await timers.apply('b', allowed)).deadline, isNull);
    now += 2000000;
    expect((await timers.apply('a', allowed)).sessions.length, 1);
    expect((await timers.apply('b', allowed)).sessions, isEmpty);
  });
  test('failed completion write retries from unchanged deadline', () async {
    final storage = _Storage();
    String? raw;
    bool fail = false;
    when(() => storage.read(key: key)).thenAnswer((_) async => raw);
    when(() => storage.write(key: key, value: any(named: 'value')))
        .thenAnswer((call) async {
      if (fail) throw StateError('write');
      raw = call.namedArguments[#value] as String;
    });
    final other = FocusCubit(
        ManageTimer(
            LocalFocusRepository(SecureCollection(storage, key)), () => now),
        'a',
        allowed);
    addTearDown(other.close);
    await other.load();
    await other.toggle();
    fail = true;
    now += 1600000;
    await other.load();
    expect(other.state.failed, isTrue);
    expect(other.state.timer!.sessions, isEmpty);
    fail = false;
    await other.load();
    await other.load();
    expect(other.state.timer!.sessions.length, 1);
  });
  test('corrupt snapshots remain untouched', () async {
    for (final raw in ['{', '{"a":null}', '{"a":{"sessions":{}}}']) {
      await db.write(key: key, value: raw);
      await c.load();
      expect(c.state.failed, isTrue);
      expect(await db.read(key: key), raw);
    }
  });
  test('original check ranges, required choice and optional notes', () async {
    await records.load();
    expect(await records.save(CheckKind.focus, null, 'note'), isFalse);
    for (final kind in CheckKind.values) {
      final count = kind == CheckKind.focus ? 3 : 5;
      for (var i = 0; i < count; i++) {
        expect(await records.save(kind, i, ''), isTrue);
      }
      expect(await records.save(kind, count, ''), isFalse);
      expect(records.state.history(kind).length, count);
    }
  });
  test(
      'concurrent writes restore newest first across independent histories and accounts',
      () async {
    await Future.wait([
      checks.save('a', allowed, CheckKind.mood, 1, '  first  '),
      checks.save('b', allowed, CheckKind.focus, 2, 'private'),
      checks.save('a', allowed, CheckKind.focus, 0, 'line\nline'),
    ]);
    now -= 1000;
    await checks.save('a', allowed, CheckKind.mood, 4, 'earlier');
    await records.load();
    expect(records.state.history(CheckKind.mood).map((e) => e.note),
        ['first', 'earlier']);
    expect(records.state.history(CheckKind.focus).single.note, 'line\nline');
    expect((await checks.load('b', allowed)).single.note, 'private');
  });
  test('queued work cannot persist after session invalidation', () async {
    await records.load();
    await c.load();
    final pending = records.save(CheckKind.focus, 1, 'discard');
    final start = c.toggle();
    active = false;
    expect(await pending, isFalse);
    await start;
    active = true;
    expect(await checks.load('a', allowed), isEmpty);
    expect((await timers.apply('a', allowed)).deadline, isNull);
  });
}
