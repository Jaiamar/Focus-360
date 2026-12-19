import 'dart:convert';
import 'dart:math';
import 'package:timezone/timezone.dart' as tz;

typedef Json = Map<String, dynamic>;
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${Random.secure().nextInt(1 << 32).toRadixString(36)}';
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime parseDay(String s) {
  final d = DateTime.tryParse(s);
  if (d == null || dateKey(d) != s) {
    throw const FormatException('Invalid calendar date');
  }
  return DateTime.utc(d.year, d.month, d.day);
}

String shiftDay(String day, int n) =>
    dateKey(parseDay(day).add(Duration(days: n)));
int daysBetween(String a, String b) =>
    parseDay(b).difference(parseDay(a)).inDays;
Iterable<String> dates(String start, String end) sync* {
  for (var d = start; d.compareTo(end) <= 0; d = shiftDay(d, 1)) {
    yield d;
  }
}

String clockText(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
int? parseClock(String value) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(value);
  if (m == null) return null;
  final h = int.parse(m[1]!), n = int.parse(m[2]!);
  return h < 24 && n < 60 ? h * 60 + n : null;
}

enum HabitType { checkbox, avoidance, duration, count, time }

const categories = [
  'Mind',
  'Body',
  'Digital',
  'Learning',
  'Nutrition',
  'Custom',
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.target,
    required this.minute,
    required this.from,
    this.until,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.order = 0,
    this.description = '',
    this.reminder = true,
  });
  String id, name, category, from, description;
  String? until;
  HabitType type;
  int target, minute, order;
  List<int> weekdays;
  bool reminder;
  Json toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'category': category,
    'target': target,
    'minute': minute,
    'from': from,
    'until': until,
    'weekdays': weekdays,
    'order': order,
    'description': description,
    'reminder': reminder,
  };
  factory Habit.fromJson(Json j) => Habit(
    id: j['id'],
    name: j['name'],
    type: HabitType.values.byName(j['type']),
    category: j['category'],
    target: j['target'],
    minute: j['minute'],
    from: j['from'],
    until: j['until'],
    weekdays: List<int>.from(j['weekdays']),
    order: j['order'],
    description: j['description'] ?? '',
    reminder: j['reminder'] ?? false,
  );
  Habit copy() => Habit.fromJson(toJson());
  bool scheduled(String date) =>
      date.compareTo(from) >= 0 &&
      (until == null || date.compareTo(until!) < 0) &&
      weekdays.contains(parseDay(date).weekday);
  String get goal => switch (type) {
    HabitType.duration => '$target min',
    HabitType.count => '$target times',
    HabitType.time => 'By ${clockText(target)}',
    HabitType.avoidance => 'Daily confirmation',
    HabitType.checkbox => 'Once a day',
  };
}

class Occurrence {
  Occurrence({
    required this.id,
    required this.day,
    required this.habit,
    this.manual = 0,
    this.value,
    this.result,
    this.note = '',
  });
  String id, day, note;
  Habit habit;
  int manual;
  int? value;
  String? result;
  bool get hasLog =>
      manual != 0 || value != null || result != null || note.isNotEmpty;
  Json toJson() => {
    'id': id,
    'day': day,
    'habit': habit.toJson(),
    'manual': manual,
    'value': value,
    'result': result,
    'note': note,
  };
  factory Occurrence.fromJson(Json j) => Occurrence(
    id: j['id'],
    day: j['day'],
    habit: Habit.fromJson(Json.from(j['habit'])),
    manual: j['manual'],
    value: j['value'],
    result: j['result'],
    note: j['note'] ?? '',
  );
}

