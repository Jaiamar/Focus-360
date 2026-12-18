import 'dart:convert';
import '../domain/models.dart';
import 'package:timezone/timezone.dart' as tz;

String exportBackup(AppData data) {
  if (data.timer != null) {
    throw StateError('Save or discard the active timer before backing up.');
  }
  return const JsonEncoder.withIndent('  ').convert({
    'format': 'focus360-backup',
    'schemaVersion': 1,
    'appVersion': '1.0.0',
    'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
    'data': data.toJson(transient: false),
  });
}

AppData importBackup(String content) {
  if (utf8.encode(content).length > 20 * 1024 * 1024) {
    throw const FormatException('Backup is larger than 20 MB.');
  }
  try {
    final j = jsonDecode(content);
    if (j is! Map ||
        !['focus30-backup', 'focus360-backup'].contains(j['format']) ||
        j['schemaVersion'] != 1) {
      throw const FormatException('Unsupported backup format or version.');
    }
    final data = AppData.fromJson(Json.from(j['data']));
    validateData(data, backup: true);
    return data;
  } on FormatException {
    rethrow;
  } catch (_) {
    throw const FormatException('Invalid backup. No data has been replaced.');
  }
}

void validateData(AppData d, {bool backup = false}) {
  void require(bool ok, String message) {
    if (!ok) throw FormatException(message);
  }

  void unique(Iterable<String> ids) {
    final list = ids.toList();
    require(list.length == list.toSet().length, 'Duplicate records in backup.');
    require(
      list.every((id) => id.isNotEmpty && id.length <= 200),
      'Invalid record ID.',
    );
  }

  bool validName(String s) => s.trim().isNotEmpty && s.length <= 80;
  void habit(Habit h) {
    require(
      validName(h.name) &&
          categories.contains(h.category) &&
          h.description.length <= 500,
      'Invalid habit.',
    );
    parseDay(h.from);
    if (h.until != null) parseDay(h.until!);
    require(
      (h.type == HabitType.time ? h.target >= 0 : h.target > 0) &&
          h.target <= 1000000 &&
          h.minute >= 0 &&
          h.minute < 1440,
      'Invalid habit goal or schedule.',
    );
    if (h.type == HabitType.time) {
      require(h.target < 1440, 'Invalid time goal.');
    }
    require(
      h.weekdays.isNotEmpty &&
          h.weekdays.length <= 7 &&
          h.weekdays.toSet().length == h.weekdays.length &&
          h.weekdays.every((v) => v >= 1 && v <= 7),
      'Invalid weekday schedule.',
    );
  }

  require(
    d.occurrences.length <= 100000 &&
        d.sessions.length <= 100000 &&
        d.habits.length <= 1000 &&
        d.books.length <= 10000,
    'Too many records.',
  );
  tz.getLocation(d.zone);
  require(['system', 'light', 'dark'].contains(d.theme), 'Invalid theme.');
  require(d.userName.length <= 80, 'Invalid user name.');
  require(
    d.quietStart >= 0 &&
        d.quietStart < 1440 &&
        d.quietEnd >= 0 &&
        d.quietEnd < 1440,
    'Invalid quiet hours.',
  );
  unique(d.habits.map((h) => h.id));
  unique(d.occurrences.map((o) => o.id));
  unique(d.sessions.map((s) => s.id));
  unique(d.books.map((b) => b.id));
  unique(d.reflections.map((r) => r.day));
  unique(d.challenges.map((c) => c.id));
  final habits = {for (final h in d.habits) h.id: h};
  final occurrences = {for (final o in d.occurrences) o.id: o};
  final books = {for (final b in d.books) b.id: b};
  final keys = <String>{};
  for (final h in d.habits) {
    habit(h);
  }
  for (final o in d.occurrences) {
    parseDay(o.day);
    habit(o.habit);
    require(
      habits.containsKey(o.habit.id) && keys.add('${o.habit.id}/${o.day}'),
      'Invalid or duplicate habit-day link.',
    );
    require(
      o.manual >= 0 &&
          o.manual <= 86400000 &&
          [null, 'met', 'unmet', 'excused'].contains(o.result) &&
          o.note.length <= 5000,
      'Invalid log.',
    );
    require(
      o.value == null || o.value! >= 0 && o.value! <= 1000000,
      'Invalid recorded value.',
    );
    require(
      o.habit.type != HabitType.time || o.value == null || o.value! < 1440,
      'Invalid logged time.',
    );
    require(
      o.habit.type == HabitType.duration || o.manual == 0,
      'Duration credit on incompatible habit.',
    );
  }
  for (final b in d.books) {
    require(
      validName(b.title) &&
          b.author.length <= 200 &&
          b.page >= 0 &&
          (b.total == null || b.total! > 0 && b.page <= b.total!) &&
          ['Reading', 'Finished', 'Want to read'].contains(b.status),
      'Invalid book.',
    );
  }
  for (final s in d.sessions) {
    parseDay(s.day);
    require(
      s.seconds >= 0 &&
          s.seconds <= 86400 &&
          s.pages >= 0 &&
          s.pages <= 100000 &&
          s.label.length <= 80,
      'Invalid session.',
    );
    require(
      [
        'deep_work',
        'skill',
        'meditate',
        'read',
        'custom',
        'exercise',
        'other',
      ].contains(s.mode),
      'Invalid session mode.',
    );
    require(
      s.bookId == null || books.containsKey(s.bookId),
      'Invalid book link.',
    );
    if (s.occurrenceId != null) {
      final o = occurrences[s.occurrenceId];
      require(
        o != null &&
            o.day == s.day &&
            o.habit.type == HabitType.duration &&
            o.result != 'excused',
        'Invalid session link.',
      );
    }
  }
  for (final o in d.occurrences.where((o) => o.result == 'excused')) {
    require(
      o.manual == 0 &&
          o.value == null &&
          !d.sessions.any((s) => s.occurrenceId == o.id),
      'Excused log contains credit.',
    );
  }
  for (final r in d.reflections) {
    parseDay(r.day);
    require(
      r.text.length <= 100000 &&
          r.priority.length <= 5000 &&
          [
            r.focus,
            r.energy,
            r.sleep,
          ].every((v) => v == null || v >= 1 && v <= 5),
      'Invalid reflection.',
    );
  }
  require(
    d.challenges.where((c) => !c.archived).length <= 1,
    'Multiple active challenges.',
  );
  final challenges = [...d.challenges]
    ..sort((a, b) => a.start.compareTo(b.start));
  for (var i = 0; i < challenges.length; i++) {
    final c = challenges[i];
    parseDay(c.start);
    require(
      validName(c.name) &&
          (c.closedOn == null || c.closedOn!.compareTo(c.start) >= 0) &&
          (c.archived || c.closedOn == null),
      'Invalid challenge.',
    );
    if (c.closedOn != null) parseDay(c.closedOn!);
    if (i > 0) {
      require(
        challenges[i - 1].closedOn != null &&
            challenges[i - 1].closedOn!.compareTo(c.start) < 0,
        'Overlapping challenges.',
      );
    }
  }
  require(
    !backup || d.timer == null,
    'Backups cannot contain an active timer.',
  );
  require(
    d.instagramLimitMinutes == 30 || d.instagramLimitMinutes == 60,
    'Choose a valid Instagram alert limit.',
  );
}
