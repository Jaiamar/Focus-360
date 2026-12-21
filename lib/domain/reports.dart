import 'models.dart';

typedef DayProgress = ({
  String day,
  int completed,
  int missed,
  int pending,
  int upcoming,
  int excused,
  int eligible,
});

typedef HabitProgress = ({
  String id,
  String name,
  int done,
  int missed,
  int pending,
  int upcoming,
  int excused,
  int total,
});

class ProgressReport {
  ProgressReport(this.data, this.start, this.end, this.today) {
    parseDay(start);
    parseDay(end);
    if (start.compareTo(end) > 0 || daysBetween(start, end) > 36500) {
      throw const FormatException('Choose a valid date range.');
    }
  }
  final AppData data;
  final String start, end, today;
  int get duration => daysBetween(start, end) + 1;
  late final List<Occurrence> items = _buildItems();
  List<Occurrence> _buildItems() {
    final rows = data.occurrences
        .where((o) => o.day.compareTo(start) >= 0 && o.day.compareTo(end) <= 0)
        .toList();
    final keys = rows.map((o) => '${o.habit.id}/${o.day}').toSet();
    final firstFuture = start.compareTo(today) > 0 ? start : shiftDay(today, 1);
    if (firstFuture.compareTo(end) <= 0) {
      for (final day in dates(firstFuture, end)) {
        for (final habit in data.habits) {
          if (habit.scheduled(day) && keys.add('${habit.id}/$day')) {
            rows.add(
              Occurrence(id: '${habit.id}_$day', day: day, habit: habit.copy()),
            );
          }
        }
      }
    }
    rows.sort((a, b) {
      final dayOrder = a.day.compareTo(b.day);
      return dayOrder != 0 ? dayOrder : a.habit.order.compareTo(b.habit.order);
    });
    return rows;
  }

  List<Occurrence> get eligible => items
      .where((o) => o.day.compareTo(today) <= 0 && o.result != 'excused')
      .toList();
  int get completed => eligible.where(data.complete).length;
  int get missed => items.where((o) => statusFor(o) == 'Missed').length;
  int get pending => items.where((o) => statusFor(o) == 'Pending').length;
  int get upcoming => items.where((o) => statusFor(o) == 'Upcoming').length;
  int get excused => items.where((o) => statusFor(o) == 'Excused').length;
  double? get rate => eligible.isEmpty ? null : completed / eligible.length;
  String get percent => rate == null ? 'N/A' : '${(rate! * 100).round()}%';
  int get perfectDays =>
      dates(start, end.compareTo(today) > 0 ? today : end).where((day) {
        final rows = eligible.where((o) => o.day == day);
        return rows.isNotEmpty && rows.every(data.complete);
      }).length;
  List<FocusSession> get sessions => data.sessions
      .where((s) => s.day.compareTo(start) >= 0 && s.day.compareTo(end) <= 0)
      .toList();
  int minutesFor(Set<String> modes) {
    final sessionSeconds = sessions
        .where((s) => modes.contains(s.mode))
        .fold(0, (n, s) => n + s.seconds);
    final manualSeconds = items
        .where((o) => modes.contains(modeForHabit(o.habit.id)))
        .fold(0, (n, o) => n + o.manual);
    return (sessionSeconds + manualSeconds) ~/ 60;
  }

  int get focusMinutes => minutesFor({'deep_work', 'skill', 'custom'});
  int get readingMinutes => minutesFor({'read'});
  int get meditationMinutes => minutesFor({'meditate'});
  int get pages => sessions.fold(0, (n, s) => n + s.pages);
  String statusFor(Occurrence o) {
    if (o.day.compareTo(today) > 0) return 'Upcoming';
    if (o.result == 'excused') return 'Excused';
    if (data.complete(o)) return 'Completed';
    if (o.result == 'unmet' || o.day.compareTo(today) < 0) return 'Missed';
    return 'Pending';
  }

  String recordedFor(Occurrence o) => switch (o.habit.type) {
    HabitType.duration =>
      data.secondsFor(o) > 0
          ? '${data.secondsFor(o) ~/ 60} min${o.result == 'met' ? ' (also ticked)' : ''}'
          : o.result == 'met'
          ? 'Ticked complete'
          : '—',
    HabitType.count =>
      o.value != null
          ? '${o.value}${o.result == 'met' ? ' (also ticked)' : ''}'
          : o.result == 'met'
          ? 'Ticked complete'
          : '—',
    HabitType.time =>
      o.value != null
          ? '${clockText(o.value!)}${o.result == 'met' ? ' (also ticked)' : ''}'
          : o.result == 'met'
          ? 'Ticked complete'
          : '—',
    HabitType.checkbox ||
    HabitType.avoidance => o.result == 'met' ? 'Ticked complete' : '—',
  };

  DayProgress dayProgress(String day) {
    final rows = items.where((o) => o.day == day).toList();
    return (
      day: day,
      completed: rows.where((o) => statusFor(o) == 'Completed').length,
      missed: rows.where((o) => statusFor(o) == 'Missed').length,
      pending: rows.where((o) => statusFor(o) == 'Pending').length,
      upcoming: rows.where((o) => statusFor(o) == 'Upcoming').length,
      excused: rows.where((o) => statusFor(o) == 'Excused').length,
      eligible: rows
          .where(
            (o) => o.day.compareTo(today) <= 0 && statusFor(o) != 'Excused',
          )
          .length,
    );
  }

