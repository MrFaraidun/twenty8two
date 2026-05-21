import 'package:flutter/material.dart';
import 'package:twenty8two/core/providers/settings_provider.dart';
import 'package:twenty8two/core/providers/theme_provider.dart';
import 'package:twenty8two/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:twenty8two/core/providers/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/timer_constants.dart';
import '../../timer/domain/timer_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Adaptive colours
  Color _cardColor(BuildContext ctx) => Theme.of(ctx).colorScheme.surface;
  Color _borderColor(BuildContext ctx) =>
      Theme.of(ctx).dividerColor.withAlpha(50);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timerProvider = context.watch<TimerProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // ── DAILY SUMMARY ─────────────────────────────────────────────────
          _sectionLabel(l10n.dailySummary, context),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _statRow(
                    context,
                    l10n.totalMovementMinutes,
                    '${timerProvider.totalMovementMinutes} ${l10n.minutesLabel.toLowerCase()}',
                  ),
                  Divider(color: _borderColor(context), height: 24),
                  _statRow(
                    context,
                    l10n.fullCyclesCompleted,
                    '${timerProvider.fullCyclesCompleted}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // ── PHASE DURATIONS ────────────────────────────────────────────────
          _sectionLabel(l10n.phaseDurations, context),
          const SizedBox(height: 12),
          _durationInput(
            context,
            l10n.sitPhase,
            timerProvider.sitDurationMinutes,
            l10n,
            (v) => timerProvider.setPhaseDuration(Phase.sit, v),
          ),
          const SizedBox(height: 10),
          _durationInput(
            context,
            l10n.standPhase,
            timerProvider.standDurationMinutes,
            l10n,
            (v) => timerProvider.setPhaseDuration(Phase.stand, v),
          ),
          const SizedBox(height: 10),
          _durationInput(
            context,
            l10n.movePhase,
            timerProvider.moveDurationMinutes,
            l10n,
            (v) => timerProvider.setPhaseDuration(Phase.move, v),
          ),
          const SizedBox(height: 28),

          // ── APPEARANCE ──────────────────────────────────────────────────────
          _sectionLabel(l10n.language, context),
          const SizedBox(height: 12),
          _languageDropdown(context),
          const SizedBox(height: 10),
          _themeDropdown(context, l10n),
          const SizedBox(height: 28),

          // ── NOTIFICATIONS ────────────────────────────────────────────────────
          _sectionLabel(l10n.alertsNotifications, context),
          const SizedBox(height: 12),
          _toggleRow(
            context,
            label: l10n.soundAlerts,
            value: settingsProvider.soundEnabled,
            onChanged: settingsProvider.setSoundEnabled,
          ),
          const SizedBox(height: 10),
          _toggleRow(
            context,
            label: l10n.vibrateOnPhaseChange,
            value: settingsProvider.vibrationEnabled,
            onChanged: settingsProvider.setVibrationEnabled,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  Widget _sectionLabel(String text, BuildContext ctx) => Text(
    text,
    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.bold,
      letterSpacing: 1.5,
    ),
  );

  Widget _statRow(BuildContext ctx, String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(child: Text(label, style: Theme.of(ctx).textTheme.bodyMedium)),
      const SizedBox(width: 16),
      Text(
        value,
        style: Theme.of(
          ctx,
        ).textTheme.titleLarge?.copyWith(color: AppTheme.primaryAccent),
      ),
    ],
  );

  Widget _dropdownShell(BuildContext ctx, String label, Widget dropdown) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _cardColor(ctx),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor(ctx)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(ctx).textTheme.bodyLarge),
          dropdown,
        ],
      ),
    );
  }

  Widget _languageDropdown(BuildContext context) {
    final provider = context.watch<LocaleProvider>();
    final code = provider.locale?.languageCode ?? 'en';
    return _dropdownShell(
      context,
      AppLocalizations.of(context)!.language,
      DropdownButton<String>(
        value: code,
        dropdownColor: _cardColor(context),
        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryAccent),
        underline: const SizedBox(),
        style: TextStyle(
          color: AppTheme.primaryAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
        ),
        onChanged: (v) {
          if (v != null) provider.setLocale(Locale(v));
        },
        items: const [
          DropdownMenuItem(value: 'en', child: Text('English')),
          DropdownMenuItem(value: 'ar', child: Text('العربية')),
          DropdownMenuItem(value: 'ku', child: Text('کوردی')),
        ],
      ),
    );
  }

  Widget _themeDropdown(BuildContext context, AppLocalizations l10n) {
    final provider = context.watch<ThemeProvider>();
    return _dropdownShell(
      context,
      l10n.theme,
      DropdownButton<ThemeMode>(
        value: provider.themeMode,
        dropdownColor: _cardColor(context),
        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryAccent),
        underline: const SizedBox(),
        style: TextStyle(
          color: AppTheme.primaryAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
        ),
        onChanged: (v) {
          if (v != null) provider.setThemeMode(v);
        },
        items: [
          DropdownMenuItem(
            value: ThemeMode.system,
            child: Text(l10n.systemTheme),
          ),
          DropdownMenuItem(
            value: ThemeMode.light,
            child: Text(l10n.lightTheme),
          ),
          DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.darkTheme)),
        ],
      ),
    );
  }

  Widget _durationInput(
    BuildContext context,
    String label,
    int currentMinutes,
    AppLocalizations l10n,
    ValueChanged<int> onChanged,
  ) {
    const presets = [2, 5, 8, 10, 15, 20, 25, 30, 45, 60];
    final isCustom = !presets.contains(currentMinutes);

    return _dropdownShell(
      context,
      label,
      DropdownButton<int>(
        value: currentMinutes,
        dropdownColor: _cardColor(context),
        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryAccent),
        underline: const SizedBox(),
        style: TextStyle(
          color: AppTheme.primaryAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
        ),
        onChanged: (v) {
          if (v == -1) {
            // "Custom" was picked — open the number dialog
            _showDurationPicker(
              context,
              label,
              currentMinutes,
              l10n,
              onChanged,
            );
          } else if (v != null) {
            onChanged(v);
          }
        },
        items: [
          // If current value is custom (not in presets), show it at top
          if (isCustom)
            DropdownMenuItem(
              value: currentMinutes,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$currentMinutes ${l10n.minutesLabel.toLowerCase()}'),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.edit,
                    size: 14,
                    color: AppTheme.primaryAccent,
                  ),
                ],
              ),
            ),
          // Standard presets
          ...presets.map(
            (v) => DropdownMenuItem(
              value: v,
              child: Text('$v ${l10n.minutesLabel.toLowerCase()}'),
            ),
          ),
          // "Custom..." entry
          DropdownMenuItem(
            value: -1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.customLabel),
                const SizedBox(width: 6),
                const Icon(Icons.edit, size: 14, color: AppTheme.primaryAccent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDurationPicker(
    BuildContext context,
    String label,
    int currentMinutes,
    AppLocalizations l10n,
    ValueChanged<int> onChanged,
  ) {
    final controller = TextEditingController(text: '$currentMinutes');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(label, style: Theme.of(context).textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryAccent,
                fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
              ),
              decoration: InputDecoration(
                suffixText: l10n.minutesLabel.toLowerCase(),
                suffixStyle: Theme.of(context).textTheme.bodyMedium,
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppTheme.primaryAccent.withAlpha(80),
                  ),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppTheme.primaryAccent,
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '1 – 120',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(
                  context,
                ).textTheme.bodySmall?.color?.withAlpha(120),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val >= 1 && val <= 120) {
                onChanged(val);
                Navigator.pop(ctx);
              }
            },
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(
    BuildContext context, {
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _cardColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor(context)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
