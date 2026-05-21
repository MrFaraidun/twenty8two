import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twenty8two/l10n/app_localizations.dart';
import '../../../core/constants/timer_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../timer/domain/timer_provider.dart';
import 'widgets/exercise_card.dart';

class MovementGuideScreen extends StatefulWidget {
  const MovementGuideScreen({super.key});

  @override
  State<MovementGuideScreen> createState() => _MovementGuideScreenState();
}

class _MovementGuideScreenState extends State<MovementGuideScreen> {
  late int _timeLeft;
  Timer? _localTimer;

  @override
  void initState() {
    super.initState();
    _timeLeft = TimerConstants.moveDurationSeconds;
    _startLocalTimer();
  }

  void _startLocalTimer() {
    _localTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _finishMovement();
      }
    });
  }

  void _finishMovement() {
    _localTimer?.cancel();
    if (!mounted) return;

    // Tell provider we are done, it starts sit phase again
    context.read<TimerProvider>().finishMovement();
    Navigator.pop(context); // Close overlay
  }

  @override
  void dispose() {
    _localTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int minutes = _timeLeft ~/ 60;
    int seconds = _timeLeft % 60;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme
          .cardBackground, // Slightly lighter than pure background for overlay feel
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // If they close early, we still assume they sit down
            _finishMovement();
          },
        ),
        title: Text(l10n.staminaGuide, style: const TextStyle(fontSize: 14)),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline), onPressed: () {}),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.timeToMove,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppTheme.primaryAccent,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                minutes > 0
                    ? '$minutes ${l10n.minutesRemaining}'
                    : '$seconds ${l10n.secondsRemaining}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.primaryAccent,
                  fontWeight: FontWeight.normal,
                ),
              ),
              const SizedBox(height: 32),

              // Local Timer Display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTimeBox(
                    minutes.toString().padLeft(2, '0'),
                    l10n.minutesLabel,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      ':',
                      style: TextStyle(
                        fontSize: 48,
                        color: AppTheme.primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildTimeBox(
                    seconds.toString().padLeft(2, '0'),
                    l10n.secondsLabel,
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // Exercise Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    ExerciseCard(
                      icon: Icons.sync,
                      title: l10n.neckRolls,
                      duration: '30 ${l10n.secLabel}',
                    ),
                    ExerciseCard(
                      icon: Icons.unfold_more,
                      title: l10n.shoulderShrugs,
                      duration: '30 ${l10n.secLabel}',
                    ),
                    ExerciseCard(
                      icon: Icons.rotate_right,
                      title: l10n.ankleRotation,
                      duration: '30 ${l10n.secLabel}',
                    ),
                    ExerciseCard(
                      icon: Icons.directions_run,
                      title: l10n.highKnees,
                      duration: '30 ${l10n.secLabel}',
                    ),
                  ],
                ),
              ),

              // Finish Button
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _finishMovement,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.movementDone,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.background,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.keyboard_return,
                      color: AppTheme.background,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '${l10n.activeStreak}: 12 🔥', // Placeholder
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryAccent.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryAccent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryAccent,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
