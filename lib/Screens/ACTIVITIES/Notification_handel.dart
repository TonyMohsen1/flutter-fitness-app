// ignore_for_file: non_constant_identifier_names

import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;

// Global notification plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main_ini() async {
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings settings = InitializationSettings(
    android: androidSettings,
  );
  tz.initializeTimeZones();
  await flutterLocalNotificationsPlugin.initialize(settings);
}

void ini_Notification() {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()!
      .requestNotificationsPermission();
}

void scheduleActivityNotification(
    int id, String activityName, DateTime time) async {
  final dateTime =
      time.subtract(const Duration(minutes: 15)); // Subtract 15 minutes
  // Obtain a location, for example, 'Africa/Cairo'
  tz.Location location = tz.getLocation('Africa/Cairo');
  // Create a TZDateTime using the location and DateTime
  tz.TZDateTime tzDateTime = tz.TZDateTime.from(dateTime, location);

  const androidDetails = AndroidNotificationDetails(
    'full_screen_channel_id',
    'Full Screen Notifications',
    channelDescription: 'Notification channel for important activities',
    priority: Priority.high,
    importance: Importance.high,
    fullScreenIntent: true,
  );

  const notificationDetails = NotificationDetails(android: androidDetails);

  if (tzDateTime.isAfter(tz.TZDateTime.from(DateTime.now(), location))) {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      'Time for $activityName',
      'Tap to open', // This body can be customized based on your app's context
      tzDateTime,
      notificationDetails,
      androidAllowWhileIdle:
          true, // Ensures the notification is shown even if the device is in low power mode
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

void cancelNotification(int id) async {
  try {
    await flutterLocalNotificationsPlugin.cancel(id);
  } catch (e) {
    print('Error cancelling notification: $e');
  }
}
