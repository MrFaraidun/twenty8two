import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../../../core/constants/timer_constants.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/notification_service.dart';

class TimerProvider with ChangeNotifier {
  SettingsProvider? _settingsProvider;
  Phase _currentPhase = Phase.sit;
  int _timeLeft = TimerConstants.sitDurationSeconds;
  bool _isActive = false;
  bool _autoCycleEnabled = true;

  int _sitDurationSeconds = TimerConstants.sitDurationSeconds;
  int _standDurationSeconds = TimerConstants.standDurationSeconds;
  int _moveDurationSeconds = TimerConstants.moveDurationSeconds;

  int _fullCyclesCompleted = 0;
  int _totalMovementSeconds = 0;

  StreamSubscription? _serviceSubscription;
  StreamSubscription? _phaseCompleteSub;

  TimerProvider() {
    _loadSettings();
    _listenToBackgroundService();
  }

  void attachSettings(SettingsProvider sp) {
    _settingsProvider = sp;
  }

  void _listenToBackgroundService() {
    final service = FlutterBackgroundService();

    _serviceSubscription = service.on('update').listen((event) {
      if (event != null) {
        _isActive = true;
        _timeLeft = event['time_left'] ?? 0;
        final phaseStr = event['phase'] ?? 'sit';

        // Convert string back to Phase
        if (phaseStr == 'sit') _currentPhase = Phase.sit;
        if (phaseStr == 'stand') _currentPhase = Phase.stand;
        if (phaseStr == 'move') _currentPhase = Phase.move;

        // Optionally, track movement locally (though it's tricky to sync exact ticks, this is close enough)
        if (_currentPhase == Phase.move && _timeLeft > 0) {
          _totalMovementSeconds++;
        }

        notifyListeners();
      }
    });

    _phaseCompleteSub = service.on('phase_complete').listen((event) {
      // Fire vibration + sound alert in the foreground
      _settingsProvider?.triggerPhaseAlert();

      // Fire a foreground notification so the user sees the popup
      final sp = _settingsProvider;
      if (sp != null) {
        String phaseName = 'sit';
        if (_currentPhase == Phase.sit) phaseName = 'sit';
        if (_currentPhase == Phase.stand) phaseName = 'stand';
        if (_currentPhase == Phase.move) phaseName = 'move';
        NotificationService().fireImmediatePhaseCompleteAlert(
          phase: phaseName,
          soundEnabled: sp.soundEnabled,
          vibrationEnabled: sp.vibrationEnabled,
        );
      }

      _isActive = false;
      // The background service updated our stats, so reload them
      _loadSettings();
      // If auto-cycle is off, the background service will keep going,
      // but we should technically stop it if the user wants strict manual mode.
      if (!_autoCycleEnabled) {
        pauseTimer();
      }
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _sitDurationSeconds =
        prefs.getInt('sit_duration') ?? TimerConstants.sitDurationSeconds;
    _standDurationSeconds =
        prefs.getInt('stand_duration') ?? TimerConstants.standDurationSeconds;
    _moveDurationSeconds =
        prefs.getInt('move_duration') ?? TimerConstants.moveDurationSeconds;

    _fullCyclesCompleted = prefs.getInt('cycles_today') ?? 0;
    _totalMovementSeconds = prefs.getInt('movement_seconds_today') ?? 0;

    if (!_isActive &&
        _currentPhase == Phase.sit &&
        _timeLeft == TimerConstants.sitDurationSeconds) {
      _timeLeft = _sitDurationSeconds;
    }
    notifyListeners();
  }

  Future<void> _saveStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('cycles_today', _fullCyclesCompleted);
    await prefs.setInt('movement_seconds_today', _totalMovementSeconds);
  }

  Future<void> setPhaseDuration(Phase phase, int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final seconds = minutes * 60;

    switch (phase) {
      case Phase.sit:
        _sitDurationSeconds = seconds;
        await prefs.setInt('sit_duration', seconds);
        if (_currentPhase == Phase.sit && !_isActive) _timeLeft = seconds;
        break;
      case Phase.stand:
        _standDurationSeconds = seconds;
        await prefs.setInt('stand_duration', seconds);
        if (_currentPhase == Phase.stand && !_isActive) _timeLeft = seconds;
        break;
      case Phase.move:
        _moveDurationSeconds = seconds;
        await prefs.setInt('move_duration', seconds);
        if (_currentPhase == Phase.move && !_isActive) _timeLeft = seconds;
        break;
    }
    notifyListeners();
  }

  // ── Getters ────────────────────────────────────────────────────────────────
  Phase get currentPhase => _currentPhase;
  int get timeLeft => _timeLeft;
  bool get isActive => _isActive;
  bool get autoCycleEnabled => _autoCycleEnabled;

  int get sitDurationMinutes => _sitDurationSeconds ~/ 60;
  int get standDurationMinutes => _standDurationSeconds ~/ 60;
  int get moveDurationMinutes => _moveDurationSeconds ~/ 60;

  int get fullCyclesCompleted => _fullCyclesCompleted;
  int get totalMovementMinutes => _totalMovementSeconds ~/ 60;

  String get formattedTime {
    int minutes = _timeLeft ~/ 60;
    int seconds = _timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    int totalDuration = _getTotalDurationForPhase(_currentPhase);
    return _timeLeft / totalDuration;
  }

  int _getTotalDurationForPhase(Phase phase) {
    switch (phase) {
      case Phase.sit:
        return _sitDurationSeconds;
      case Phase.stand:
        return _standDurationSeconds;
      case Phase.move:
        return _moveDurationSeconds;
    }
  }

  Phase get nextPhase {
    switch (_currentPhase) {
      case Phase.sit:
        return Phase.stand;
      case Phase.stand:
        return Phase.move;
      case Phase.move:
        return Phase.sit;
    }
  }

  String get nextPhaseTimeLeft {
    int minutesLength = _timeLeft ~/ 60;
    if (minutesLength == 0) return "< 1 min";
    return "$minutesLength min";
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  void toggleAutoCycle() {
    _autoCycleEnabled = !_autoCycleEnabled;
    notifyListeners();
  }

  Future<void> startTimer() async {
    if (_isActive) return;
    _isActive = true;
    notifyListeners();

    final service = FlutterBackgroundService();

    // Always stop existing service first to avoid stale listeners
    if (await service.isRunning()) {
      service.invoke('stop_service');
      await Future.delayed(const Duration(milliseconds: 300));
    }

    // Start the service fresh
    await service.startService();

    // Wait for the background isolate to fully boot and register its listeners
    await Future.delayed(const Duration(milliseconds: 1500));

    // Tell the background isolate to begin the countdown loop
    String phaseStr = 'sit';
    if (_currentPhase == Phase.stand) phaseStr = 'stand';
    if (_currentPhase == Phase.move) phaseStr = 'move';

    service.invoke('start_timer', {'time_left': _timeLeft, 'phase': phaseStr});
  }

  void pauseTimer() {
    _isActive = false;
    FlutterBackgroundService().invoke('pause_timer');
    notifyListeners();
  }

  void resetDay() {
    _isActive = false;
    FlutterBackgroundService().invoke('stop_service');
    _currentPhase = Phase.sit;
    _timeLeft = _sitDurationSeconds;
    _fullCyclesCompleted = 0;
    _totalMovementSeconds = 0;
    _saveStats();
    notifyListeners();
  }

  void jumpToPhase(Phase phase) {
    _isActive = false;
    FlutterBackgroundService().invoke('stop_service');
    _setPhase(phase);
    notifyListeners();
  }

  void finishMovement() {
    _setPhase(Phase.sit);
    startTimer();
  }

  void _setPhase(Phase nextPhaseToSet) {
    _currentPhase = nextPhaseToSet;
    switch (_currentPhase) {
      case Phase.sit:
        _timeLeft = _sitDurationSeconds;
        break;
      case Phase.stand:
        _timeLeft = _standDurationSeconds;
        break;
      case Phase.move:
        _timeLeft = _moveDurationSeconds;
        break;
    }
  }

  @override
  void dispose() {
    _serviceSubscription?.cancel();
    _phaseCompleteSub?.cancel();
    super.dispose();
  }
}