  List<DayProgress> get daily => dates(start, end).map(dayProgress).toList();

  List<HabitProgress> get breakdown {
    final groups = <String, List<Occurrence>>{};
    for (final o in items) {
      groups.putIfAbsent(o.habit.id, () => []).add(o);
    }
    return groups.values
        .map(
          (rows) => (
            id: rows.last.habit.id,
            name: rows.last.habit.name,
            done: rows.where((o) => statusFor(o) == 'Completed').length,
            missed: rows.where((o) => statusFor(o) == 'Missed').length,
            pending: rows.where((o) => statusFor(o) == 'Pending').length,
            upcoming: rows.where((o) => statusFor(o) == 'Upcoming').length,
            excused: rows.where((o) => statusFor(o) == 'Excused').length,
            total: rows
                .where(
                  (o) =>
                      o.day.compareTo(today) <= 0 && statusFor(o) != 'Excused',
                )
                .length,
          ),
        )
        .toList()
      ..sort((a, b) {
        final missedOrder = b.missed.compareTo(a.missed);
        return missedOrder != 0 ? missedOrder : a.name.compareTo(b.name);
      });
  }

  String get text => [
    'FOCUS 360 · Progress report',
    '$start → $end',
    '$duration calendar ${duration == 1 ? 'day' : 'days'} · ${data.zone}',
    if (start.compareTo(today) <= 0 && end.compareTo(today) >= 0)
      'Includes today, which is still in progress.',
    if (end.compareTo(today) > 0)
      'Future dates are planned and do not affect completion.',
    '',
    '$percent completion · $completed / ${eligible.length} eligible habit-days',
    '$missed missed · $pending pending · $upcoming upcoming · $excused excused',
    '$perfectDays days with all goals complete',
    '$focusMinutes focus minutes · $readingMinutes reading minutes',
    '$meditationMinutes meditation minutes · $pages pages read',
    '',
    'BY HABIT',
    ...breakdown.map(
      (h) =>
          '${h.name}: ${h.done}/${h.total} complete · ${h.missed} missed · ${h.pending} pending · ${h.upcoming} upcoming · ${h.excused} excused',
    ),
    '',
    'DAILY DETAILS',
    for (final day in daily) ...[
      '${day.day}: ${day.completed}/${day.eligible} complete · ${day.missed} missed · ${day.pending} pending · ${day.upcoming} upcoming · ${day.excused} excused',
      for (final o in items.where((o) => o.day == day.day))
        '  ${o.habit.name} · ${statusFor(o)} · goal ${o.habit.goal} · recorded ${recordedFor(o)}',
    ],
    '',
    'Self-reported activity. Private notes and reflections are not included.',
  ].join('\n');
  String get csv => [
    [
      'Date',
      'Habit',
      'Type',
      'Goal',
      'Category',
      'Scheduled time',
      'Status',
      'Recorded',
      'Timezone',
    ],
    ...items.map(
      (o) => [
        o.day,
        o.habit.name,
        o.habit.type.name,
        o.habit.goal,
        o.habit.category,
        clockText(o.habit.minute),
        statusFor(o),
        recordedFor(o),
        data.zone,
      ],
    ),
  ].map((row) => row.map(csvCell).join(',')).join('\r\n');
}

int fullDayStreak(AppData data, String today) {
  var day = today;
  var count = 0;
  final todayRows = data
      .onDay(today)
      .where((o) => o.result != 'excused')
      .toList();
  if (todayRows.isEmpty || !todayRows.every(data.complete)) {
    day = shiftDay(today, -1);
  }
  final earliest = data.occurrences.isEmpty
      ? today
      : (data.occurrences.map((o) => o.day).toList()..sort()).first;
  while (day.compareTo(earliest) >= 0) {
    final rows = data.onDay(day).where((o) => o.result != 'excused').toList();
    if (rows.isEmpty || !rows.every(data.complete)) break;
    count++;
    day = shiftDay(day, -1);
  }
  return count;
}

String modeForHabit(String id) => switch (id) {
  'deep_work' => 'deep_work',
  'skill' => 'skill',
  'read' => 'read',
  'meditate' => 'meditate',
  'exercise' => 'exercise',
  _ => 'other',
};
String csvCell(String value) {
  final safe = RegExp(r'^\s*[=+\-@\t\r\n]').hasMatch(value) ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}

({int current, int best}) habitStreak(AppData data, String id, String today) {
  final rows =
      data.occurrences
          .where(
            (o) =>
                o.habit.id == id &&
                o.day.compareTo(today) <= 0 &&
                o.result != 'excused',
          )
          .toList()
        ..sort((a, b) => a.day.compareTo(b.day));
  var run = 0, best = 0;
  for (final o in rows) {
    if (data.complete(o)) {
      run++;
      if (run > best) best = run;
    } else if (o.day != today || o.result == 'unmet') {
      run = 0;
    }
  }
  return (current: run, best: best);
}
