import 'package:flutter/material.dart';

enum Phase { sit, stand, move }

class TimerConstants {
  // Configurable base durations (in seconds for testing, but typically minutes)
  static const int sitDurationMinutes = 20;
  static const int standDurationMinutes = 8;
  static const int moveDurationMinutes = 2;

  // Convert to seconds for the actual timer logic
  static const int sitDurationSeconds = sitDurationMinutes * 60;
  static const int standDurationSeconds = standDurationMinutes * 60;
  static const int moveDurationSeconds = moveDurationMinutes * 60;

  static String getPhaseName(Phase phase) {
    switch (phase) {
      case Phase.sit:
        return 'SIT PHASE';
      case Phase.stand:
        return 'STAND PHASE';
      case Phase.move:
        return 'MOVE PHASE';
    }
  }

  static String getPhaseDescription(Phase phase) {
    switch (phase) {
      case Phase.sit:
        return 'Active Focus Period';
      case Phase.stand:
        return 'Improve Posture';
      case Phase.move:
        return 'Boost Circulation';
    }
  }

  static IconData getPhaseIcon(Phase phase) {
    switch (phase) {
      case Phase.sit:
        return Icons.chair_alt; // Or a custom armchair icon
      case Phase.stand:
        return Icons.accessibility_new; // Or a standing desk context
      case Phase.move:
        return Icons.directions_run; // Or walking
    }
  }
}
