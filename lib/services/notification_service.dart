import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _notifications.initialize(settings: initSettings);
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  Future<void> scheduleNotification({
    required String id,
    required String taskName,
    required bool isRepeatable,
    String? interval,
    DateTime? dateTime,
  }) async {
    int notifyId = id.hashCode;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'arey_atm_id',
          'Task Reminders',
          channelDescription: 'Daily reminders for User',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    if (isRepeatable && interval != null) {
      if (interval == 'Every Monday' || interval == 'Every Tuesday') {
        await _notifications.zonedSchedule(
          id: notifyId,
          title: 'Arey ATM',
          body: 'Hey, it is time for: $taskName',
          scheduledDate: _nextInstanceOfDay(
            interval,
            dateTime ?? DateTime.now(),
          ),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } else {
        await _notifications.periodicallyShow(
          id: notifyId,
          title: 'Arey ATM',
          body: 'Hey it is time for: $taskName',
          repeatInterval: _mapToRepeatInterval(interval),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    } else if (dateTime != null) {
      await _notifications.zonedSchedule(
        id: notifyId,
        title: 'Arey ATM',
        body: 'Reminder: $taskName',
        scheduledDate: tz.TZDateTime.from(dateTime, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  RepeatInterval _mapToRepeatInterval(String? value) {
    switch (value) {
      case 'Every 5 minutes':
      case 'Every 1 minute':
        return RepeatInterval.everyMinute;
      case 'Every 2 hours':
      case 'Every 1 hour':
        return RepeatInterval.hourly;
      case 'Daily':
        return RepeatInterval.daily;
      default:
        return RepeatInterval.daily;
    }
  }

  tz.TZDateTime _nextInstanceOfDay(String interval, DateTime baseTime) {
    int targetDay = interval == 'Every Monday'
        ? DateTime.monday
        : DateTime.tuesday;
    tz.TZDateTime scheduledDate = tz.TZDateTime.from(baseTime, tz.local);
    while (scheduledDate.weekday != targetDay) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancel(String id) async {
    await _notifications.cancel(id: id.hashCode);
  }
}