class FocusSession {
  FocusSession({
    required this.id,
    required this.day,
    required this.label,
    required this.mode,
    required this.seconds,
    this.occurrenceId,
    this.bookId,
    this.pages = 0,
  });
  String id, day, label, mode;
  String? occurrenceId, bookId;
  int seconds, pages;
  Json toJson() => {
    'id': id,
    'day': day,
    'label': label,
    'mode': mode,
    'seconds': seconds,
    'occurrenceId': occurrenceId,
    'bookId': bookId,
    'pages': pages,
  };
  factory FocusSession.fromJson(Json j) => FocusSession(
    id: j['id'],
    day: j['day'],
    label: j['label'],
    mode: j['mode'],
    seconds: j['seconds'],
    occurrenceId: j['occurrenceId'],
    bookId: j['bookId'],
    pages: j['pages'] ?? 0,
  );
}

class TimerState {
  TimerState({
    required this.id,
    required this.day,
    required this.label,
    required this.mode,
    required this.target,
    this.occurrenceId,
    this.bookId,
    this.elapsed = 0,
    this.anchor,
    this.review = false,
  });
  String id, day, label, mode;
  String? occurrenceId, bookId;
  int target, elapsed;
  int? anchor;
  bool review;
  int elapsedAt(DateTime now) =>
      (elapsed +
              (anchor == null
                  ? 0
                  : max(0, (now.millisecondsSinceEpoch - anchor!) ~/ 1000)))
          .clamp(0, target)
          .toInt();
  bool uncertain(DateTime now) =>
      anchor != null &&
      (now.millisecondsSinceEpoch < anchor! ||
          now.millisecondsSinceEpoch - anchor! > (target + 3600) * 1000);
  Json toJson() => {
    'id': id,
    'day': day,
    'label': label,
    'mode': mode,
    'target': target,
    'elapsed': elapsed,
    'anchor': anchor,
    'review': review,
    'occurrenceId': occurrenceId,
    'bookId': bookId,
  };
  factory TimerState.fromJson(Json j) => TimerState(
    id: j['id'],
    day: j['day'],
    label: j['label'],
    mode: j['mode'],
    target: j['target'],
    elapsed: j['elapsed'],
    anchor: j['anchor'],
    review: j['review'],
    occurrenceId: j['occurrenceId'],
    bookId: j['bookId'],
  );
}

class Book {
  Book({
    required this.id,
    required this.title,
    this.author = '',
    this.total,
    this.page = 0,
    this.status = 'Reading',
    this.archived = false,
  });
  String id, title, author, status;
  int? total;
  int page;
  bool archived;
  Json toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'total': total,
    'page': page,
    'status': status,
    'archived': archived,
  };
  factory Book.fromJson(Json j) => Book(
    id: j['id'],
    title: j['title'],
    author: j['author'],
    total: j['total'],
    page: j['page'],
    status: j['status'],
    archived: j['archived'],
  );
}

class Reflection {
  Reflection({
    required this.day,
    this.text = '',
    this.priority = '',
    this.focus,
    this.energy,
    this.sleep,
    this.saved = false,
  });
  String day, text, priority;
  int? focus, energy, sleep;
  bool saved;
  Json toJson() => {
    'day': day,
    'text': text,
    'priority': priority,
    'focus': focus,
    'energy': energy,
    'sleep': sleep,
    'saved': saved,
  };
  factory Reflection.fromJson(Json j) => Reflection(
    day: j['day'],
    text: j['text'],
    priority: j['priority'],
    focus: j['focus'],
    energy: j['energy'],
    sleep: j['sleep'],
    saved: j['saved'],
  );
}

class Challenge {
  Challenge({
    required this.id,
    required this.name,
    required this.start,
    this.archived = false,
    this.closedOn,
  });
  String id, name, start;
  bool archived;
  String? closedOn;
  int dayNumber(String day) => daysBetween(start, day) + 1;
  Json toJson() => {
    'id': id,
    'name': name,
    'start': start,
    'archived': archived,
    'closedOn': closedOn,
  };
  factory Challenge.fromJson(Json j) => Challenge(
    id: j['id'],
    name: j['name'],
    start: j['start'],
    archived: j['archived'],
    closedOn:
        j['closedOn'] ??
        (j['archived'] == true && j['duration'] is int
            ? shiftDay(j['start'], (j['duration'] as int) - 1)
            : null),
  );
}

