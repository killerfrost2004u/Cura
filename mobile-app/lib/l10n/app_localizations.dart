import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CURA'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Care that adapts to you.'**
  String get appTagline;

  /// No description provided for @adaptiveInterfaceSystem.
  ///
  /// In en, this message translates to:
  /// **'Adaptive Interface System'**
  String get adaptiveInterfaceSystem;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password (8 characters minimum)'**
  String get passwordHint;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @exploreCura.
  ///
  /// In en, this message translates to:
  /// **'Explore CURA'**
  String get exploreCura;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day, made easier'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adaptive workspace ready for your selected care mode.'**
  String get homeSubtitle;

  /// No description provided for @modeNormalTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get modeNormalTitle;

  /// No description provided for @modeNormalDesc.
  ///
  /// In en, this message translates to:
  /// **'Everyday assistance'**
  String get modeNormalDesc;

  /// No description provided for @modeAlzTitle.
  ///
  /// In en, this message translates to:
  /// **'Alzheimer\'s'**
  String get modeAlzTitle;

  /// No description provided for @modeAlzDesc.
  ///
  /// In en, this message translates to:
  /// **'Simple, reassuring guidance'**
  String get modeAlzDesc;

  /// No description provided for @modeAdhdTitle.
  ///
  /// In en, this message translates to:
  /// **'ADHD'**
  String get modeAdhdTitle;

  /// No description provided for @modeAdhdDesc.
  ///
  /// In en, this message translates to:
  /// **'One step at a time'**
  String get modeAdhdDesc;

  /// No description provided for @modeCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get modeCareTitle;

  /// No description provided for @modeCareDesc.
  ///
  /// In en, this message translates to:
  /// **'Connected care overview'**
  String get modeCareDesc;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get navVoice;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get navSchedule;

  /// No description provided for @navFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get navFamily;

  /// No description provided for @navHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get navHelp;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get navTimer;

  /// No description provided for @navTracking.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get navTracking;

  /// No description provided for @navMeds.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get navMeds;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navProfileSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile & settings'**
  String get navProfileSettings;

  /// No description provided for @navAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get navAccessibility;

  /// No description provided for @navModes.
  ///
  /// In en, this message translates to:
  /// **'Choose a mode'**
  String get navModes;

  /// No description provided for @navDevices.
  ///
  /// In en, this message translates to:
  /// **'Device management'**
  String get navDevices;

  /// No description provided for @navPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Permissions & privacy'**
  String get navPrivacy;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @plannedFeatureNotice.
  ///
  /// In en, this message translates to:
  /// **'{feature} is a planned feature for upcoming phases.'**
  String plannedFeatureNotice(String feature);

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed.'**
  String get loginFailed;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed.'**
  String get registrationFailed;

  /// No description provided for @invalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input.'**
  String get invalidInput;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unknownError;

  /// No description provided for @appControl.
  ///
  /// In en, this message translates to:
  /// **'App control'**
  String get appControl;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice assistant'**
  String get voiceTitle;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get chatTitle;

  /// No description provided for @scripted.
  ///
  /// In en, this message translates to:
  /// **'Scripted responses'**
  String get scripted;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newChat;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a prompt to start the demo.'**
  String get chatEmpty;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing a demo reply…'**
  String get preparing;

  /// No description provided for @replyFailed.
  ///
  /// In en, this message translates to:
  /// **'Demo reply failed. Turn off the error scenario and send again.'**
  String get replyFailed;

  /// No description provided for @mySchedule.
  ///
  /// In en, this message translates to:
  /// **'My schedule'**
  String get mySchedule;

  /// No description provided for @schedulePrompt.
  ///
  /// In en, this message translates to:
  /// **'What’s on my schedule?'**
  String get schedulePrompt;

  /// No description provided for @voiceSample.
  ///
  /// In en, this message translates to:
  /// **'Use voice sample'**
  String get voiceSample;

  /// No description provided for @voicePrompt.
  ///
  /// In en, this message translates to:
  /// **'Read my reminders'**
  String get voicePrompt;

  /// No description provided for @compose.
  ///
  /// In en, this message translates to:
  /// **'Message CURA…'**
  String get compose;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @simulateFailure.
  ///
  /// In en, this message translates to:
  /// **'Simulate unavailable service'**
  String get simulateFailure;

  /// No description provided for @demoReply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Demo reply: You have no open reminders today.} =1{Demo reply: You have one open reminder today.} other{Demo reply: You have {count} open reminders today.}} Check your dashboard for details.'**
  String demoReply(int count);

  String get adhdMode;
  String get currentTask;
  String get taskPlanner;
  String get brainDump;
  String get oneThing;
  String get caughtUp;
  String get smallStep;
  String get startTask;
  String get pauseTask;
  String get completeTask;
  String get tasksCompleted;
  String get taskItems;
  String get taskAdd;
  String get taskEmpty;
  String get taskMin;
  String get taskHighPriority;
  String get taskScheduled;
  String get taskCompleted;
  String get taskUndo;
  String get taskComplete;
  String get taskEdit;
  String get taskDetails;
  String get taskName;
  String get taskNameError;
  String get taskCategory;
  String get taskPersonal;
  String get taskMedication;
  String get taskWellness;
  String get taskPriority;
  String get taskStandard;
  String get taskHigh;
  String get taskMinutes;
  String get taskMinutesError;
  String get taskSteps;
  String get taskBreakdown;
  String get taskSample;
  String get taskSave;
  String get taskDelete;
  String get thoughtPrompt;
  String get thoughtSample;
  String get thoughtCapture;
  String get thoughtError;
  String get thoughtConvert;
  String get adhdLoading;
  String get adhdLoadError;
  String get adhdSaveError;
  String get adhdRetry;
  String get adhdTemporary;
  String get focusTitle;
  String get moodTitle;
  String get progressTitle;
  String get timerTitle;
  String get timerFocus;
  String get timerShort;
  String get timerLong;
  String get timerStart;
  String get timerPause;
  String get timerResume;
  String get timerReset;
  String get timerMinutes;
  String get timerRemaining;
  String get timerFinished;
  String get timerPaused;
  String get timerRunning;
  String get timerReady;
  String get timerAmbient;
  String get sessionTotal;
  String get progressPeriod;
  String get progressTasks;
  String get progressRest;
  String get checkFocus;
  String get checkMood;
  String get checkReflection;
  String get checkNotes;
  String get checkSave;
  String get checkSaved;
  String get checkRecent;
  String get checkEmpty;
  String get checkRequired;
  String get checkLight;
  String get checkSteady;
  String get checkDeep;
  String get checkStruggling;
  String get checkLow;
  String get checkOkay;
  String get checkGood;
  String get checkGreat;
  String get timerError;
  String get checkError;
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
      <String>['ar', 'en'].contains(locale.languageCode);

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
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
