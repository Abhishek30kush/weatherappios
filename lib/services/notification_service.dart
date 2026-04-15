import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:weather_alert/services/vibration_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Android initialization
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Stop vibration when user taps the notification
        VibrationService.stopVibration();
      },
    );

    // Create high importance channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'danger_weather_alerts', // id
      'Danger Weather Alerts', // name
      description: 'High priority notifications for weather danger',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> showDangerAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidPlatformChannelDetails =
        AndroidNotificationDetails(
      'danger_weather_alerts',
      'Danger Weather Alerts',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      fullScreenIntent: true, // Pops up on screen
      category: AndroidNotificationCategory.alarm,
      playSound: true,
    );

    const NotificationDetails platformChannelDetails =
        NotificationDetails(android: androidPlatformChannelDetails);

    // Start vibrating strongly
    VibrationService.vibrateDangerPattern();

    await _localNotificationsPlugin.show(
      id,
      title,
      body,
      platformChannelDetails,
    );
  }

  static void setupFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        showDangerAlert(
          id: message.messageId.hashCode,
          title: message.notification!.title ?? 'Weather Alert!',
          body: message.notification!.body ?? 'Check conditions immediately.',
        );
      }
    });
  }
}