class AppData {
  List<Habit> habits = [];
  List<Occurrence> occurrences = [];
  List<FocusSession> sessions = [];
  List<Book> books = [];
  List<Reflection> reflections = [];
  List<Challenge> challenges = [];
  TimerState? timer;
  String zone = 'Asia/Kolkata', theme = 'system', userName = '';
  bool onboarded = false, reminders = false, notificationPrompted = false;
  bool instagramAlerts = false;
  int instagramLimitMinutes = 60;
  String distractionPackage = 'com.instagram.android';
  String distractionName = 'Instagram';
  List<Map<String, String>> distractionApps = [];
  bool tourSeen = false;
  bool usagePrompted = false;
  int quietStart = 0, quietEnd = 0;
  String today(DateTime now) =>
      dateKey(tz.TZDateTime.from(now, tz.getLocation(zone)));
  Challenge? get activeChallenge =>
      challenges.where((c) => !c.archived).firstOrNull;
  int secondsFor(Occurrence o) =>
      o.manual +
      sessions
          .where((s) => s.occurrenceId == o.id)
          .fold(0, (a, s) => a + s.seconds);
  bool complete(Occurrence o) {
    if (o.result == 'excused' || o.result == 'unmet') return false;
    if (o.result == 'met') return true;
    return switch (o.habit.type) {
      HabitType.checkbox || HabitType.avoidance => o.result == 'met',
      HabitType.duration => secondsFor(o) >= o.habit.target * 60,
      HabitType.count => (o.value ?? 0) >= o.habit.target,
      HabitType.time => o.value != null && o.value! <= o.habit.target,
    };
  }

  String status(Occurrence o, String today) {
    if (o.day.compareTo(today) > 0) return 'Upcoming';
    if (o.result == 'excused') return 'Excused';
    if (complete(o)) return 'Completed';
    if (o.result == 'unmet') return 'Not met';
    if (o.day.compareTo(today) < 0) {
      return o.habit.type == HabitType.avoidance ? 'Not confirmed' : 'Missed';
    }
    if (o.habit.type == HabitType.duration && secondsFor(o) > 0 ||
        o.habit.type == HabitType.count && (o.value ?? 0) > 0) {
      return 'In progress';
    }
    if (o.habit.id == 'night_phone') return 'Confirm next morning';
    return 'Pending';
  }

  List<Occurrence> onDay(String day) =>
      occurrences.where((o) => o.day == day).toList()
        ..sort((a, b) => a.habit.order.compareTo(b.habit.order));
  void generate(String start, String end) {
    final keys = occurrences.map((o) => '${o.habit.id}/${o.day}').toSet();
    for (final day in dates(start, end)) {
      for (final h in habits) {
        if (h.scheduled(day) && keys.add('${h.id}/$day')) {
          occurrences.add(
            Occurrence(id: '${h.id}_$day', day: day, habit: h.copy()),
          );
        }
      }
    }
  }

