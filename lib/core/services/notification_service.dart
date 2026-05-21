import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:twenty8two/core/constants/timer_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  static const int _phaseNotificationId = 8202; // A unique ID for the timer

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings (requests permissions on start)
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap if needed
      },
    );

    _isInitialized = true;
  }

  Future<void> requestPermissions() async {
    // Android 13+ requires explicit permission request
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();
  }

  Future<void> schedulePhaseCompletionNotification({
    required Phase currentPhase,
    required Phase nextPhase,
    required int secondsRemaining,
    required bool soundEnabled,
    required bool vibrationEnabled,
  }) async {
    await cancelAll(); // Ensure only one timer notification is active at a time

    final scheduledDate = tz.TZDateTime.now(
      tz.local,
    ).add(Duration(seconds: secondsRemaining));

    // Determine the text based on the phase finishing
    String title = "Phase Complete!";
    String body = "Time for the next phase.";

    switch (currentPhase) {
      case Phase.sit:
        title = "Sit Time Over 🪑";
        body = "Time to stand up!";
        break;
      case Phase.stand:
        title = "Stand Time Over 🧍";
        body = "Time to move around!";
        break;
      case Phase.move:
        title = "Move Time Over 🚶";
        body = "Great job! Ready to sit again?";
        break;
    }

    // Vibration pattern matching our custom triple-pulse (0 delay, 250 on, 150 off, etc)
    final Int64List vibrationPattern = Int64List.fromList([
      0,
      250,
      150,
      250,
      150,
      250,
    ]);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'twenty8two_timer_channel',
          'Phase Alerts',
          channelDescription: 'Notifications for when a timer phase completes',
          importance: Importance.max,
          priority: Priority.max,
          playSound: soundEnabled,
          enableVibration: vibrationEnabled,
          // Use the raw bundled alert.wav if sound is enabled
          sound: soundEnabled
              ? const RawResourceAndroidNotificationSound('alert')
              : null,
          vibrationPattern: vibrationPattern,
          category: AndroidNotificationCategory
              .alarm, // Treat as alarm to cut through DND optionally
          visibility: NotificationVisibility.public,
        );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentSound: soundEnabled,
      presentAlert: true,
      presentBadge: true,
      sound: soundEnabled ? 'alert.wav' : null,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.zonedSchedule(
      _phaseNotificationId,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );
  }

  Future<void> showStickyForegroundNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'twenty8two_timer_channel',
          'Phase Alerts',
          channelDescription: 'Ongoing timer background service',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          playSound: false,
          enableVibration: false,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      888, // Must match foregroundServiceNotificationId from init
      title,
      body,
      details,
    );
  }

  Future<void> fireImmediatePhaseCompleteAlert({
    required String phase,
    required bool soundEnabled,
    required bool vibrationEnabled,
  }) async {
    await cancelAll();

    String title = "Phase Complete!";
    String body = "Time for the next phase.";

    if (phase == 'sit') {
      title = "Sit Time Over 🪑";
      body = "Time to stand up!";
    } else if (phase == 'stand') {
      title = "Stand Time Over 🧍";
      body = "Time to move around!";
    } else if (phase == 'move') {
      title = "Move Time Over 🚶";
      body = "Great job! Ready to sit again?";
    }

    final Int64List vibrationPattern = Int64List.fromList([
      0,
      250,
      150,
      250,
      150,
      250,
    ]);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'twenty8two_timer_channel',
          'Phase Alerts',
          importance: Importance.max,
          priority: Priority.max,
          playSound: soundEnabled,
          enableVibration: vibrationEnabled,
          sound: soundEnabled
              ? const RawResourceAndroidNotificationSound('alert')
              : null,
          vibrationPattern: vibrationPattern,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
        );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentSound: soundEnabled,
      presentAlert: true,
      presentBadge: true,
      sound: soundEnabled ? 'alert.wav' : null,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      _phaseNotificationId,
      title,
      body,
      notificationDetails,
    );
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
