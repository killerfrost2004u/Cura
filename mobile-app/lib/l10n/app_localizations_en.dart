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

  @override
  String get appControl => 'App control';

  @override
  String get voiceTitle => 'Voice assistant';

  @override
  String get chatTitle => 'AI chat';

  @override
  String get scripted => 'Scripted responses';

  @override
  String get newChat => 'New conversation';

  @override
  String get chatEmpty => 'Choose a prompt to start the demo.';

  @override
  String get preparing => 'Preparing a demo reply…';

  @override
  String get replyFailed =>
      'Demo reply failed. Turn off the error scenario and send again.';

  @override
  String get mySchedule => 'My schedule';

  @override
  String get schedulePrompt => 'What’s on my schedule?';

  @override
  String get voiceSample => 'Use voice sample';

  @override
  String get voicePrompt => 'Read my reminders';

  @override
  String get compose => 'Message CURA…';

  @override
  String get sendMessage => 'Send message';

  @override
  String get simulateFailure => 'Simulate unavailable service';

  @override
  String get adhdMode => 'ADHD';

  @override
  String get currentTask => 'Current task';

  @override
  String get taskPlanner => 'Task planner';

  @override
  String get brainDump => 'Brain dump';

  @override
  String get oneThing => 'ONE THING AT A TIME';

  @override
  String get caughtUp => 'You’re all caught up';

  @override
  String get smallStep => 'Start with one small step. There’s no rush.';

  @override
  String get startTask => 'Start task';

  @override
  String get pauseTask => 'Pause task';

  @override
  String get completeTask => 'Complete task';

  @override
  String get tasksCompleted => 'tasks completed';

  @override
  String get taskItems => 'Scheduled items';

  @override
  String get taskAdd => 'Add';

  @override
  String get taskEmpty => 'Nothing scheduled here yet.';

  @override
  String get taskMin => 'min';

  @override
  String get taskHighPriority => 'High priority';

  @override
  String get taskScheduled => 'Scheduled';

  @override
  String get taskCompleted => 'Completed';

  @override
  String get taskUndo => 'Undo';

  @override
  String get taskComplete => 'Complete';

  @override
  String get taskEdit => 'Edit';

  @override
  String get taskDetails => 'Edit details';

  @override
  String get taskName => 'Name';

  @override
  String get taskNameError => 'Enter a name.';

  @override
  String get taskCategory => 'Category';

  @override
  String get taskPersonal => 'Personal';

  @override
  String get taskMedication => 'Medication';

  @override
  String get taskWellness => 'Wellness';

  @override
  String get taskPriority => 'Priority';

  @override
  String get taskStandard => 'Standard';

  @override
  String get taskHigh => 'High';

  @override
  String get taskMinutes => 'Estimated minutes';

  @override
  String get taskMinutesError => 'Enter a whole number from 1 to 240.';

  @override
  String get taskSteps => 'Small steps';

  @override
  String get taskBreakdown => 'Use sample breakdown';

  @override
  String get taskSample => '1. Gather what you need\n2. Do the smallest useful step\n3. Review and close';

  @override
  String get taskSave => 'Save';

  @override
  String get taskDelete => 'Delete';

  @override
  String get thoughtPrompt => 'What’s on your mind?';

  @override
  String get thoughtSample => 'Plan a quiet afternoon';

  @override
  String get thoughtCapture => 'Capture thought';

  @override
  String get thoughtError => 'Enter a thought.';

  @override
  String get thoughtConvert => 'Turn into task';

  @override
  String get adhdLoading => 'Loading tasks and thoughts…';

  @override
  String get adhdLoadError => 'Couldn’t load tasks and thoughts.';

  @override
  String get adhdSaveError => 'Couldn’t save changes. Please try again.';

  @override
  String get adhdRetry => 'Retry';

  @override
  String get adhdTemporary => 'Secure storage unavailable. Changes are temporary.';

  @override
  String demoReply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Demo reply: You have $count open reminders today.',
      one: 'Demo reply: You have one open reminder today.',
      zero: 'Demo reply: You have no open reminders today.',
    );
    return '$_temp0 Check your dashboard for details.';
  }

  @override
  String get focusTitle => 'Focus levels';

  @override
  String get moodTitle => 'Mood check-in';

  @override
  String get progressTitle => 'Daily progress';

  @override
  String get timerTitle => 'Focus timer';

  @override
  String get timerFocus => 'Focus';

  @override
  String get timerShort => 'Short break';

  @override
  String get timerLong => 'Long break';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerReset => 'Reset';

  @override
  String get timerMinutes => 'Focus minutes';

  @override
  String get timerRemaining => 'Time remaining';

  @override
  String get timerFinished => 'Interval complete';

  @override
  String get timerPaused => 'Paused';

  @override
  String get timerRunning => 'Running';

  @override
  String get timerReady => 'Ready';

  @override
  String get timerAmbient => 'Ambient sound is unavailable';

  @override
  String get sessionTotal => 'Focus sessions completed';

  @override
  String get progressPeriod => 'All time · Includes all saved tasks and completed focus sessions';

  @override
  String get progressTasks => 'Tasks completed';

  @override
  String get progressRest => 'Small steps count. Take a break if you need one.';

  @override
  String get checkFocus => 'How focused do you feel?';

  @override
  String get checkMood => 'How are you feeling?';

  @override
  String get checkReflection => 'For your reflection only, not a clinical measurement.';

  @override
  String get checkNotes => 'Optional notes';

  @override
  String get checkSave => 'Save check-in';

  @override
  String get checkSaved => 'Check-in saved';

  @override
  String get checkRecent => 'Recent check-ins';

  @override
  String get checkEmpty => 'No check-ins yet.';

  @override
  String get checkRequired => 'Choose an option to save.';

  @override
  String get checkLight => 'Light';

  @override
  String get checkSteady => 'Steady';

  @override
  String get checkDeep => 'Deep';

  @override
  String get checkStruggling => 'Struggling';

  @override
  String get checkLow => 'Low';

  @override
  String get checkOkay => 'Okay';

  @override
  String get checkGood => 'Good';

  @override
  String get checkGreat => 'Great';

  @override
  String get timerError => 'Couldn’t load or save the timer. Retry to restore the saved timer.';

  @override
  String get checkError => 'Couldn’t load or save check-ins. Please try again.';
}