  Json toJson({bool transient = true}) => {
    'habits': habits.map((e) => e.toJson()).toList(),
    'occurrences': occurrences.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'books': books.map((e) => e.toJson()).toList(),
    'reflections': reflections.map((e) => e.toJson()).toList(),
    'challenges': challenges.map((e) => e.toJson()).toList(),
    'timer': transient ? timer?.toJson() : null,
    'zone': zone,
    'theme': theme,
    'userName': userName,
    'onboarded': onboarded,
    'reminders': reminders,
    'notificationPrompted': notificationPrompted,
    'instagramAlerts': instagramAlerts,
    'instagramLimitMinutes': instagramLimitMinutes,
    'distractionPackage': distractionPackage,
    'distractionName': distractionName,
    'distractionApps': distractionApps,
    'tourSeen': tourSeen,
    'usagePrompted': usagePrompted,
    'quietStart': quietStart,
    'quietEnd': quietEnd,
  };
  factory AppData.fromJson(Json j) {
    final d = AppData();
    d.habits = (j['habits'] as List)
        .map((e) => Habit.fromJson(Json.from(e)))
        .toList();
    d.occurrences = (j['occurrences'] as List)
        .map((e) => Occurrence.fromJson(Json.from(e)))
        .toList();
    d.sessions = (j['sessions'] as List)
        .map((e) => FocusSession.fromJson(Json.from(e)))
        .toList();
    d.books = (j['books'] as List)
        .map((e) => Book.fromJson(Json.from(e)))
        .toList();
    d.reflections = (j['reflections'] as List)
        .map((e) => Reflection.fromJson(Json.from(e)))
        .toList();
    d.challenges = (j['challenges'] as List)
        .map((e) => Challenge.fromJson(Json.from(e)))
        .toList();
    d.timer = j['timer'] == null
        ? null
        : TimerState.fromJson(Json.from(j['timer']));
    d.zone = j['zone'];
    d.theme = j['theme'];
    d.userName = j['userName'] ?? '';
    d.onboarded = j['onboarded'];
    d.reminders = j['reminders'];
    d.notificationPrompted = j['notificationPrompted'] ?? false;
    d.instagramAlerts = j['instagramAlerts'] ?? false;
    d.instagramLimitMinutes = j['instagramLimitMinutes'] ?? 60;
    d.distractionPackage = j['distractionPackage'] ?? 'com.instagram.android';
    d.distractionName = j['distractionName'] ?? 'Instagram';
    d.distractionApps = j['distractionApps'] == null
        ? (j.containsKey('distractionPackage')
              ? [
                  {'package': d.distractionPackage, 'name': d.distractionName},
                ]
              : [])
        : (j['distractionApps'] as List)
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
    d.tourSeen = j['tourSeen'] ?? (j['onboarded'] == true);
    d.usagePrompted = j['usagePrompted'] ?? (j['onboarded'] == true);
    d.quietStart = j['quietStart'];
    d.quietEnd = j['quietEnd'];
    return d;
  }
  AppData();
  AppData copy() => AppData.fromJson(jsonDecode(jsonEncode(toJson())));
}

List<Habit> defaultHabits(String start) {
  final seeds = <List<dynamic>>[
    ['wake', 'Wake up early', HabitType.time, 'Body', 330, 330],
    ['sleep', 'Restful sleep', HabitType.duration, 'Body', 480, 335],
    ['meditate', 'Meditation', HabitType.duration, 'Mind', 20, 340],
    ['exercise', 'Move your body', HabitType.duration, 'Body', 30, 360],
    ['shower', 'Cold or cool shower', HabitType.checkbox, 'Body', 1, 390],
    [
      'morning_phone',
      'Phone-free first hour',
      HabitType.avoidance,
      'Digital',
      1,
      395,
    ],
    ['skill', 'One skill hour', HabitType.duration, 'Learning', 60, 405],
    ['sunlight', 'Morning sunlight', HabitType.duration, 'Body', 15, 465],
    ['deep_work', 'Deep work', HabitType.duration, 'Learning', 60, 1080],
    ['read', 'Book reading', HabitType.duration, 'Learning', 30, 1185],
    ['quiet', 'A little quiet time', HabitType.duration, 'Mind', 10, 1215],
    ['sugar', 'No added sugar', HabitType.avoidance, 'Nutrition', 1, 1225],
    ['junk', 'No junk / fried food', HabitType.avoidance, 'Nutrition', 1, 1225],
    [
      'social',
      'No social media / reels',
      HabitType.avoidance,
      'Digital',
      1,
      1225,
    ],
    ['journal', 'Daily journaling', HabitType.checkbox, 'Mind', 1, 1225],
    [
      'night_phone',
      'Phone-free before sleep',
      HabitType.avoidance,
      'Digital',
      1,
      1230,
    ],
  ];
  return [
    for (var i = 0; i < seeds.length; i++)
      Habit(
        id: seeds[i][0],
        name: seeds[i][1],
        type: seeds[i][2],
        category: seeds[i][3],
        target: seeds[i][4],
        minute: seeds[i][5],
        from: start,
        order: i,
      ),
  ];
}
