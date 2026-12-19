import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:focus30/domain/models.dart';
import 'package:focus30/domain/reports.dart';
import 'package:focus30/data/backup.dart';
import 'package:focus30/services/reminders.dart';

void main() {
  setUpAll(tz.initializeTimeZones);
  AppData fixture() => AppData()
    ..habits = defaultHabits('2026-12-11')
    ..generate('2026-12-11', '2026-12-13');
  test('inclusive calendar ranges cross years and leap days', () {
    expect(shiftDay('2026-12-12', 29), '2027-01-10');
    expect(shiftDay('2024-02-28', 1), '2024-02-29');
    expect(daysBetween('2026-03-07', '2026-03-09'), 2);
    expect(() => parseDay('2026-02-30'), throwsFormatException);
  });
  test('older single distraction choice becomes a tracked app', () {
    final old = AppData().toJson()..remove('distractionApps');
    old['distractionPackage'] = 'com.instagram.android';
    old['distractionName'] = 'Instagram';
    final migrated = AppData.fromJson(old);
    expect(migrated.distractionApps, [
      {'package': 'com.instagram.android', 'name': 'Instagram'},
    ]);
    migrated.distractionApps.add({'package': 'com.example.video', 'name': 'Video'});
    expect(AppData.fromJson(migrated.toJson()).distractionApps.length, 2);
  });
  test('challenge dates remain in fixed zone after UTC midnight and DST', () {
    final d = AppData();
    expect(d.today(DateTime.utc(2026, 12, 11, 20)), '2026-12-12');
    d.zone = 'America/New_York';
    expect(d.today(DateTime.utc(2026, 3, 8, 4, 30)), '2026-03-07');
    expect(d.today(DateTime.utc(2026, 3, 8, 7, 30)), '2026-03-08');
  });
  test('all 16 seeds are unique, avoidance stays unconfirmed', () {
    final d = fixture();
    expect(d.habits.length, 16);
    expect(d.habits.map((h) => h.id).toSet().length, 16);
    final o = d.onDay('2026-12-11').firstWhere((o) => o.habit.id == 'sugar');
    expect(d.complete(o), false);
    expect(d.status(o, '2026-12-12'), 'Not confirmed');
  });
  test('a manual tick completes every habit type and can be unchecked', () {
    final d = fixture();
    final rows = d.onDay('2026-12-11');
    for (final type in HabitType.values) {
      final o =
          rows.where((row) => row.habit.type == type).firstOrNull ??
          (Occurrence(
            id: 'count_2026-12-11',
            day: '2026-12-11',
            habit: Habit(
              id: 'count',
              name: 'Count',
              type: HabitType.count,
              category: 'Mind',
              target: 3,
              minute: 600,
              order: 99,
              from: '2026-12-11',
            ),
          ));
      expect(d.complete(o), false);
      o.result = 'met';
      expect(d.complete(o), true, reason: '$type should accept a tick');
      o.result = 'unmet';
      expect(d.complete(o), false, reason: '$type should accept an uncheck');
    }
  });
  test(
    'weighted completion excludes excused and keeps partials incomplete',
    () {
      final d = fixture(), rows = fixture().onDay('2026-12-11');
      for (var i = 0; i < rows.length; i++) {
        final o = d.occurrences.firstWhere((o) => o.id == rows[i].id);
        if (i < 2) {
          o.result = 'excused';
        } else if (i < 12) {
          switch (o.habit.type) {
            case HabitType.duration:
              o.manual = o.habit.target * 60;
            case HabitType.count:
              o.value = o.habit.target;
            case HabitType.time:
              o.value = o.habit.target;
            default:
              o.result = 'met';
          }
        }
      }
      final r = ProgressReport(d, '2026-12-11', '2026-12-11', '2026-12-11');
      expect(r.completed, 10);
      expect(r.eligible.length, 14);
      expect(r.percent, '71%');
      expect(r.excused, 2);
    },
  );
  test('all excused is N/A and reversed ranges are rejected', () {
    final d = fixture();
    for (final o in d.onDay('2026-12-11')) {
      o.result = 'excused';
    }
    expect(
      ProgressReport(d, '2026-12-11', '2026-12-11', '2026-12-11').rate,
      isNull,
    );
    expect(
      () => ProgressReport(d, '2026-12-12', '2026-12-11', '2026-12-11'),
      throwsFormatException,
    );
  });
  test(
    'future custom end date shows upcoming habits without lowering progress',
    () {
      final d = fixture();
      final r = ProgressReport(d, '2026-12-11', '2027-01-28', '2026-12-12');
      expect(r.end, '2027-01-28');
      expect(r.eligible.length, 32);
      expect(r.upcoming, 47 * 16);
      expect(r.dayProgress('2027-01-28').upcoming, 16);
      expect(r.dayProgress('2027-01-28').missed, 0);
      expect(r.text, contains('2027-01-28'));
      expect(r.text, contains('Wake up early · Upcoming'));
      expect(r.csv, contains('"2027-01-28","Wake up early"'));
      final futureOnly = ProgressReport(
        d,
        '2027-01-28',
        '2027-01-28',
        '2026-12-12',
      );
      expect(futureOnly.percent, 'N/A');
      expect(futureOnly.perfectDays, 0);
    },
  );
  test('report lists missed habits and all dated entries in exports', () {
    final d = fixture();
    final first = d.onDay('2026-12-11');
    first.firstWhere((o) => o.habit.id == 'read').result = 'met';
    d.onDay('2026-12-12').firstWhere((o) => o.habit.id == 'sugar').result =
        'excused';
    final r = ProgressReport(d, '2026-12-11', '2026-12-13', '2026-12-13');
    final sugar = r.breakdown.firstWhere((h) => h.name == 'No added sugar');
    expect(sugar.missed, 1);
    expect(sugar.pending, 1);
    expect(sugar.excused, 1);
    expect(
      r.statusFor(first.firstWhere((o) => o.habit.id == 'sugar')),
      'Missed',
    );
    expect(r.statusFor(d.onDay('2026-12-13').first), 'Pending');
    expect(r.text, contains('DAILY DETAILS'));
    expect(r.text, contains('No added sugar · Missed'));
    expect(r.text, contains('Book reading · Completed'));
    expect(r.csv, contains('"Status","Recorded"'));
    expect(r.csv.split('\r\n').length, r.items.length + 1);
    expect(r.csv, contains('"2026-12-11","No added sugar"'));
  });
  test('manual contributions and accepted sessions counted exactly once', () {
    final d = fixture(),
        o = d.onDay('2026-12-11').firstWhere((o) => o.habit.id == 'read');
    o.manual = 10 * 60;
    d.sessions.add(
      FocusSession(
        id: 's',
        day: o.day,
        label: 'Reading',
        mode: 'read',
        seconds: 1200,
        occurrenceId: o.id,
      ),
    );
    expect(d.secondsFor(o), 1800);
    expect(d.complete(o), true);
    final r = ProgressReport(d, o.day, o.day, o.day);
    expect(r.readingMinutes, 30);
    expect(r.focusMinutes, 0);
  });
  test('streak ignores excused days and unresolved current day', () {
    final d = fixture();
    final rows = d.occurrences.where((o) => o.habit.id == 'shower').toList();
    rows[0].result = 'met';
    rows[1].result = 'excused';
    expect(habitStreak(d, 'shower', '2026-12-13'), (current: 1, best: 1));
    rows[2].result = 'unmet';
    expect(habitStreak(d, 'shower', '2026-12-13'), (current: 0, best: 1));
  });
  test('timer uses anchors, clamps overrun and flags clock rollback', () {
    final start = DateTime.utc(2026, 12, 11, 8);
    final t = TimerState(
      id: 't',
      day: '2026-12-11',
      label: 'Focus',
      mode: 'custom',
      target: 1500,
      elapsed: 60,
      anchor: start.millisecondsSinceEpoch,
    );
    expect(t.elapsedAt(start.add(const Duration(minutes: 4))), 300);
    expect(t.elapsedAt(start.add(const Duration(hours: 4))), 1500);
    expect(t.uncertain(start.subtract(const Duration(seconds: 10))), true);
    final reloaded = TimerState.fromJson(jsonDecode(jsonEncode(t.toJson())));
    expect(reloaded.elapsedAt(start.add(const Duration(minutes: 4))), 300);
  });
  test(
    'backup round trip retains data and notes, report does not expose them',
    () {
      final d = fixture();
      d.reflections.add(
        Reflection(day: '2026-12-11', text: 'SECRET REFLECTION'),
      );
      d.occurrences.first.note = 'SECRET NOTE';
      final backup = exportBackup(d), restored = importBackup(backup);
      expect(restored.toJson(), d.toJson());
      final r = ProgressReport(d, '2026-12-11', '2026-12-11', '2026-12-11');
      expect(r.text, contains('1 calendar day'));
      expect(r.text, contains('2026-12-11'));
      expect(r.text, contains('Asia/Kolkata'));
      expect(r.text, isNot(contains('SECRET')));
      expect(r.csv, isNot(contains('SECRET')));
    },
  );
  test(
    'restore rejects newer versions, duplicates, foreign keys and malformed types',
    () {
      final d = fixture();
      final j = jsonDecode(exportBackup(d)) as Map<String, dynamic>;
      j['schemaVersion'] = 999;
      expect(() => importBackup(jsonEncode(j)), throwsFormatException);
      j['schemaVersion'] = 1;
      j['data']['habits'].add(j['data']['habits'][0]);
      expect(() => importBackup(jsonEncode(j)), throwsFormatException);
      final bad = fixture();
      bad.sessions.add(
        FocusSession(
          id: 'bad',
          day: '2026-12-11',
          label: 'bad',
          mode: 'read',
          seconds: 60,
          occurrenceId: 'missing',
        ),
      );
      expect(() => importBackup(exportBackup(bad)), throwsFormatException);
      expect(() => importBackup('{bad'), throwsFormatException);
    },
  );
  test('backup is blocked during active or unreviewed timer', () {
    final d = fixture()
      ..timer = TimerState(
        id: 't',
        day: '2026-12-11',
        label: 'Work',
        mode: 'custom',
        target: 60,
      );
    expect(() => exportBackup(d), throwsStateError);
  });
  test('CSV neutralizes formulas and quotes', () {
    expect(csvCell('=HYPERLINK("x")'), startsWith('"\'='));
    expect(csvCell('  +1'), startsWith('"\'  +'));
    expect(csvCell('Hello, world'), '"Hello, world"');
  });
  test('quiet hours support midnight and exact boundaries', () {
    expect(inQuietHours(1230, 1230, 390), true);
    expect(inQuietHours(0, 1230, 390), true);
    expect(inQuietHours(389, 1230, 390), true);
    expect(inQuietHours(390, 1230, 390), false);
    expect(inQuietHours(720, 1230, 390), false);
    expect(inQuietHours(100, 100, 100), false);
  });
  test(
    'habit alerts keep separate habits at the same time and skip completed ones',
    () {
      final data = fixture();
      final today = data.onDay('2026-12-11');
      final sugar = today.firstWhere((o) => o.habit.id == 'sugar');
      final junk = today.firstWhere((o) => o.habit.id == 'junk');
      expect(sugar.habit.minute, junk.habit.minute);
      expect(
        scheduledHabitAlerts(data, '2026-12-11')
            .where(
              (o) =>
                  o.day == '2026-12-11' && o.habit.minute == sugar.habit.minute,
            )
            .length,
        greaterThan(1),
      );
      sugar.result = 'met';
      junk.result = 'excused';
      final alerts = scheduledHabitAlerts(data, '2026-12-11');
      expect(alerts.contains(sugar), false);
      expect(alerts.contains(junk), false);
      expect(
        alerts.any((o) => o.habit.id == 'journal' && o.day == '2026-12-11'),
        true,
      );
      data.quietStart = 1200;
      data.quietEnd = 0;
      expect(
        scheduledHabitAlerts(
          data,
          '2026-12-11',
        ).any((o) => o.habit.id == 'journal' && o.day == '2026-12-11'),
        false,
      );
    },
  );
  test('older data defaults to an opt-in one-hour Instagram alert', () {
    final old = fixture().toJson()
      ..remove('instagramAlerts')
      ..remove('instagramLimitMinutes')
      ..remove('notificationPrompted');
    final restored = AppData.fromJson(old);
    expect(restored.instagramAlerts, false);
    expect(restored.instagramLimitMinutes, 60);
    expect(restored.notificationPrompted, false);
  });
  test(
    'old challenge backup becomes ongoing without losing its start date',
    () {
      final d = fixture();
      d.challenges.add(
        Challenge(id: 'old', name: 'Old challenge', start: '2026-12-11'),
      );
      final json = jsonDecode(exportBackup(d)) as Map<String, dynamic>;
      json['format'] = 'focus30-backup';
      final old = json['data']['challenges'][0] as Map<String, dynamic>;
      old.remove('closedOn');
      old['duration'] = 30;
      final restored = importBackup(jsonEncode(json));
      expect(restored.activeChallenge!.start, '2026-12-11');
      expect(restored.activeChallenge!.closedOn, isNull);
    },
  );
}
