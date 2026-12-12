import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../domain/models.dart';
part 'database.g.dart';

class HabitRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class OccurrenceRows extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text().references(HabitRows, #id)();
  TextColumn get day => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, day},
  ];
}

class BookRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class SessionRows extends Table {
  TextColumn get id => text()();
  TextColumn get occurrenceId =>
      text().nullable().references(OccurrenceRows, #id)();
  TextColumn get bookId => text().nullable().references(BookRows, #id)();
  TextColumn get day => text()();
  IntColumn get seconds =>
      integer().customConstraint('NOT NULL CHECK (seconds >= 0)')();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class ReflectionRows extends Table {
  TextColumn get day => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {day};
}

class SettingRows extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    HabitRows,
    OccurrenceRows,
    BookRows,
    SessionRows,
    ReflectionRows,
    SettingRows,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'focus30',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.dart.js'),
              ),
            ),
      );
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX occurrence_day ON occurrence_rows(day)',
      );
      await customStatement('CREATE INDEX session_day ON session_rows(day)');
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
  Future<AppData> load() async {
    final settings = await select(settingRows).getSingleOrNull();
    if (settings == null) return AppData();
    final j = Json.from(jsonDecode(settings.payload));
    j['habits'] = (await select(
      habitRows,
    ).get()).map((r) => jsonDecode(r.payload)).toList();
    j['occurrences'] = (await select(
      occurrenceRows,
    ).get()).map((r) => jsonDecode(r.payload)).toList();
    j['sessions'] = (await select(
      sessionRows,
    ).get()).map((r) => jsonDecode(r.payload)).toList();
    j['books'] = (await select(
      bookRows,
    ).get()).map((r) => jsonDecode(r.payload)).toList();
    j['reflections'] = (await select(
      reflectionRows,
    ).get()).map((r) => jsonDecode(r.payload)).toList();
    return AppData.fromJson(j);
  }

  Future<void> save(AppData next, {AppData? previous}) => transaction(() async {
    // Delete removed children before parents; unchanged rows never get rewritten.
    final old = previous ?? await load();
    final sessionIds = next.sessions.map((s) => s.id).toSet(),
        occurrenceIds = next.occurrences.map((o) => o.id).toSet(),
        habitIds = next.habits.map((h) => h.id).toSet(),
        bookIds = next.books.map((b) => b.id).toSet(),
        reflectionDays = next.reflections.map((r) => r.day).toSet();
    for (final s in old.sessions.where((s) => !sessionIds.contains(s.id))) {
      await (delete(sessionRows)..where((r) => r.id.equals(s.id))).go();
    }
    for (final o in old.occurrences.where(
      (o) => !occurrenceIds.contains(o.id),
    )) {
      await (delete(occurrenceRows)..where((r) => r.id.equals(o.id))).go();
    }
    for (final h in old.habits.where((h) => !habitIds.contains(h.id))) {
      await (delete(habitRows)..where((r) => r.id.equals(h.id))).go();
    }
    for (final b in old.books.where((b) => !bookIds.contains(b.id))) {
      await (delete(bookRows)..where((r) => r.id.equals(b.id))).go();
    }
    for (final r in old.reflections.where(
      (r) => !reflectionDays.contains(r.day),
    )) {
      await (delete(
        reflectionRows,
      )..where((row) => row.day.equals(r.day))).go();
    }
    final oldPayloads = <String, String>{
      for (final h in old.habits) 'h${h.id}': jsonEncode(h.toJson()),
      for (final o in old.occurrences) 'o${o.id}': jsonEncode(o.toJson()),
      for (final s in old.sessions) 's${s.id}': jsonEncode(s.toJson()),
      for (final b in old.books) 'b${b.id}': jsonEncode(b.toJson()),
      for (final r in old.reflections) 'r${r.day}': jsonEncode(r.toJson()),
    };
    await batch((b) {
      for (final h in next.habits) {
        final p = jsonEncode(h.toJson());
        if (oldPayloads['h${h.id}'] != p) {
          b.insert(
            habitRows,
            HabitRowsCompanion.insert(id: h.id, payload: p),
            onConflict: DoUpdate((_) => HabitRowsCompanion(payload: Value(p))),
          );
        }
      }
      for (final book in next.books) {
        final p = jsonEncode(book.toJson());
        if (oldPayloads['b${book.id}'] != p) {
          b.insert(
            bookRows,
            BookRowsCompanion.insert(id: book.id, payload: p),
            onConflict: DoUpdate((_) => BookRowsCompanion(payload: Value(p))),
          );
        }
      }
      for (final o in next.occurrences) {
        final p = jsonEncode(o.toJson());
        if (oldPayloads['o${o.id}'] != p) {
          b.insert(
            occurrenceRows,
            OccurrenceRowsCompanion.insert(
              id: o.id,
              habitId: o.habit.id,
              day: o.day,
              payload: p,
            ),
            onConflict: DoUpdate(
              (_) => OccurrenceRowsCompanion(
                payload: Value(p),
                habitId: Value(o.habit.id),
                day: Value(o.day),
              ),
            ),
          );
        }
      }
      for (final s in next.sessions) {
        final p = jsonEncode(s.toJson());
        if (oldPayloads['s${s.id}'] != p) {
          b.insert(
            sessionRows,
            SessionRowsCompanion.insert(
              id: s.id,
              occurrenceId: Value(s.occurrenceId),
              bookId: Value(s.bookId),
              day: s.day,
              seconds: s.seconds,
              payload: p,
            ),
            onConflict: DoUpdate(
              (_) => SessionRowsCompanion(
                payload: Value(p),
                seconds: Value(s.seconds),
                occurrenceId: Value(s.occurrenceId),
                bookId: Value(s.bookId),
                day: Value(s.day),
              ),
            ),
          );
        }
      }
      for (final r in next.reflections) {
        final p = jsonEncode(r.toJson());
        if (oldPayloads['r${r.day}'] != p) {
          b.insert(
            reflectionRows,
            ReflectionRowsCompanion.insert(day: r.day, payload: p),
            onConflict: DoUpdate(
              (_) => ReflectionRowsCompanion(payload: Value(p)),
            ),
          );
        }
      }
      final settings = next.toJson()
        ..removeWhere(
          (k, v) => [
            'habits',
            'occurrences',
            'sessions',
            'books',
            'reflections',
          ].contains(k),
        );
      b.insert(
        settingRows,
        SettingRowsCompanion.insert(id: 'app', payload: jsonEncode(settings)),
        mode: InsertMode.insertOrReplace,
      );
    });
  });
}
