// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CURA';

  @override
  String get appTagline => 'Care that adapts to you.';

  @override
  String get adaptiveInterfaceSystem => 'Adaptive Interface System';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get emailAddress => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Password (8 characters minimum)';

  @override
  String get fullName => 'Full name';

  @override
  String get back => 'Back';

  @override
  String get settings => 'Settings';

  @override
  String get openSettings => 'Open settings';

  @override
  String get close => 'Close';

  @override
  String get more => 'More';

  @override
  String get exploreCura => 'Explore CURA';

  @override
  String get homeTitle => 'Your day, made easier';

  @override
  String get homeSubtitle =>
      'Adaptive workspace ready for your selected care mode.';

  @override
  String get modeNormalTitle => 'Normal';

  @override
  String get modeNormalDesc => 'Everyday assistance';

  @override
  String get modeAlzTitle => 'Alzheimer\'s';

  @override
  String get modeAlzDesc => 'Simple, reassuring guidance';

  @override
  String get modeAdhdTitle => 'ADHD';

  @override
  String get modeAdhdDesc => 'One step at a time';

  @override
  String get modeCareTitle => 'Caregiver';

  @override
  String get modeCareDesc => 'Connected care overview';

  @override
  String get navHome => 'Home';

  @override
  String get navVoice => 'Voice';

  @override
  String get navChat => 'Chat';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navFamily => 'Family';

  @override
  String get navHelp => 'Help';

  @override
  String get navPlan => 'Plan';

  @override
  String get navTimer => 'Timer';

  @override
  String get navTracking => 'Location';

  @override
  String get navMeds => 'Medicine';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navProfileSettings => 'Profile & settings';

  @override
  String get navAccessibility => 'Accessibility';

  @override
  String get navModes => 'Choose a mode';

  @override
  String get navDevices => 'Device management';

  @override
  String get navPrivacy => 'Permissions & privacy';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String plannedFeatureNotice(String feature) {
    return '$feature is a planned feature for upcoming phases.';
  }

  @override
  String get loginFailed => 'Login failed.';

  @override
  String get registrationFailed => 'Registration failed.';

  @override
  String get invalidInput => 'Invalid input.';

  @override
  String get unknownError => 'Something went wrong. Please try again.';
}
