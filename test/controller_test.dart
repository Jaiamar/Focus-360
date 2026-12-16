import 'dart:io';
import 'dart:ffi';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/open.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:focus30/app/controller.dart';
import 'package:focus30/data/database.dart';
import 'package:focus30/data/backup.dart';
import 'package:focus30/domain/models.dart';

void configureSqlite() {
  final path = Platform.environment['FOCUS30_SQLITE_LIBRARY'];
  if (Platform.isWindows && path != null) {
    open.overrideFor(OperatingSystem.windows, () => DynamicLibrary.open(path));
  }
}

void main() {
  late AppDatabase db;
  late AppController c;
  late DateTime now;
  setUpAll(() {
    tz.initializeTimeZones();
    configureSqlite();
  });
  setUp(() async {
    now = DateTime.utc(2026, 12, 11, 8);
    db = AppDatabase(NativeDatabase.memory());
    c = AppController(db, clock: () => now);
    await c.load();
    await c.startChallenge(
      'Practice',
      '2026-12-11',
      'Asia/Kolkata',
      defaultHabits('2026-12-11'),
    );
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });
  test('check-in, reload, and undo round trip through SQLite', () async {
    final old = Occurrence.fromJson(
      c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'shower').toJson(),
    );
    await c.log(old.id, result: 'met');
    final restored = await db.load();
    expect(
      restored.complete(restored.occurrences.firstWhere((o) => o.id == old.id)),
      true,
    );
    await c.restoreLog(old);
    expect(
      (await db.load()).occurrences.firstWhere((o) => o.id == old.id).result,
      isNull,
    );
  });
  test('dated revisions preserve logged and historical targets', () async {
    final old = c.data.habits.firstWhere((h) => h.id == 'read').copy();
    final occurrence = c.data
        .onDay(c.today)
        .firstWhere((o) => o.habit.id == 'read');
    await c.log(occurrence.id, manual: 1800);
    final changed = old.copy()..target = 60;
    await c.saveHabit(changed, c.today);
    expect(
      c.data
          .onDay(c.today)
          .firstWhere((o) => o.habit.id == 'read')
          .habit
          .target,
      30,
    );
    expect(
      c.data
          .onDay('2026-12-12')
          .firstWhere((o) => o.habit.id == 'read')
          .habit
          .target,
      60,
    );
    expect(
      c.data.complete(
        c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'read'),
      ),
      true,
    );
    await c.load();
    expect(
      c.data
          .onDay(c.today)
          .firstWhere((o) => o.habit.id == 'read')
          .habit
          .target,
      30,
    );
  });
  test('archive stops future occurrences and retains past credit', () async {
    final o = c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'shower');
    await c.log(o.id, result: 'met');
    await c.archiveHabit('shower');
    expect(c.data.onDay(c.today).any((o) => o.habit.id == 'shower'), true);
    expect(
      c.data.onDay('2026-12-12').any((o) => o.habit.id == 'shower'),
      false,
    );
    expect(
      (await db.load())
          .onDay(c.today)
          .firstWhere((o) => o.habit.id == 'shower')
          .result,
      'met',
    );
  });
  test('future writes and type changes with history are rejected', () async {
    final future = c.data.onDay('2026-12-12').first;
    await expectLater(c.log(future.id, value: 300), throwsFormatException);
    final h = c.data.habits.firstWhere((h) => h.id == 'shower').copy();
    await c.log('shower_${c.today}', result: 'met');
    h.type = HabitType.duration;
    await expectLater(c.saveHabit(h, '2026-12-12'), throwsFormatException);
  });
  test(
    'timer pause, restart, review and duplicate accept do not double-count',
    () async {
      final o = c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'read');
      await c.startTimer(
        mode: 'read',
        label: 'Book',
        minutes: 30,
        occurrenceId: o.id,
      );
      now = now.add(const Duration(minutes: 10));
      await c.pauseTimer();
      now = now.add(const Duration(minutes: 3));
      await c.load();
      expect(c.data.timer!.elapsedAt(now), 600);
      await c.resumeTimer();
      now = now.add(const Duration(minutes: 10));
      await c.finishTimer();
      await c.acceptTimer(1200);
      await expectLater(c.acceptTimer(1200), throwsStateError);
      await c.log(o.id, manual: 600);
      expect(
        c.data.secondsFor(
          c.data.occurrences.firstWhere((row) => row.id == o.id),
        ),
        1800,
      );
      expect(c.data.sessions.length, 1);
    },
  );
  test('excuse cannot hide linked timer credit', () async {
    final o = c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'read');
    await c.startTimer(
      mode: 'read',
      label: 'Book',
      minutes: 1,
      occurrenceId: o.id,
    );
    await expectLater(c.log(o.id, result: 'excused'), throwsFormatException);
    now = now.add(const Duration(minutes: 1));
    await c.finishTimer();
    await c.acceptTimer(60);
    await expectLater(c.log(o.id, result: 'excused'), throwsFormatException);
  });
  test('reading session and book updates are atomic and bounded', () async {
    await c.saveBook(Book(id: 'book', title: 'A book', total: 100, page: 95));
    await c.startTimer(
      mode: 'read',
      label: 'Book',
      minutes: 30,
      bookId: 'book',
    );
    now = now.add(const Duration(minutes: 10));
    await c.finishTimer();
    await expectLater(c.acceptTimer(600, pages: 6), throwsFormatException);
    expect(c.data.books.single.page, 95);
    expect(c.data.sessions, isEmpty);
    expect(c.data.timer, isNotNull);
    await c.acceptTimer(600, pages: 5);
    expect(c.data.books.single.status, 'Finished');
    await c.deleteSession(c.data.sessions.single.id);
    expect(c.data.books.single.page, 95);
    expect(c.data.books.single.status, 'Reading');
  });
  test('database rolls back a failed replacement', () async {
    final before = await db.load();
    final invalid = AppData()
      ..sessions = [
        FocusSession(
          id: 'broken',
          day: c.today,
          label: 'Broken',
          mode: 'custom',
          seconds: 30,
          occurrenceId: 'missing',
        ),
      ];
    await expectLater(db.save(invalid, previous: c.data), throwsA(anything));
    expect((await db.load()).toJson(), before.toJson());
  });
  test('validated restore replaces, then survives reopening', () async {
    final backup = exportBackup(c.data);
    await c.replace(AppData());
    expect(c.data.onboarded, false);
    await c.replace(importBackup(backup));
    await c.load();
    expect(c.data.habits.length, 16);
    expect(c.data.challenges.single.closedOn, isNull);
    now = DateTime.utc(2027, 1, 11, 8);
    await c.ensureDates();
    expect(c.data.onDay('2027-01-11'), isNotEmpty);
  });
  test('user name survives restart and can be edited', () async {
    await c.saveUserName('Amar');
    expect((await db.load()).userName, 'Amar');
    await c.saveUserName('Asha');
    await c.load();
    expect(c.data.userName, 'Asha');
  });
  test('reset clears history, settings, and an active timer on disk', () async {
    await c.saveUserName('Asha');
    final shower = c.data
        .onDay(c.today)
        .firstWhere((o) => o.habit.id == 'shower');
    await c.log(shower.id, result: 'met');
    await c.startTimer(mode: 'custom', label: 'Focus', minutes: 1);
    await c.change((d) {
      d.theme = 'dark';
      d.reminders = true;
    });
    await c.resetApp();
    expect(c.data.toJson(), AppData().toJson());
    await c.load();
    expect(c.data.toJson(), AppData().toJson());
  });
  test('wake-up can be ticked without a recorded time', () async {
    final o = c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'wake');
    await c.log(o.id, result: 'met');
    final saved = (await db.load())
        .onDay(c.today)
        .firstWhere((row) => row.id == o.id);
    expect(saved.value, isNull);
    expect(c.data.complete(saved), isTrue);
  });
  test(
    'deleting a habit removes its linked history and recalculates reports',
    () async {
      final o = c.data.onDay(c.today).firstWhere((o) => o.habit.id == 'read');
      await c.startTimer(
        mode: 'read',
        label: 'Book',
        minutes: 1,
        occurrenceId: o.id,
      );
      now = now.add(const Duration(minutes: 1));
      await c.finishTimer();
      await c.acceptTimer(60);
      expect(c.data.sessions.length, 1);
      await c.deleteHabit('read');
      await c.load();
      expect(c.data.habits.any((h) => h.id == 'read'), isFalse);
      expect(c.data.occurrences.any((row) => row.habit.id == 'read'), isFalse);
      expect(c.data.sessions, isEmpty);
    },
  );
}
