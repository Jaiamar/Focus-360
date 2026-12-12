import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../domain/models.dart';

bool inQuietHours(int minute, int start, int end) => start == end
    ? false
    : start < end
    ? minute >= start && minute < end
    : minute >= start || minute < end;

class ReminderService {
  Future<void> _pending = Future.value();
  final plugin = FlutterLocalNotificationsPlugin();
  bool initialized = false;
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  Future<void> init() async {
    if (!supported || initialized) return;
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    initialized = true;
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;
    await init();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: false, sound: false) ??
        false;
  }

  Future<void> reconcile(AppData data, DateTime now) {
    final work = _pending.then((_) => _reconcile(data, now));
    _pending = work.catchError((_) {});
    return work;
  }

  Future<void> _reconcile(AppData data, DateTime now) async {
    if (!supported) return;
    await init();
    await plugin.cancelAll();
    if (!data.reminders) return;
    final location = tz.getLocation(data.zone), today = data.today(now);
    var id = 100;
    // Bounded reminders: at most 60 pending notifications, refreshed on app resume.
    final notifications = <({String day, int minute})>[];
    for (final day in dates(today, shiftDay(today, 6))) {
      notifications.add((day: day, minute: 395));
      notifications.add((day: day, minute: 1225));
      for (final o
          in data
              .onDay(day)
              .where((o) => o.habit.reminder && o.result != 'excused')) {
        notifications.add((day: day, minute: o.habit.minute));
      }
    }
    notifications.sort((a, b) {
      final date = a.day.compareTo(b.day);
      return date != 0 ? date : a.minute.compareTo(b.minute);
    });
    final seen = <String>{};
    for (final n in notifications) {
      if (id >= 160) break;
      if (inQuietHours(n.minute, data.quietStart, data.quietEnd) ||
          !seen.add('${n.day}/${n.minute}')) {
        continue;
      }
      final day = parseDay(n.day),
          date = tz.TZDateTime(
            location,
            day.year,
            day.month,
            day.day,
            n.minute ~/ 60,
            n.minute % 60,
          );
      if (!date.isAfter(now)) continue;
      await plugin.zonedSchedule(
        id: id++,
        scheduledDate: date,
        title: 'A moment for your routine',
        body: 'Check in when you are ready.',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'routine',
            'Routine check-ins',
            channelDescription: 'Optional quiet routine check-ins',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            playSound: false,
            enableVibration: false,
            visibility: NotificationVisibility.private,
          ),
          iOS: DarwinNotificationDetails(presentSound: false),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> cancel() async {
    if (supported) {
      await init();
      await plugin.cancelAll();
    }
  }
}

final reminders = ReminderService();
