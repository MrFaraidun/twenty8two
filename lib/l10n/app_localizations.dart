import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ku.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ku'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Stamina'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'WELCOME TO STAMINA'**
  String get welcomeMessage;

  /// No description provided for @optimizeFlow.
  ///
  /// In en, this message translates to:
  /// **'OPTIMIZE YOUR FLOW'**
  String get optimizeFlow;

  /// No description provided for @autoCycleMode.
  ///
  /// In en, this message translates to:
  /// **'AUTO-CYCLE MODE'**
  String get autoCycleMode;

  /// No description provided for @currentRoutine.
  ///
  /// In en, this message translates to:
  /// **'CURRENT ROUTINE'**
  String get currentRoutine;

  /// No description provided for @startWorkDay.
  ///
  /// In en, this message translates to:
  /// **'START WORK DAY'**
  String get startWorkDay;

  /// No description provided for @nextCycleStartsIn.
  ///
  /// In en, this message translates to:
  /// **'NEXT CYCLE STARTS IN'**
  String get nextCycleStartsIn;

  /// No description provided for @sitPhase.
  ///
  /// In en, this message translates to:
  /// **'Sit'**
  String get sitPhase;

  /// No description provided for @sitDescription.
  ///
  /// In en, this message translates to:
  /// **'Active Focus Period'**
  String get sitDescription;

  /// No description provided for @standPhase.
  ///
  /// In en, this message translates to:
  /// **'Stand'**
  String get standPhase;

  /// No description provided for @standDescription.
  ///
  /// In en, this message translates to:
  /// **'Improve Posture'**
  String get standDescription;

  /// No description provided for @movePhase.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get movePhase;

  /// No description provided for @moveDescription.
  ///
  /// In en, this message translates to:
  /// **'Boost Circulation'**
  String get moveDescription;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get active;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get pending;

  /// No description provided for @remainingInInterval.
  ///
  /// In en, this message translates to:
  /// **'Remaining in current interval'**
  String get remainingInInterval;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'NEXT UP'**
  String get nextUp;

  /// No description provided for @pauseCycle.
  ///
  /// In en, this message translates to:
  /// **'Pause Cycle'**
  String get pauseCycle;

  /// No description provided for @resumeCycle.
  ///
  /// In en, this message translates to:
  /// **'Resume Cycle'**
  String get resumeCycle;

  /// No description provided for @resetDay.
  ///
  /// In en, this message translates to:
  /// **'Reset Day'**
  String get resetDay;

  /// No description provided for @staminaGuide.
  ///
  /// In en, this message translates to:
  /// **'STAMINA GUIDE'**
  String get staminaGuide;

  /// No description provided for @timeToMove.
  ///
  /// In en, this message translates to:
  /// **'TIME TO MOVE!'**
  String get timeToMove;

  /// No description provided for @minutesRemaining.
  ///
  /// In en, this message translates to:
  /// **'Minutes Remaining'**
  String get minutesRemaining;

  /// No description provided for @secondsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Seconds Remaining'**
  String get secondsRemaining;

  /// No description provided for @minutesLabel.
  ///
  /// In en, this message translates to:
  /// **'MINUTES'**
  String get minutesLabel;

  /// No description provided for @customLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom...'**
  String get customLabel;

  /// No description provided for @secondsLabel.
  ///
  /// In en, this message translates to:
  /// **'SECONDS'**
  String get secondsLabel;

  /// No description provided for @movementDone.
  ///
  /// In en, this message translates to:
  /// **'MOVEMENT DONE: BACK TO SIT'**
  String get movementDone;

  /// No description provided for @activeStreak.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE STREAK'**
  String get activeStreak;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settings;

  /// No description provided for @dailySummary.
  ///
  /// In en, this message translates to:
  /// **'DAILY SUMMARY'**
  String get dailySummary;

  /// No description provided for @totalMovementMinutes.
  ///
  /// In en, this message translates to:
  /// **'Total Movement Minutes'**
  String get totalMovementMinutes;

  /// No description provided for @fullCyclesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Full Cycles Completed'**
  String get fullCyclesCompleted;

  /// No description provided for @phaseDurations.
  ///
  /// In en, this message translates to:
  /// **'PHASE DURATIONS'**
  String get phaseDurations;

  /// No description provided for @alertsNotifications.
  ///
  /// In en, this message translates to:
  /// **'ALERTS & NOTIFICATIONS'**
  String get alertsNotifications;

  /// No description provided for @soundAlerts.
  ///
  /// In en, this message translates to:
  /// **'Sound Alerts'**
  String get soundAlerts;

  /// No description provided for @vibrateOnPhaseChange.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on Phase Change'**
  String get vibrateOnPhaseChange;

  /// No description provided for @neckRolls.
  ///
  /// In en, this message translates to:
  /// **'Neck Rolls'**
  String get neckRolls;

  /// No description provided for @shoulderShrugs.
  ///
  /// In en, this message translates to:
  /// **'Shoulder Shrugs'**
  String get shoulderShrugs;

  /// No description provided for @ankleRotation.
  ///
  /// In en, this message translates to:
  /// **'Ankle Rotation'**
  String get ankleRotation;

  /// No description provided for @highKnees.
  ///
  /// In en, this message translates to:
  /// **'High Knees'**
  String get highKnees;

  /// No description provided for @secLabel.
  ///
  /// In en, this message translates to:
  /// **'SEC'**
  String get secLabel;

  /// No description provided for @welcomeTitle1.
  ///
  /// In en, this message translates to:
  /// **'The 20-8-2 Rule'**
  String get welcomeTitle1;

  /// No description provided for @welcomeDesc1.
  ///
  /// In en, this message translates to:
  /// **'Sit for 20 minutes, stand for 8 minutes, and move for 2 minutes to optimize your health and focus.'**
  String get welcomeDesc1;

  /// No description provided for @welcomeTitle2.
  ///
  /// In en, this message translates to:
  /// **'Seamless Tracking'**
  String get welcomeTitle2;

  /// No description provided for @welcomeDesc2.
  ///
  /// In en, this message translates to:
  /// **'Stamina automatically tracks your cycles and gracefully alerts you when it\'s time to change posture.'**
  String get welcomeDesc2;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ku'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ku':
      return AppLocalizationsKu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
