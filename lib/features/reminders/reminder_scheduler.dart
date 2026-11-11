import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// One morning notification to show.
class MorningReminder {
  const MorningReminder({
    required this.day,
    required this.title,
    required this.body,
  });

  /// Calendar day (UTC midnight, like other dates in the app).
  final DateTime day;
  final String title;
  final String body;
}

/// Plans the morning reminders on the phone itself — no server needed.
abstract class ReminderScheduler {
  /// Replaces all planned reminders with [reminders].
  Future<void> replaceAll(List<MorningReminder> reminders);
}

/// Hour (India time) the morning reminder shows.
const morningReminderHour = 9;

class LocalReminderScheduler implements ReminderScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'morning',
    'Morning reminder',
    channelDescription: "Today's dues, follow-ups and birthdays",
    importance: Importance.defaultImportance,
  );

  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    // Android 13+ asks the agent once.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  @override
  Future<void> replaceAll(List<MorningReminder> reminders) async {
    await _init();
    await _plugin.cancelAllPendingNotifications();
    final india = tz.getLocation('Asia/Kolkata');
    final now = tz.TZDateTime.now(india);
    for (final (index, reminder) in reminders.indexed) {
      final at = tz.TZDateTime(
        india,
        reminder.day.year,
        reminder.day.month,
        reminder.day.day,
        morningReminderHour,
      );
      if (!at.isAfter(now)) continue;
      await _plugin.zonedSchedule(
        id: 1000 + index,
        scheduledDate: at,
        notificationDetails: const NotificationDetails(android: _channel),
        // Not to the minute, so no special alarm permission is needed.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: reminder.body,
      );
    }
  }
}

/// Does nothing — for tests and platforms without notifications.
class NoReminderScheduler implements ReminderScheduler {
  const NoReminderScheduler();

  @override
  Future<void> replaceAll(List<MorningReminder> reminders) async {}
}

/// Tests replace this with [NoReminderScheduler].
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);
