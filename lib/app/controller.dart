import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import '../data/backup.dart';
import '../domain/models.dart';
import '../domain/reports.dart';

final controllerProvider = Provider<AppController>(
  (ref) => throw UnimplementedError('Override at bootstrap'),
);

class AppController extends ChangeNotifier {
  AppController(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;
  AppData data = AppData();
  bool busy = false;
  String get today => data.today(clock());
  String get horizon => shiftDay(today, 30);

  void refreshDisplay() => notifyListeners();
  Future<void> load() async {
    data = await db.load();
    if (data.onboarded) await ensureDates();
    notifyListeners();
  }

  Future<void> change(void Function(AppData) action) async {
    if (busy) {
      throw StateError('A save is already in progress. Please try again.');
    }
    busy = true;
    notifyListeners();
    try {
      final next = data.copy();
      action(next);
      validateData(next);
      await db.save(next, previous: data);
      data = next;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> ensureDates() async {
    final start = data.habits.map((h) => h.from).toList()..sort();
    if (start.isEmpty) return;
    final end = horizon;
    if (data.occurrences.any((o) => o.day == end)) return;
    await change((d) => d.generate(start.first, end));
  }

  Future<void> startChallenge(
    String name,
    String start,
    String zone,
    List<Habit> habits,
  ) => change((d) {
    parseDay(start);
    if (name.trim().isEmpty || name.trim().length > 80) {
      throw const FormatException(
        'Enter a challenge name (up to 80 characters).',
      );
    }
    final c = Challenge(id: newId(), name: name.trim(), start: start);
    if (d.challenges.any(
      (old) =>
          old.archived &&
          old.closedOn != null &&
          start.compareTo(old.start) >= 0 &&
          start.compareTo(old.closedOn!) <= 0,
    )) {
      throw const FormatException(
        'This challenge overlaps retained history. Choose a later start date.',
      );
    }
    for (final old in d.challenges) {
      if (!old.archived) {
        if (start.compareTo(old.start) <= 0) {
          throw const FormatException(
            'Choose a date after the current challenge started.',
          );
        }
        old.archived = true;
        old.closedOn = shiftDay(start, -1);
      }
    }
    if (!d.onboarded) {
      d.zone = zone;
      d.habits = habits;
    }
    d.challenges.add(c);
    d.onboarded = true;
    final end = shiftDay(d.today(clock()), 30);
    d.generate(start, end.compareTo(start) > 0 ? end : shiftDay(start, 30));
  });
  Future<void> saveUserName(String value) => change((d) {
    final name = value.trim();
    if (name.isEmpty || name.length > 80) {
      throw const FormatException('Enter your name (up to 80 characters).');
    }
    d.userName = name;
  });
  Future<void> saveHabit(Habit habit, String effective) => change((d) {
    if (effective.compareTo(today) < 0) {
      throw const FormatException('Routine changes must start today or later.');
    }
    final old = d.habits.where((h) => h.id == habit.id).firstOrNull;
    final hasHistory = d.occurrences.any(
      (o) =>
          o.habit.id == habit.id &&
          (o.hasLog || d.sessions.any((s) => s.occurrenceId == o.id)),
    );
    if (old != null && old.type != habit.type && hasHistory) {
      throw const FormatException(
        'This habit has history. Add a new habit to change its tracking type.',
      );
    }
    d.occurrences.removeWhere(
      (o) =>
          o.habit.id == habit.id &&
          o.day.compareTo(effective) >= 0 &&
          !o.hasLog &&
          !d.sessions.any((s) => s.occurrenceId == o.id) &&
          d.timer?.occurrenceId != o.id,
    );
    habit.from = effective;
    if (old == null) {
      habit.order = d.habits.length;
      d.habits.add(habit.copy());
    } else {
      d.habits[d.habits.indexOf(old)] = habit.copy();
    }
    d.generate(effective, horizon);
  });
  Future<void> archiveHabit(String id) => change((d) {
    final date = shiftDay(today, 1);
    d.habits.firstWhere((h) => h.id == id).until = date;
    d.occurrences.removeWhere(
      (o) =>
          o.habit.id == id &&
          o.day.compareTo(date) >= 0 &&
          !o.hasLog &&
          !d.sessions.any((s) => s.occurrenceId == o.id),
    );
  });
  Future<void> deleteHabit(String id) => change((d) {
    final occurrences = d.occurrences.where((o) => o.habit.id == id).toList();
    final ids = occurrences.map((o) => o.id).toSet();
    if (d.timer != null && ids.contains(d.timer!.occurrenceId)) {
      throw StateError(
        'Finish or discard this habit’s timer before deleting it.',
      );
    }
    final linked = d.sessions
        .where((s) => ids.contains(s.occurrenceId))
        .toList();
    for (final session in linked) {
      if (session.bookId != null) {
        final book = d.books.where((b) => b.id == session.bookId).firstOrNull;
        if (book != null) {
          book.page = (book.page - session.pages).clamp(0, 10000000);
          if (book.status == 'Finished' &&
              (book.total == null || book.page < book.total!)) {
            book.status = 'Reading';
          }
        }
      }
    }
    d.sessions.removeWhere((s) => ids.contains(s.occurrenceId));
    d.occurrences.removeWhere((o) => o.habit.id == id);
    d.habits.removeWhere((h) => h.id == id);
  });
  Future<void> reorder(String id, int delta) => change((d) {
    final list = d.habits.where((h) => h.until == null).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final i = list.indexWhere((h) => h.id == id),
        j = list.indexWhere((h) => h.id == id) + delta;
    if (i < 0 || j < 0 || j >= list.length) return;
    final swap = list[i];
    list[i] = list[j];
    list[j] = swap;
    for (var k = 0; k < list.length; k++) {
      list[k].order = k;
      for (final o in d.occurrences.where(
        (o) => o.habit.id == list[k].id && o.day.compareTo(today) >= 0,
      )) {
        o.habit.order = k;
      }
    }
  });
  Future<void> log(
    String id, {
    String? result,
    int manual = 0,
    int? value,
    String note = '',
  }) => change((d) {
    final o = d.occurrences.firstWhere((o) => o.id == id);
    if (o.day.compareTo(today) > 0) {
      throw const FormatException('Future dates are read-only.');
    }
    if (result == 'excused' &&
        (d.sessions.any((s) => s.occurrenceId == id) ||
            d.timer?.occurrenceId == id)) {
      throw const FormatException(
        'Delete linked sessions or discard the timer before excusing this habit.',
      );
    }
    o.result = result;
    o.manual = result == 'excused' ? 0 : manual;
    o.value = result == 'excused' ? null : value;
    o.note = note;
  });
  Future<void> restoreLog(Occurrence old) => change((d) {
    final i = d.occurrences.indexWhere((o) => o.id == old.id);
    if (i >= 0) d.occurrences[i] = Occurrence.fromJson(old.toJson());
  });
  Future<void> startTimer({
    required String mode,
    required String label,
    required int minutes,
    String? occurrenceId,
    String? bookId,
  }) => change((d) {
    if (d.timer != null) {
      throw StateError('Save or discard your current session first.');
    }
    if (minutes < 1 || minutes > 180) {
      throw const FormatException('Choose 1–180 minutes.');
    }
    final o = d.occurrences.where((o) => o.id == occurrenceId).firstOrNull;
    if (occurrenceId != null &&
        (o == null ||
            o.day.compareTo(today) > 0 ||
            o.result == 'excused' ||
            o.habit.type != HabitType.duration)) {
      throw const FormatException('Choose an eligible duration habit.');
    }
    d.timer = TimerState(
      id: newId(),
      day: o?.day ?? today,
      label: label,
      mode: mode,
      target: minutes * 60,
      occurrenceId: occurrenceId,
      bookId: bookId,
      anchor: clock().millisecondsSinceEpoch,
    );
  });
  Future<void> pauseTimer() => change((d) {
    final t = d.timer!;
    t.elapsed = t.elapsedAt(clock());
    t.anchor = null;
  });
  Future<void> resumeTimer() => change((d) {
    d.timer!.anchor = clock().millisecondsSinceEpoch;
  });
  Future<void> finishTimer() => change((d) {
    final t = d.timer!;
    t.elapsed = t.elapsedAt(clock());
    t.anchor = null;
    t.review = true;
  });
  Future<void> discardTimer() => change((d) => d.timer = null);
  Future<void> acceptTimer(int seconds, {int pages = 0}) => change((d) {
    final t = d.timer;
    if (t == null || !t.review) throw StateError('No session awaiting review.');
    if (seconds <= 0 || seconds > t.target) {
      throw const FormatException(
        'Recorded time must be positive and no longer than the planned session.',
      );
    }
    if (d.sessions.any((s) => s.id == t.id)) {
      d.timer = null;
      return;
    }
    if (pages < 0) throw const FormatException('Pages cannot be negative.');
    if (t.bookId != null) {
      final b = d.books.firstWhere((b) => b.id == t.bookId);
      if (b.total != null && b.page + pages > b.total!) {
        throw const FormatException('Pages exceed the book length.');
      }
      b.page += pages;
      if (b.total == b.page) b.status = 'Finished';
    }
    d.sessions.add(
      FocusSession(
        id: t.id,
        day: t.day,
        label: t.label,
        mode: t.mode,
        seconds: seconds,
        occurrenceId: t.occurrenceId,
        bookId: t.bookId,
        pages: pages,
      ),
    );
    d.timer = null;
  });
  Future<void> deleteSession(String id) => change((d) {
    final s = d.sessions.firstWhere((s) => s.id == id);
    if (s.bookId != null) {
      final b = d.books.firstWhere((b) => b.id == s.bookId);
      b.page = (b.page - s.pages).clamp(0, 10000000);
      if (b.status == 'Finished' && (b.total == null || b.page < b.total!)) {
        b.status = 'Reading';
      }
    }
    d.sessions.remove(s);
  });
  Future<void> saveBook(Book book) => change((d) {
    final i = d.books.indexWhere((b) => b.id == book.id);
    if (i < 0) {
      d.books.add(book);
    } else {
      d.books[i] = book;
    }
  });
  Future<void> saveReflection(Reflection reflection) => change((d) {
    if (reflection.day.compareTo(today) > 0) {
      throw const FormatException('Future reflections are read-only.');
    }
    d.reflections.removeWhere((r) => r.day == reflection.day);
    d.reflections.add(reflection);
    final o = d
        .onDay(reflection.day)
        .where((o) => o.habit.id == 'journal')
        .firstOrNull;
    if (reflection.saved &&
        reflection.text.trim().isNotEmpty &&
        o != null &&
        o.result != 'excused' &&
        o.result != 'met') {
      o.result = 'met';
      o.note = 'reflection-credit';
    }
  });
  Future<void> deleteReflection(String day) => change((d) {
    d.reflections.removeWhere((r) => r.day == day);
    for (final o in d.onDay(day).where((o) => o.note == 'reflection-credit')) {
      o.result = null;
      o.note = '';
    }
  });
  Future<void> replace(AppData replacement) async {
    if (data.timer != null) {
      throw StateError('Save or discard the active timer first.');
    }
    validateData(replacement, backup: true);
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await db.save(replacement, previous: data);
      data = replacement;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Clears every persisted record and setting in one database transaction.
  Future<void> resetApp() async {
    if (busy) {
      throw StateError('A save is already in progress. Please try again.');
    }
    busy = true;
    notifyListeners();
    try {
      final fresh = AppData();
      await db.save(fresh, previous: data);
      data = fresh;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  ProgressReport report(String start, String end) =>
      ProgressReport(data, start, end, today);
}
