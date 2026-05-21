import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twenty8two/l10n/app_localizations.dart';
import '../../../core/constants/timer_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
import '../../timer/domain/timer_provider.dart';
import '../../timer/presentation/timer_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import 'widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final isSmall = size.height < 680; // small phones like SE / mid-range
    final hp = size.height; // shorthand

    final hPad = size.width * 0.06; // ~6% horizontal padding
    final vGap = hp * 0.025; // ~2.5% vertical gap
    final logoSize = (size.width * 0.12).clamp(40.0, 64.0);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AppLogo(size: logoSize),
                      SizedBox(width: size.width * 0.03),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.welcomeMessage,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: AppTheme.primaryAccent),
                          ),
                          Text(
                            l10n.optimizeFlow,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(letterSpacing: 1.1),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              SizedBox(height: vGap),

              // ── Auto-Cycle Toggle ───────────────────────────────────────
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: hPad * 0.8,
                  vertical: isSmall ? 4 : 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withAlpha(50),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.autoCycleMode,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Consumer<TimerProvider>(
                      builder: (context, tp, _) => Switch(
                        value: tp.autoCycleEnabled,
                        onChanged: (_) => tp.toggleAutoCycle(),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: vGap),

              // ── Routine Label ───────────────────────────────────────────
              Text(
                l10n.currentRoutine,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: vGap * 0.6),

              // ── Summary Cards (scrollable) ──────────────────────────────
              Consumer<TimerProvider>(
                builder: (context, tp, _) => Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      SummaryCard(
                        phase: Phase.sit,
                        isActive: tp.currentPhase == Phase.sit || !tp.isActive,
                        durationMinutes: tp.sitDurationMinutes,
                      ),
                      SummaryCard(
                        phase: Phase.stand,
                        isActive: false,
                        durationMinutes: tp.standDurationMinutes,
                      ),
                      SummaryCard(
                        phase: Phase.move,
                        isActive: false,
                        durationMinutes: tp.moveDurationMinutes,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Start Button ────────────────────────────────────────────
              SizedBox(height: vGap * 0.5),
              ElevatedButton(
                onPressed: () {
                  context.read<TimerProvider>().startTimer();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TimerScreen()),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow, color: AppTheme.background),
                    const SizedBox(width: 8),
                    Text(
                      l10n.startWorkDay,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.background,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: vGap * 0.4),
              Center(
                child: Text(
                  '${l10n.nextCycleStartsIn} 12:45',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(letterSpacing: 1.5),
                ),
              ),
              SizedBox(height: vGap * 0.3),
            ],
          ),
        ),
      ),
    );
  }
}
