import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract interface class ReminderService {
  Future<void> scheduleDaily({required int hour, required int minute});
  Future<void> cancel();
}

class LocalReminderService implements ReminderService {
  static const _id = 1;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _isReady = false;

  Future<void> _prepare() async {
    if (_isReady) return;
    tz.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // The app asks for permission itself, with a reason first.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _isReady = true;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    await _prepare();
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) {
      next = DateTime(now.year, now.month, now.day + 1, hour, minute);
    }
    await _plugin.zonedSchedule(
      id: _id,
      title: 'Time to move',
      body: 'Even five minutes counts today.',
      // The same moment in UTC. The app schedules again every time it opens,
      // which also corrects the hour when the clocks change.
      scheduledDate: tz.TZDateTime.from(next, tz.UTC),
      matchDateTimeComponents: DateTimeComponents.time,
      // Inexact saves battery. A few minutes late is fine for a reminder.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily reminder',
          channelDescription: 'One reminder a day to be active',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel() async {
    await _prepare();
    await _plugin.cancel(id: _id);
  }
}

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => LocalReminderService(),
);
