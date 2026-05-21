import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';

class SettingsProvider with ChangeNotifier {
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  // The audioplayer used to play the custom alert asset
  final AudioPlayer _player = AudioPlayer();

  SettingsProvider() {
    _load();
  }

  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('sound_enabled') ?? true;
    _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration_enabled', value);
    notifyListeners();
  }

  /// Called by TimerProvider whenever a phase completes.
  Future<void> triggerPhaseAlert() async {
    if (_soundEnabled) {
      try {
        // Stop any currently playing sound before starting the new one
        await _player.stop();
        // Play the bundled C5-E5 chime asset
        await _player.play(AssetSource('alert.wav'));
      } catch (_) {
        await SystemSound.play(SystemSoundType.alert);
      }
    }
    if (_vibrationEnabled) {
      try {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator == true) {
          // Distinct triple pulse for the phase change
          Vibration.vibrate(pattern: [0, 250, 150, 250, 150, 250]);
        }
      } catch (_) {
        // Fallback for missing hardware
        HapticFeedback.heavyImpact();
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
