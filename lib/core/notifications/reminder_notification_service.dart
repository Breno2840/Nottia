import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReminderNotificationService {
  ReminderNotificationService._();

  static final instance = ReminderNotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final notifications =
        await android?.requestNotificationsPermission() ?? false;
    await android?.requestExactAlarmsPermission();
    return notifications;
  }

  // Stable across app launches and Dart processes; String.hashCode is not a
  // persistence contract and must not be used for scheduled notification IDs.
  static int notificationIdFor(String id) {
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> schedule({
    required String id,
    required String title,
    required DateTime scheduledAt,
    String? noteTitle,
  }) async {
    await initialize();
    final when = tz.TZDateTime.from(scheduledAt, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) {
      throw ArgumentError('O horário do lembrete precisa estar no futuro.');
    }
    await _plugin.zonedSchedule(
      notificationIdFor(id),
      title,
      noteTitle == null ? 'Lembrete do Nottia' : 'Nota: $noteTitle',
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'nottia_reminders',
          'Lembretes',
          channelDescription: 'Avisos locais das suas notas',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: id,
    );
  }

  Future<void> cancel(String id) async {
    await initialize();
    await _plugin.cancel(notificationIdFor(id));
  }
}
