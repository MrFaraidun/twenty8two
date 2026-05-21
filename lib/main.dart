import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:twenty8two/features/dashboard/presentation/dashboard_screen.dart';
import 'package:twenty8two/l10n/app_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/onboarding_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/localization/fallback_localizations_delegate.dart';
import 'features/settings/presentation/language_selection_screen.dart';
import 'features/settings/presentation/welcome_screen.dart';
import 'features/timer/domain/timer_provider.dart';
import 'core/widgets/app_logo.dart';
import 'core/services/notification_service.dart';
import 'core/services/background_time_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize native background notifications
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.requestPermissions();

  // Initialize Android Foreground Background Service
  final bgService = BackgroundTimeService();
  await bgService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => OnboardingProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // TimerProvider holds a ref to SettingsProvider for sound/vibe alerts
        ChangeNotifierProxyProvider<SettingsProvider, TimerProvider>(
          create: (_) => TimerProvider(),
          update: (_, settings, timer) {
            (timer ?? TimerProvider()).attachSettings(settings);
            return timer ?? TimerProvider();
          },
        ),
      ],
      child: const StaminaApp(),
    ),
  );
}

class StaminaApp extends StatelessWidget {
  const StaminaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<LocaleProvider, OnboardingProvider, ThemeProvider>(
      builder:
          (context, localeProvider, onboardingProvider, themeProvider, child) {
            return MaterialApp(
              title: '20-8-2',
              debugShowCheckedModeBanner: false,
              locale: localeProvider.locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                FallbackMaterialLocalizationDelegate(),
                FallbackCupertinoLocalizationDelegate(),
                FallbackWidgetsLocalizationDelegate(),
              ],
              supportedLocales: const [
                Locale('en'),
                Locale('ar'),
                Locale('ku'),
              ],
              theme: AppTheme.lightTheme(
                localeProvider.locale?.languageCode ?? 'en',
              ),
              darkTheme: AppTheme.darkTheme(
                localeProvider.locale?.languageCode ?? 'en',
              ),
              themeMode: themeProvider.themeMode,
              home:
                  (!localeProvider.isInitialized ||
                      !onboardingProvider.isInitialized)
                  ? const _SplashScreen()
                  : localeProvider.locale == null
                  ? const LanguageSelectionScreen()
                  : !onboardingProvider.hasSeenOnboarding
                  ? const WelcomeScreen()
                  : const DashboardScreen(),
            );
          },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppLogo(size: 160),
            SizedBox(height: 40),
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                color: AppTheme.primaryAccent,
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
