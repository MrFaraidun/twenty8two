import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundTimeService {
  static final BackgroundTimeService _instance =
      BackgroundTimeService._internal();
  factory BackgroundTimeService() => _instance;
  BackgroundTimeService._internal();

  final service = FlutterBackgroundService();

  Future<void> init() async {
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
      ),
    );
  }

  void start() {
    service.startService();
  }
}

// -----------------------------------------------------------------------------
// BACKGROUND ISOLATE ENTRY POINT
// -----------------------------------------------------------------------------
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize flutter_local_notifications DIRECTLY in this isolate.
  final FlutterLocalNotificationsPlugin bgNotifications =
      FlutterLocalNotificationsPlugin();

  await bgNotifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );

  // Create a high-importance channel with custom sound for phase alerts
  const AndroidNotificationChannel alertChannel = AndroidNotificationChannel(
    'phase_complete_alert',
    'Phase Complete Alerts',
    description: 'Alerts when a timer phase completes',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
    sound: RawResourceAndroidNotificationSound('alert'),
  );

  await bgNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(alertChannel);

  Timer? globalTimer;
  int timeLeft = 0;
  String currentPhase = 'sit';

  service.on('start_timer').listen((event) async {
    if (event == null) return;
    timeLeft = event['time_left'] ?? 0;
    currentPhase = event['phase'] ?? 'sit';

    globalTimer?.cancel();

    final prefs = await SharedPreferences.getInstance();

    globalTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (timeLeft > 0) {
        timeLeft--;

        service.invoke('update', {
          "time_left": timeLeft,
          "phase": currentPhase,
        });

        if (service is AndroidServiceInstance) {
          int displayMinutes = timeLeft ~/ 60;
          int displaySeconds = timeLeft % 60;
          String timeStr =
              '${displayMinutes.toString().padLeft(2, '0')}:${displaySeconds.toString().padLeft(2, '0')}';

          String emoji = '🪑';
          if (currentPhase == 'stand') emoji = '🧍';
          if (currentPhase == 'move') emoji = '🚶';

          service.setForegroundNotificationInfo(
            title: "20-8-2 Active",
            content: "$emoji $currentPhase phase • $timeStr remaining",
          );
        }
      } else {
        // --- PHASE COMPLETE --- //
        await prefs.reload();
        final sound = prefs.getBool('sound_enabled') ?? true;
        final vibe = prefs.getBool('vibration_enabled') ?? true;

        try {
          String phaseLabel =
              currentPhase[0].toUpperCase() + currentPhase.substring(1);

          await bgNotifications.show(
            999,
            '⏰ $phaseLabel Phase Complete!',
            'Time to switch! Tap to open the app.',
            NotificationDetails(
              android: AndroidNotificationDetails(
                'phase_complete_alert',
                'Phase Complete Alerts',
                channelDescription: 'Alerts when a timer phase completes',
                importance: Importance.high,
                priority: Priority.high,
                playSound: sound,
                enableVibration: vibe,
                sound: sound
                    ? const RawResourceAndroidNotificationSound('alert')
                    : null,
                vibrationPattern: vibe
                    ? Int64List.fromList([0, 250, 150, 250, 150, 250])
                    : null,
              ),
            ),
          );
        } catch (e) {
          debugPrint("Background notification error: $e");
        }

        // Track stats if we finished a move
        if (currentPhase == 'move') {
          int cycles = prefs.getInt('cycles_today') ?? 0;
          await prefs.setInt('cycles_today', cycles + 1);
        }

        // Determine NEXT phase and its duration
        String nextPhase = 'sit';
        int nextDuration = 20 * 60;

        if (currentPhase == 'sit') {
          nextPhase = 'stand';
          nextDuration = prefs.getInt('stand_duration') ?? (8 * 60);
        } else if (currentPhase == 'stand') {
          nextPhase = 'move';
          nextDuration = prefs.getInt('move_duration') ?? (2 * 60);
        } else if (currentPhase == 'move') {
          nextPhase = 'sit';
          nextDuration = prefs.getInt('sit_duration') ?? (20 * 60);
        }

        currentPhase = nextPhase;
        timeLeft = nextDuration;

        service.invoke('phase_complete');
        service.invoke('update', {
          "time_left": timeLeft,
          "phase": currentPhase,
        });
      }
    });
  });

  service.on('pause_timer').listen((event) {
    globalTimer?.cancel();
    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: "20-8-2 Paused",
        content: "Timer is currently paused.",
      );
    }
  });

  service.on('stop_service').listen((event) {
    globalTimer?.cancel();
    service.stopSelf();
  });
}
