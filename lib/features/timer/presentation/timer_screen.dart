import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:twenty8two/l10n/app_localizations.dart';
import '../../../core/constants/timer_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/timer_provider.dart';
import '../../movement_guide/presentation/movement_guide_screen.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  @override
  void initState() {
    super.initState();
    // Listen for phase changes to trigger the Movement screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TimerProvider>().addListener(_onPhaseChanged);
    });
  }

  void _onPhaseChanged() {
    if (!mounted) return;

    final provider = context.read<TimerProvider>();
    if (provider.currentPhase == Phase.move) {
      // Pause the background timer; the movement screen has its own
      provider.pauseTimer();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MovementGuideScreen(),
          fullscreenDialog: true, // Show as a full-screen overlay
        ),
      ).then((_) {
        // When coming back, start again at sit usually, handled by MovementGuide buttons mostly
        // But making sure timer is resumed if we just closed it without "finish" button
      });
    }
  }

  @override
  void dispose() {
    // We should safely remove listener, but Provider might be disposed first if app closes.
    super.dispose();
  }

  String _getLocalizedPhaseName(AppLocalizations l10n, Phase phase) {
    switch (phase) {
      case Phase.sit:
        return l10n.sitPhase;
      case Phase.stand:
        return l10n.standPhase;
      case Phase.move:
        return l10n.movePhase;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final circleRadius = (size.width * 0.38).clamp(120.0, 180.0);
    final lineWidth = (size.width * 0.04).clamp(10.0, 20.0);
    final hPad = size.width * 0.06;
    final vGap = size.height * 0.025;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Consumer<TimerProvider>(
        builder: (context, timerProvider, child) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: CircularPercentIndicator(
                      radius: circleRadius,
                      lineWidth: lineWidth,
                      percent: timerProvider.progress.clamp(
                        0.0,
                        1.0,
                      ), // Ensure between 0 and 1
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: AppTheme.cardBackground,
                      progressColor: AppTheme.primaryAccent,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            timerProvider.formattedTime,
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                TimerConstants.getPhaseIcon(
                                  timerProvider.currentPhase,
                                ),
                                color: AppTheme.primaryAccent,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getLocalizedPhaseName(
                                  l10n,
                                  timerProvider.currentPhase,
                                ),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppTheme.primaryAccent,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                      fontSize: 12,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Center(
                  child: Text(
                    l10n.remainingInInterval,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 32),

                // Next Phase Alert
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.nextUp,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    color: AppTheme.primaryAccent,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getLocalizedPhaseName(
                                l10n,
                                timerProvider.nextPhase,
                              ),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppTheme.primaryText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timerProvider.nextPhaseTimeLeft,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            TimerConstants.getPhaseIcon(
                              timerProvider.nextPhase,
                            ),
                            color: AppTheme.primaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Controls
                ElevatedButton(
                  onPressed: () {
                    if (timerProvider.isActive) {
                      timerProvider.pauseTimer();
                    } else {
                      timerProvider.startTimer();
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        timerProvider.isActive
                            ? Icons.pause_circle_outline
                            : Icons.play_circle_outline,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timerProvider.isActive
                            ? l10n.pauseCycle
                            : l10n.resumeCycle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    timerProvider.resetDay();
                    Navigator.pop(context); // Go back to dashboard on reset
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.refresh),
                      const SizedBox(width: 8),
                      Text(l10n.resetDay),
                    ],
                  ),
                ),
                SizedBox(height: vGap),
              ],
            ),
          );
        },
      ),
    );
  }
}
