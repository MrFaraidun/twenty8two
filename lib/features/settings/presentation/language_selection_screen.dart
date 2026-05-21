import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twenty8two/core/providers/locale_provider.dart';
import 'package:twenty8two/core/theme/app_theme.dart';
import 'package:twenty8two/features/settings/presentation/welcome_screen.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'WELCOME TO STAMINA CHOOSE YOUR LANGUAGE',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppTheme.primaryAccent),
              ),
              const SizedBox(height: 48),
              _buildLanguageButton(context, 'English', const Locale('en')),
              const SizedBox(height: 16),
              _buildLanguageButton(context, 'العربية', const Locale('ar')),
              const SizedBox(height: 16),
              _buildLanguageButton(
                context,
                'کوردی (سۆرانی)',
                const Locale('ku'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(
    BuildContext context,
    String label,
    Locale locale,
  ) {
    return ElevatedButton(
      onPressed: () async {
        final provider = context.read<LocaleProvider>();
        await provider.setLocale(locale);

        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 20),
      ),
      child: Text(label, style: const TextStyle(fontSize: 18)),
    );
  }
}
