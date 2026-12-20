import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../domain/models.dart';

bool inQuietHours(int minute, int start, int end) => start == end
    ? false
    : start < end
    ? minute >= start && minute < end
    : minute >= start || minute < end;

List<Occurrence> scheduledHabitAlerts(AppData data, String today) {
  final rows = <Occurrence>[];
  for (final day in dates(today, shiftDay(today, 6))) {
    for (final occurrence in data.onDay(day)) {
      if (occurrence.habit.reminder &&
          !data.complete(occurrence) &&
          occurrence.result != 'excused' &&
          !inQuietHours(
            occurrence.habit.minute,
            data.quietStart,
            data.quietEnd,
          )) {
        rows.add(occurrence);
      }
    }
  }
  rows.sort((a, b) {
    final dayOrder = a.day.compareTo(b.day);
    return dayOrder != 0 ? dayOrder : a.habit.minute.compareTo(b.habit.minute);
  });
  return rows;
}

class ReminderService {
  static const habitChannelId = 'routine_alerts_v2';
  static const habitDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      habitChannelId,
      'Habit reminders',
      channelDescription: 'Audible alerts for scheduled habits',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(presentSound: true),
  );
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
          requestSoundPermission: true,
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
            ?.requestPermissions(alert: true, badge: false, sound: true) ??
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
    await plugin.cancelAllPendingNotifications();
    if (!data.reminders) return;
    final location = tz.getLocation(data.zone), today = data.today(now);
    var id = 100;
    for (final occurrence in scheduledHabitAlerts(data, today)) {
      final minute = occurrence.habit.minute;
      final day = parseDay(occurrence.day),
          date = tz.TZDateTime(
            location,
            day.year,
            day.month,
            day.day,
            minute ~/ 60,
            minute % 60,
          );
      if (!date.isAfter(now)) continue;
      await plugin.zonedSchedule(
        id: id++,
        scheduledDate: date,
        title: occurrence.habit.name,
        body: 'It is time for your scheduled habit.',
        notificationDetails: habitDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> showTest() async {
    if (!supported) return;
    await init();
    await plugin.show(
      id: 99,
      title: 'FOCUS 360 reminder test',
      body: 'Habit reminders should make a sound and show a banner.',
      notificationDetails: habitDetails,
    );
  }

  Future<void> cancel() async {
    if (supported) {
      await init();
      await plugin.cancelAll();
    }
  }
}

final reminders = ReminderService();
