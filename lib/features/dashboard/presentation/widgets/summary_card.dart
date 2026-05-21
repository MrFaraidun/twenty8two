import 'package:flutter/material.dart';
import 'package:twenty8two/l10n/app_localizations.dart';
import '../../../../core/constants/timer_constants.dart';
import '../../../../core/theme/app_theme.dart';

class SummaryCard extends StatelessWidget {
  final Phase phase;
  final bool isActive;
  final int durationMinutes;

  const SummaryCard({
    super.key,
    required this.phase,
    required this.isActive,
    required this.durationMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String title = '';
    String description = '';

    switch (phase) {
      case Phase.sit:
        title = l10n.sitPhase;
        description = l10n.sitDescription;
        break;
      case Phase.stand:
        title = l10n.standPhase;
        description = l10n.standDescription;
        break;
      case Phase.move:
        title = l10n.movePhase;
        description = l10n.moveDescription;
        break;
    }

    final size = MediaQuery.sizeOf(context);
    final cardPadV = (size.height * 0.022).clamp(12.0, 22.0);
    final cardPadH = size.width * 0.04;
    final iconSize = (size.width * 0.065).clamp(20.0, 32.0);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isActive ? AppTheme.primaryAccent : Colors.transparent,
          width: 2,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: cardPadV, horizontal: cardPadH),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(cardPadH * 0.55),
              decoration: BoxDecoration(
                color: isActive
                    ? AppTheme.primaryAccent
                    : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                TimerConstants.getPhaseIcon(phase),
                color: isActive
                    ? Theme.of(context).scaffoldBackgroundColor
                    : AppTheme.primaryAccent,
                size: iconSize,
              ),
            ),
            SizedBox(width: cardPadH),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$durationMinutes ${l10n.minutesLabel.toLowerCase()}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isActive
                        ? AppTheme.primaryAccent
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isActive ? l10n.active : l10n.pending,
                  style: TextStyle(
                    color: isActive
                        ? AppTheme.primaryAccent
                        : AppTheme.secondaryText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
