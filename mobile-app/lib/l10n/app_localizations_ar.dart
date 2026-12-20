// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'CURA';

  @override
  String get appTagline => 'رعاية تتكيّف معك.';

  @override
  String get adaptiveInterfaceSystem => 'نظام واجهة تكيفي';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get emailAddress => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'كلمة المرور (8 أحرف على الأقل)';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get back => 'رجوع';

  @override
  String get settings => 'الإعدادات';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String get close => 'إغلاق';

  @override
  String get more => 'المزيد';

  @override
  String get exploreCura => 'استكشف CURA';

  @override
  String get homeTitle => 'يومك أصبح أسهل';

  @override
  String get homeSubtitle => 'مساحة العمل التكيفية جاهزة لوضع الرعاية المختار.';

  @override
  String get modeNormalTitle => 'عادي';

  @override
  String get modeNormalDesc => 'مساعدة يومية';

  @override
  String get modeAlzTitle => 'ألزهايمر';

  @override
  String get modeAlzDesc => 'إرشادات بسيطة ومطمئنة';

  @override
  String get modeAdhdTitle => 'تشتت الانتباه';

  @override
  String get modeAdhdDesc => 'خطوة واحدة في كل مرة';

  @override
  String get modeCareTitle => 'مقدّم الرعاية';

  @override
  String get modeCareDesc => 'نظرة عامة على الرعاية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navVoice => 'الصوت';

  @override
  String get navChat => 'محادثة';

  @override
  String get navSchedule => 'الجدول';

  @override
  String get navFamily => 'العائلة';

  @override
  String get navHelp => 'مساعدة';

  @override
  String get navPlan => 'التخطيط';

  @override
  String get navTimer => 'المؤقت';

  @override
  String get navTracking => 'الموقع';

  @override
  String get navMeds => 'الدواء';

  @override
  String get navAlerts => 'التنبيهات';

  @override
  String get navProfileSettings => 'الملف والإعدادات';

  @override
  String get navAccessibility => 'إمكانية الوصول';

  @override
  String get navModes => 'اختيار الوضع';

  @override
  String get navDevices => 'إدارة الأجهزة';

  @override
  String get navPrivacy => 'الأذونات والخصوصية';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'النظام';

  @override
  String get language => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String plannedFeatureNotice(String feature) {
    return '$feature ميزة مخططة للمراحل القادمة.';
  }

  @override
  String get loginFailed => 'تعذّر تسجيل الدخول.';

  @override
  String get registrationFailed => 'تعذّر إنشاء الحساب.';

  @override
  String get invalidInput => 'بيانات غير صالحة.';

  @override
  String get unknownError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get appControl => 'التحكم بالتطبيقات';

  @override
  String get voiceTitle => 'المساعد الصوتي';

  @override
  String get chatTitle => 'محادثة المساعد';

  @override
  String get scripted => 'ردود معدّة مسبقًا';

  @override
  String get newChat => 'محادثة جديدة';

  @override
  String get chatEmpty => 'اختر اقتراحًا لبدء التجربة.';

  @override
  String get preparing => 'جارٍ تجهيز رد تجريبي…';

  @override
  String get replyFailed =>
      'تعذر الرد التجريبي. أوقف سيناريو الخطأ وأعد الإرسال.';

  @override
  String get mySchedule => 'جدولي';

  @override
  String get schedulePrompt => 'ما مواعيدي اليوم؟';

  @override
  String get voiceSample => 'استخدام عينة صوتية';

  @override
  String get voicePrompt => 'اقرأ تذكيراتي';

  @override
  String get compose => 'أرسل رسالة إلى CURA…';

  @override
  String get sendMessage => 'إرسال الرسالة';

  @override
  String get simulateFailure => 'محاكاة خدمة غير متاحة';

  @override
  String get adhdMode => 'تشتت الانتباه';

  @override
  String get currentTask => 'المهمة الحالية';

  @override
  String get taskPlanner => 'مخطط المهام';

  @override
  String get brainDump => 'تدوين الأفكار';

  @override
  String get oneThing => 'شيء واحد في كل مرة';

  @override
  String get caughtUp => 'أنهيت جميع المهام';

  @override
  String get smallStep => 'ابدأ بخطوة صغيرة واحدة. لا داعي للعجلة.';

  @override
  String get startTask => 'ابدأ المهمة';

  @override
  String get pauseTask => 'أوقف المهمة مؤقتًا';

  @override
  String get completeTask => 'أكمل المهمة';

  @override
  String get tasksCompleted => 'مهام مكتملة';

  @override
  String get taskItems => 'العناصر المجدولة';

  @override
  String get taskAdd => 'إضافة';

  @override
  String get taskEmpty => 'لا توجد عناصر مجدولة هنا بعد.';

  @override
  String get taskMin => 'دقيقة';

  @override
  String get taskHighPriority => 'أولوية عالية';

  @override
  String get taskScheduled => 'مجدول';

  @override
  String get taskCompleted => 'مكتمل';

  @override
  String get taskUndo => 'تراجع';

  @override
  String get taskComplete => 'إكمال';

  @override
  String get taskEdit => 'تعديل';

  @override
  String get taskDetails => 'تعديل التفاصيل';

  @override
  String get taskName => 'الاسم';

  @override
  String get taskNameError => 'أدخل اسمًا.';

  @override
  String get taskCategory => 'الفئة';

  @override
  String get taskPersonal => 'شخصي';

  @override
  String get taskMedication => 'دواء';

  @override
  String get taskWellness => 'عافية';

  @override
  String get taskPriority => 'الأولوية';

  @override
  String get taskStandard => 'عادية';

  @override
  String get taskHigh => 'عالية';

  @override
  String get taskMinutes => 'الدقائق المقدرة';

  @override
  String get taskMinutesError => 'أدخل عددًا صحيحًا من ١ إلى ٢٤٠.';

  @override
  String get taskSteps => 'خطوات صغيرة';

  @override
  String get taskBreakdown => 'استخدم تقسيمًا تجريبيًا';

  @override
  String get taskSample => '١. جهّز ما تحتاج إليه\n٢. نفّذ أصغر خطوة مفيدة\n٣. راجع وأنهِ المهمة';

  @override
  String get taskSave => 'حفظ';

  @override
  String get taskDelete => 'حذف';

  @override
  String get thoughtPrompt => 'ما الذي تفكر فيه؟';

  @override
  String get thoughtSample => 'خطط لظهيرة هادئة';

  @override
  String get thoughtCapture => 'احفظ الفكرة';

  @override
  String get thoughtError => 'أدخل فكرة.';

  @override
  String get thoughtConvert => 'تحويل إلى مهمة';

  @override
  String get adhdLoading => 'جارٍ تحميل المهام والأفكار…';

  @override
  String get adhdLoadError => 'تعذّر تحميل المهام والأفكار.';

  @override
  String get adhdSaveError => 'تعذّر حفظ التغييرات. حاول مرة أخرى.';

  @override
  String get adhdRetry => 'إعادة المحاولة';

  @override
  String get adhdTemporary => 'التخزين الآمن غير متاح. التغييرات مؤقتة.';

  @override
  String demoReply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رد تجريبي: لديك $count تذكير مفتوح اليوم.',
      many: 'رد تجريبي: لديك $count تذكيرًا مفتوحًا اليوم.',
      few: 'رد تجريبي: لديك $count تذكيرات مفتوحة اليوم.',
      two: 'رد تجريبي: لديك تذكيران مفتوحان اليوم.',
      one: 'رد تجريبي: لديك تذكير واحد مفتوح اليوم.',
      zero: 'رد تجريبي: لا توجد تذكيرات مفتوحة اليوم.',
    );
    return '$_temp0 راجع لوحة المعلومات للتفاصيل.';
  }

  @override
  String get focusTitle => 'مستويات التركيز';

  @override
  String get moodTitle => 'تسجيل المزاج';

  @override
  String get progressTitle => 'التقدم اليومي';

  @override
  String get timerTitle => 'مؤقت التركيز';

  @override
  String get timerFocus => 'تركيز';

  @override
  String get timerShort => 'استراحة قصيرة';

  @override
  String get timerLong => 'استراحة طويلة';

  @override
  String get timerStart => 'بدء';

  @override
  String get timerPause => 'إيقاف مؤقت';

  @override
  String get timerResume => 'متابعة';

  @override
  String get timerReset => 'إعادة ضبط';

  @override
  String get timerMinutes => 'دقائق التركيز';

  @override
  String get timerRemaining => 'الوقت المتبقي';

  @override
  String get timerFinished => 'انتهت الفترة';

  @override
  String get timerPaused => 'متوقف مؤقتًا';

  @override
  String get timerRunning => 'قيد التشغيل';

  @override
  String get timerReady => 'جاهز';

  @override
  String get timerAmbient => 'الصوت المحيطي غير متاح';

  @override
  String get sessionTotal => 'جلسات تركيز مكتملة';

  @override
  String get progressPeriod => 'كل الفترات · يشمل جميع المهام المحفوظة وجلسات التركيز المكتملة';

  @override
  String get progressTasks => 'مهام مكتملة';

  @override
  String get progressRest => 'الخطوات الصغيرة مهمة. خذ استراحة إذا احتجت إليها.';

  @override
  String get checkFocus => 'ما مدى شعورك بالتركيز؟';

  @override
  String get checkMood => 'كيف تشعر؟';

  @override
  String get checkReflection => 'للتأمل الشخصي فقط، وليس مقياسًا سريريًا.';

  @override
  String get checkNotes => 'ملاحظات اختيارية';

  @override
  String get checkSave => 'احفظ التسجيل';

  @override
  String get checkSaved => 'تم حفظ التسجيل';

  @override
  String get checkRecent => 'التسجيلات الأخيرة';

  @override
  String get checkEmpty => 'لا توجد تسجيلات بعد.';

  @override
  String get checkRequired => 'اختر أحد الخيارات للحفظ.';

  @override
  String get checkLight => 'خفيف';

  @override
  String get checkSteady => 'مستقر';

  @override
  String get checkDeep => 'عميق';

  @override
  String get checkStruggling => 'أواجه صعوبة';

  @override
  String get checkLow => 'محبط';

  @override
  String get checkOkay => 'لا بأس';

  @override
  String get checkGood => 'بخير';

  @override
  String get checkGreat => 'ممتاز';

  @override
  String get timerError => 'تعذّر تحميل المؤقت أو حفظه. أعد المحاولة لاستعادة المؤقت المحفوظ.';

  @override
  String get checkError => 'تعذّر تحميل التسجيلات أو حفظها. حاول مرة أخرى.';
}
