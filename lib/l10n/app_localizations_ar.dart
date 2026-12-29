// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get home => 'الرئيسية';

  @override
  String get library => 'المكتبة';

  @override
  String get stats => 'الإحصاءات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get importContent => 'استيراد المحتوى';

  @override
  String get startOver => 'البدء من جديد';

  @override
  String get pickQecsvFile => 'اختيار ملف الحزمة';

  @override
  String get parsingAndValidating => 'جارٍ التحليل والتحقق...';

  @override
  String get cancel => 'إلغاء';

  @override
  String get updatePack => 'تحديث الحزمة';

  @override
  String updateAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال جديد',
      many: '$count سؤالًا جديدًا',
      few: '$count أسئلة جديدة',
      two: 'سؤالان جديدان',
      one: 'سؤال جديد واحد',
      zero: 'لا أسئلة جديدة',
    );
    return '$_temp0';
  }

  @override
  String updateChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال معدَّل',
      many: '$count سؤالًا معدَّلًا',
      few: '$count أسئلة معدَّلة',
      two: 'سؤالان معدَّلان',
      one: 'سؤال معدَّل واحد',
      zero: 'لا أسئلة معدَّلة',
    );
    return '$_temp0';
  }

  @override
  String updateRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال محذوف',
      many: '$count سؤالًا محذوفًا',
      few: '$count أسئلة محذوفة',
      two: 'سؤالان محذوفان',
      one: 'سؤال محذوف واحد',
      zero: 'لا أسئلة محذوفة',
    );
    return '$_temp0';
  }

  @override
  String get updateNoChanges => 'الأسئلة مطابقة لأسئلة الحزمة المثبَّتة.';

  @override
  String get updateKeepsProgress =>
      'سيبقى تقدّمك وملاحظاتك ونجومك والأسئلة التي عدّلتها كما هي. تُخفى الأسئلة المحذوفة، وتعود مع تقدّمها إذا تضمّنها إصدار لاحق.';

  @override
  String get updateFileIsOlder => 'هذا الملف أقدم من الحزمة المثبَّتة.';

  @override
  String get perfectNoErrorsOrWarnings => 'ممتاز! لا توجد أخطاء أو تحذيرات.';

  @override
  String get import => 'استيراد';

  @override
  String get writingToDatabase => 'جارٍ الكتابة إلى قاعدة البيانات...';

  @override
  String get goToLibrary => 'الانتقال إلى المكتبة';

  @override
  String get confirm => 'تأكيد';

  @override
  String get next => 'التالي';

  @override
  String get includeNewQuestions => 'تضمين الأسئلة الجديدة';

  @override
  String get startPractice => 'بدء التدريب';

  @override
  String get customPractice => 'تدريب مخصص';

  @override
  String get deletePack => 'حذف الحزمة؟';

  @override
  String get delete => 'حذف';

  @override
  String get clear => 'مسح';

  @override
  String get applyFilters => 'تطبيق الفلاتر';

  @override
  String get noActivePacks => 'لا توجد حزم نشطة.';

  @override
  String get openSourceLicenses => 'تراخيص المصدر المفتوح';

  @override
  String get leaveSession => 'الخروج من الجلسة؟';

  @override
  String get progressOnAnsweredQuestionsIsSaved =>
      'يتم حفظ التقدم في الأسئلة المجاب عليها.';

  @override
  String get keepLearning => 'استمر في التعلم';

  @override
  String get leave => 'خروج';

  @override
  String get allCaughtUp => 'أنجزت كل شيء!';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get errorNoQuestionFound => 'خطأ: لم يتم العثور على سؤال.';

  @override
  String get tryTheSamplePack => 'جرّب الحزمة التجريبية';

  @override
  String get practiceWeak => 'تدريب نقاط الضعف';

  @override
  String get sessionComplete => 'اكتملت الجلسة';

  @override
  String get noQuestionsFound => 'لم يتم العثور على أسئلة';

  @override
  String get noQuestionsMatchTheFilters => 'لا توجد أسئلة تطابق الفلاتر';

  @override
  String get dailyGoal => 'الهدف اليومي';

  @override
  String get setDailyGoal => 'تحديد الهدف اليومي';

  @override
  String get gentleLearningSteps => 'خطوات تعلم لطيفة';

  @override
  String get fewerRepetitionsBeforeGraduation => 'تكرارات أقل قبل التخرج';

  @override
  String get dailyReminders => 'التذكيرات اليومية';

  @override
  String get remindersWhenReviewsAreDue => 'تذكيرات عند حلول وقت المراجعة';

  @override
  String get notificationPermissionDenied => 'تم رفض إذن الإشعارات';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get streakAtRisk => 'السلسلة في خطر';

  @override
  String get remindersOnTime => 'تذكيرات في موعدها';

  @override
  String get remindersOnTimeAllowed => 'تصل التذكيرات في الدقيقة التي حددتها';

  @override
  String get remindersOnTimeHint =>
      'قد يرسل Android التذكيرات متأخرة حتى ساعة. اضغط للسماح لتطبيق QeEdu بإرسالها في موعدها.';

  @override
  String get alertWhenYouMightLoseYourStreak => 'تنبيه عند خطر فقدان سلسلتك';

  @override
  String get weeklySummary => 'الملخص الأسبوعي';

  @override
  String get progressReportEverySunday => 'تقرير التقدم كل يوم أحد';

  @override
  String get themeMode => 'المظهر';

  @override
  String get system => 'النظام';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get reduceMotion => 'تقليل الحركة';

  @override
  String get createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get saveYourProgressAndSettingsToAQebackupFile =>
      'احفظ تقدمك وإعداداتك في ملف بامتداد qebackup';

  @override
  String get saveBackupToPhone => 'حفظ على هذا الهاتف';

  @override
  String get shareBackup => 'مشاركة';

  @override
  String get shareBackupDescription => 'إرسال النسخة الاحتياطية عبر تطبيق آخر';

  @override
  String get backupShared => 'تم تسليم النسخة الاحتياطية';

  @override
  String backupSavedIn(String folder) {
    return 'تم حفظ النسخة الاحتياطية في $folder';
  }

  @override
  String get restoreBackup => 'استعادة النسخة الاحتياطية';

  @override
  String get restoreProgressFromAQebackupFileRequiresRestart =>
      'استعادة التقدم من ملف بامتداد qebackup (يتطلب إعادة التشغيل)';

  @override
  String get restoreBackup2 => 'استعادة من نسخة احتياطية';

  @override
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed =>
      'سيؤدي هذا إلى استبدال تقدمك وإعداداتك بشكل دائم. ستتم إعادة تشغيل التطبيق بعد الاستعادة. المتابعة؟';

  @override
  String get restore => 'استعادة';

  @override
  String get restoreSuccessful => 'تمت الاستعادة بنجاح';

  @override
  String get pleaseRestartTheAppToApplyTheRestoredData =>
      'يرجى إعادة تشغيل التطبيق لتطبيق البيانات المستعادة';

  @override
  String get restartApp => 'إعادة تشغيل التطبيق';

  @override
  String get about => 'حول التطبيق';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get noActivityDataYet => 'لا توجد بيانات نشاط بعد';

  @override
  String get noForecastData => 'لا توجد بيانات توقعات';

  @override
  String get generatePackWithAi => 'إنشاء حزمة بالذكاء الاصطناعي';

  @override
  String get promptCopiedToClipboard => 'تم نسخ الموجّه إلى الحافظة';

  @override
  String get copyPrompt => 'نسخ الموجّه';

  @override
  String get createYourOwnStudyPacks => 'أنشئ حزم الدراسة الخاصة بك';

  @override
  String get aiPromptStepCopy => 'انسخ الموجّه باستخدام الزر أدناه.';

  @override
  String get aiPromptStepPaste =>
      'الصقه في نموذج الذكاء الاصطناعي المفضل لديك (ChatGPT أو Claude أو Gemini) مع فصل الكتاب أو نص الدراسة.';

  @override
  String get aiPromptStepSave => 'احفظ مخرجات الذكاء الاصطناعي كملف ‎.csv.';

  @override
  String get aiPromptStepImport => 'استورد الملف إلى المكتبة.';

  @override
  String get canonicalPrompt => 'الموجّه المعياري';

  @override
  String get newCollection => 'مجموعة جديدة';

  @override
  String get certifications => 'الشهادات';

  @override
  String get packs => 'الحزم';

  @override
  String get collections => 'المجموعات';

  @override
  String get searchPacks => 'البحث في الحزم';

  @override
  String get noPacksInstalled => 'لا توجد حزم مثبتة';

  @override
  String get noPacksInstalledHint => 'اضغط الزر أدناه لاستيراد حزمة CSV.';

  @override
  String get noPacksMatchYourSearch => 'لا توجد حزم تطابق بحثك.';

  @override
  String errorWithDetails(String error) {
    return 'خطأ: $error';
  }

  @override
  String get uncategorized => 'غير مصنّف';

  @override
  String get renamePack => 'إعادة تسمية الحزمة';

  @override
  String get packTitle => 'عنوان الحزمة';

  @override
  String get save => 'حفظ';

  @override
  String get practiceAll => 'تدرّب على الكل';

  @override
  String get browseQuestions => 'تصفح الأسئلة';

  @override
  String get myNotes => 'ملاحظاتي';

  @override
  String get chapters => 'الفصول';

  @override
  String get noChaptersFound => 'لم يتم العثور على فصول.';

  @override
  String chapterStatsLine(int count, String mastery, int weak) {
    return '$count سؤال • ‏$mastery% متقن • ‏$weak ضعيف';
  }

  @override
  String errorLoadingChapters(String error) {
    return 'خطأ في تحميل الفصول: $error';
  }

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String deletePackConfirmation(String title) {
    return 'هل أنت متأكد من حذف \"$title\"؟ سيؤدي ذلك إلى إزالة جميع الأسئلة والتقدّم المرتبط بها.';
  }

  @override
  String get chapterDetail => 'تفاصيل الفصل';

  @override
  String get chapterNotFound => 'الفصل غير موجود';

  @override
  String get packNotFound => 'الحزمة غير موجودة';

  @override
  String get packNotFoundHint => 'ربما تم حذفها.';

  @override
  String get chapterIntro => 'مقدمة الفصل';

  @override
  String get summary => 'الملخص';

  @override
  String get keyPoints => 'النقاط الرئيسية';

  @override
  String get whyEssential => 'لماذا هو ضروري';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get totalQuestions => 'إجمالي الأسئلة';

  @override
  String get dueForReview => 'مستحقة للمراجعة';

  @override
  String get weak => 'ضعيفة';

  @override
  String get mastered => 'متقنة';

  @override
  String get notAvailable => 'غير متاح';

  @override
  String get accuracy => 'الدقة';

  @override
  String get practiceThisChapter => 'تدرّب على هذا الفصل';

  @override
  String get practiceWeakInThisChapter =>
      'تدرّب على الأسئلة الضعيفة في هذا الفصل';

  @override
  String get questions => 'الأسئلة';

  @override
  String get filterQuestions => 'تصفية الأسئلة';

  @override
  String get topic => 'الموضوع';

  @override
  String chapterAndQuestion(int chapter, int question) {
    return 'الفصل $chapter، السؤال $question';
  }

  @override
  String get questionTypeSingle => 'إجابة واحدة';

  @override
  String get questionTypeMulti => 'عدة إجابات';

  @override
  String get questionTypeTrueFalse => 'صح أو خطأ';

  @override
  String get questionType => 'نوع السؤال';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String packQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
      zero: 'لا أسئلة',
    );
    return '$_temp0';
  }

  @override
  String importedOn(String date) {
    return 'تاريخ الاستيراد: $date';
  }

  @override
  String questionPreviewTitle(String uid) {
    return 'معاينة: $uid';
  }

  @override
  String get starred => 'المميّزة بنجمة';

  @override
  String get removeFromStarred => 'إزالة من المميّزة بنجمة';

  @override
  String get addToStarred => 'إضافة إلى المميّزة بنجمة';

  @override
  String get explanation => 'الشرح';

  @override
  String get emptyCollection => 'مجموعة فارغة';

  @override
  String get emptyOwnCollectionHint =>
      'افتح سؤالًا في «تصفّح الأسئلة» واضغط على أيقونة الإشارة المرجعية لإضافته هنا.';

  @override
  String get addToCollection => 'إضافة إلى مجموعة';

  @override
  String get emptyCollectionHint =>
      'ميّز سؤالًا بنجمة من «تصفح الأسئلة» لإضافته هنا.';

  @override
  String get practice => 'تدرّب';

  @override
  String get noCollectionsYet => 'لا توجد مجموعات بعد';

  @override
  String get noCollectionsYetHint =>
      'اضغط على أيقونة النجمة في أي سؤال لإضافته إلى المميّزة بنجمة، أو أنشئ مجموعة جديدة أدناه.';

  @override
  String collectionQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
      zero: 'لا أسئلة',
    );
    return '$_temp0';
  }

  @override
  String get collectionName => 'اسم المجموعة';

  @override
  String get create => 'إنشاء';

  @override
  String get manageCollection => 'إعادة التسمية أو الحذف';

  @override
  String get renameCollection => 'إعادة تسمية المجموعة';

  @override
  String get noCertificationsYet => 'لا توجد شهادات بعد';

  @override
  String get noCertificationsYetHint =>
      'حدّد موعد الاختبار واربط الحزم به لتعرض المكتبة والصفحة الرئيسية تقدّمك.';

  @override
  String get certificationNoExamDate => 'لم يُحدَّد موعد الاختبار';

  @override
  String certificationDaysToExam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم على الاختبار',
      many: '$count يومًا على الاختبار',
      few: '$count أيام على الاختبار',
      two: 'يومان على الاختبار',
      one: 'يوم واحد على الاختبار',
      zero: 'الاختبار اليوم',
    );
    return '$_temp0';
  }

  @override
  String get certificationExamPassed => 'انقضى موعد الاختبار';

  @override
  String get newCertification => 'شهادة جديدة';

  @override
  String get name => 'الاسم';

  @override
  String get noExamDate => 'لا يوجد موعد اختبار';

  @override
  String examOnDate(String date) {
    return 'الاختبار: $date';
  }

  @override
  String get certificationExamToday => 'الاختبار اليوم';

  @override
  String get removeExamDate => 'إزالة موعد الاختبار';

  @override
  String get linkedPacks => 'الحزم المرتبطة';

  @override
  String get searchQuestionsHint => 'ابحث في الأسئلة...';

  @override
  String get searchLibrary => 'البحث في المكتبة';

  @override
  String get searchLibraryHint => 'اكتب استعلامًا للبحث في جميع الأسئلة.';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noResultsHint => 'جرّب تعديل استعلام البحث.';

  @override
  String failedToReadFile(String error) {
    return 'تعذّرت قراءة الملف: $error';
  }

  @override
  String failedToLoadSample(String error) {
    return 'تعذّر تحميل النموذج: $error';
  }

  @override
  String importFailed(String error) {
    return 'فشل الاستيراد: $error';
  }

  @override
  String get pasteCsvText => 'لصق نص CSV';

  @override
  String get pasteQecsvDataHint => 'الصق بيانات QE-CSV هنا...';

  @override
  String get parseText => 'تحليل النص';

  @override
  String get packAlreadyExists => 'الحزمة موجودة بالفعل';

  @override
  String existingVersion(String version) {
    return 'الإصدار الحالي: $version';
  }

  @override
  String importVersion(String version) {
    return 'إصدار الاستيراد: $version';
  }

  @override
  String get validationReport => 'تقرير التحقق';

  @override
  String foundQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count سؤال.',
      many: 'تم العثور على $count سؤالًا.',
      few: 'تم العثور على $count أسئلة.',
      two: 'تم العثور على سؤالين.',
      one: 'تم العثور على سؤال واحد.',
      zero: 'لم يُعثر على أسئلة.',
    );
    return '$_temp0';
  }

  @override
  String get importSuccessful => 'تم الاستيراد بنجاح!';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get noExplanationProvided => 'لا يوجد شرح.';

  @override
  String referenceLabel(String reference) {
    return 'المرجع: $reference';
  }

  @override
  String get noScheduledReviews => 'لا توجد مراجعات مجدولة';

  @override
  String get allScheduledReviewsDone => 'لقد أكملت جميع مراجعات SRS المجدولة.';

  @override
  String get startExtraPractice => 'بدء تدريب إضافي';

  @override
  String sessionLearnedOfTotal(int learned, int total) {
    return '$learned / $total';
  }

  @override
  String sessionToRepeat(int count) {
    return '$count للتكرار';
  }

  @override
  String get optionCorrectAnswer => 'الإجابة الصحيحة';

  @override
  String get optionYourAnswer => 'إجابتك';

  @override
  String get optionYourAnswerCorrect => 'إجابتك · صحيحة';

  @override
  String get goodMorning => 'صباح الخير';

  @override
  String get goodAfternoon => 'مساء الخير';

  @override
  String get goodEvening => 'مساء الخير';

  @override
  String get couldNotLoadYourProgress => 'تعذّر تحميل تقدّمك';

  @override
  String get couldNotLoadYourProfile => 'تعذّر تحميل ملفك الشخصي';

  @override
  String get yourDataIsSafeTryAgain => 'بياناتك آمنة. حاول مرة أخرى.';

  @override
  String get answerNotSaved =>
      'تعذّر حفظ إجابتك. تحقّق من المساحة الخالية في هاتفك.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noPacksYet => 'لا توجد حزم بعد';

  @override
  String get importYourFirstPackHint => 'استورد أول حزمة بطاقات لتبدأ التعلّم.';

  @override
  String get importPack => 'استيراد حزمة';

  @override
  String get examCountdownToday => 'اليوم';

  @override
  String examCountdownDays(int count) {
    return '$count ي';
  }

  @override
  String get streakSaved => 'تم إنقاذ السلسلة!';

  @override
  String get streakFreezeUsedYesterday => 'تم استخدام تجميد السلسلة أمس.';

  @override
  String get activeSession => 'جلسة نشطة';

  @override
  String get youHaveASessionInProgress => 'لديك جلسة قيد التقدّم.';

  @override
  String get continueAction => 'متابعة';

  @override
  String weakQuestionsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال ضعيف يحتاج إلى مراجعة',
      many: '$count سؤالًا ضعيفًا يحتاج إلى مراجعة',
      few: '$count أسئلة ضعيفة تحتاج إلى مراجعة',
      two: 'سؤالان ضعيفان يحتاجان إلى مراجعة',
      one: 'سؤال ضعيف واحد يحتاج إلى مراجعة',
      zero: 'لا توجد أسئلة ضعيفة',
    );
    return '$_temp0';
  }

  @override
  String get achievements => 'الإنجازات';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get trophyRoom => 'قاعة الجوائز';

  @override
  String get seeYourLearningMilestones => 'اطّلع على محطات تعلّمك';

  @override
  String get continueLearning => 'متابعة التعلّم';

  @override
  String get continueSession => 'متابعة الجلسة';

  @override
  String get startDailySession => 'بدء الجلسة اليومية';

  @override
  String get goalCompletePracticeMore =>
      'تم تحقيق الهدف — هل تريد المزيد من التدريب؟';

  @override
  String get allCaughtUpShort => 'لا شيء مستحق';

  @override
  String reviewsProgress(int done, int goal) {
    return '$done / $goal مراجعة';
  }

  @override
  String xpEarnedToday(int xp) {
    return '‎+$xp XP اليوم';
  }

  @override
  String get dueNow => 'مستحق الآن';

  @override
  String get newLabel => 'جديدة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get accountAndProgression => 'الحساب والتقدّم';

  @override
  String reviewsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة/يوم',
      many: '$count مراجعة/يوم',
      few: '$count مراجعات/يوم',
      two: 'مراجعتان/يوم',
      one: 'مراجعة واحدة/يوم',
      zero: 'لا مراجعات/يوم',
    );
    return '$_temp0';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: 'لا مراجعات',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'التعلّم';

  @override
  String get newQuestionsPerDay => 'أسئلة جديدة يوميًا';

  @override
  String perDayValue(int count) {
    return '$count/يوم';
  }

  @override
  String get sessionSize => 'حجم الجلسة';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
      zero: 'لا أسئلة',
    );
    return '$_temp0';
  }

  @override
  String get hesitationThreshold => 'حدّ التردّد';

  @override
  String secondsValue(int count) {
    return '$count ث';
  }

  @override
  String get fastAnswerThreshold => 'حدّ الإجابة السريعة';

  @override
  String get maximumInterval => 'الفاصل الأقصى';

  @override
  String get noLimit => 'بلا حد';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get weakQuestionInjection => 'إدراج الأسئلة الضعيفة';

  @override
  String percentValue(int count) {
    return '$count٪';
  }

  @override
  String get notifications => 'الإشعارات';

  @override
  String get appearance => 'المظهر';

  @override
  String get systemAndData => 'النظام والبيانات';

  @override
  String backupFailed(String error) {
    return 'فشل النسخ الاحتياطي: $error';
  }

  @override
  String get undo => 'تراجع';

  @override
  String get undoUpdate => 'التراجع عن التحديث';

  @override
  String get restoring => 'جارٍ الاستعادة…';

  @override
  String get undoing => 'جارٍ التراجع…';

  @override
  String packDeleted(String title) {
    return 'تم حذف \"$title\"';
  }

  @override
  String get deletingPack => 'جارٍ حذف الحزمة…';

  @override
  String get safetyCopies => 'نسخ الأمان';

  @override
  String get safetyCopiesDescription =>
      'تُنشأ تلقائيًا قبل تحديث حزمة أو حذفها وقبل الاستعادة. يُحتفظ بآخر 3 نسخ.';

  @override
  String get noSafetyCopies => 'لا توجد نسخ أمان بعد';

  @override
  String restoreFailed(String error) {
    return 'فشلت الاستعادة: $error';
  }

  @override
  String get autoBackup => 'النسخ الاحتياطي التلقائي';

  @override
  String get autoBackupDescription =>
      'نسخ احتياطي تلقائي مرة يوميًا عند إغلاق التطبيق';

  @override
  String get backupFolder => 'مجلد النسخ الاحتياطية';

  @override
  String get appStorageDefault => 'تخزين التطبيق (افتراضي)';

  @override
  String get chooseAutoBackupFolder => 'اختر مجلد النسخ الاحتياطي التلقائي';

  @override
  String get cannotWriteToFolder =>
      'لا يمكن للتطبيق الكتابة في هذا المجلد. سيتم الإبقاء على المجلد الحالي.';

  @override
  String get keepLast => 'الاحتفاظ بآخر';

  @override
  String backupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نسخة',
      many: '$count نسخة',
      few: '$count نسخ',
      two: 'نسختان',
      one: 'نسخة واحدة',
      zero: 'لا نسخ',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromAutoBackupFolder =>
      'الاستعادة من مجلد النسخ الاحتياطي التلقائي';

  @override
  String get autoBackupNoBackupYet =>
      'يتم النسخ مرة يوميًا عند إغلاق التطبيق. لا توجد نسخة بعد.';

  @override
  String autoBackupLastFailed(String date) {
    return 'فشل آخر نسخ احتياطي تلقائي في $date. ستتم إعادة المحاولة عند إغلاق التطبيق في المرة القادمة.';
  }

  @override
  String lastBackupOn(String date) {
    return 'آخر نسخة احتياطية: $date';
  }

  @override
  String get noBackupsFoundInFolder =>
      'لم يتم العثور على نسخ احتياطية في المجلد';

  @override
  String get restoreABackup => 'استعادة نسخة احتياطية';

  @override
  String fileSizeKb(String size) {
    return '$size ك.ب';
  }

  @override
  String get aboutQeEdu => 'حول QE Edu';

  @override
  String versionWithBuild(String version, String build) {
    return 'الإصدار $version ($build)';
  }

  @override
  String get aboutAppDescription =>
      'تطبيق للتحضير لشهادات الهندسة يعتمد على التكرار المتباعد.';

  @override
  String get myProfile => 'ملفي الشخصي';

  @override
  String levelN(int level) {
    return 'المستوى $level';
  }

  @override
  String lifetimeXpValue(int xp) {
    return '$xp XP إجمالًا';
  }

  @override
  String get lifetimeStats => 'الإحصاءات الإجمالية';

  @override
  String get reviews => 'المراجعات';

  @override
  String get bestStreak => 'أفضل سلسلة';

  @override
  String get activePacks => 'الحزم النشطة';

  @override
  String get appFailedToStart => 'تعذّر تشغيل qeEdu';

  @override
  String get errorDetailsCopied => 'تم نسخ تفاصيل الخطأ إلى الحافظة';

  @override
  String get copyDetails => 'نسخ التفاصيل';

  @override
  String get achievementUnlocked => 'تم فتح إنجاز!';

  @override
  String get awesome => 'رائع';

  @override
  String get keepPlayingToDiscoverAchievement =>
      'واصل التعلّم لاكتشاف هذا الإنجاز.';

  @override
  String get questionNote => 'ملاحظة السؤال';

  @override
  String get addYourPersonalNoteHint => 'أضف ملاحظتك الشخصية هنا...';

  @override
  String get saveNote => 'حفظ الملاحظة';

  @override
  String get noNotesYet => 'لا توجد ملاحظات بعد';

  @override
  String get noNotesYetHint =>
      'افتح سؤالًا في «تصفّح الأسئلة» واضغط على أيقونة الملاحظة لإضافة ملاحظتك الأولى.';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get hideExplanation => 'إخفاء الشرح';

  @override
  String get showExplanation => 'عرض الشرح';

  @override
  String get sessionSummary => 'ملخص الجلسة';

  @override
  String get couldNotLoadStatistics => 'تعذّر تحميل الإحصائيات';

  @override
  String get reviewsToday => 'مراجعات اليوم';

  @override
  String get accuracy7d => 'الدقة (7 أيام)';

  @override
  String get currentStreak => 'السلسلة الحالية';

  @override
  String get studyTime7d => 'وقت الدراسة (7 أيام)';

  @override
  String get lifetimeXp => 'إجمالي XP';

  @override
  String get activity14Days => 'النشاط (14 يومًا)';

  @override
  String get dueForecast14Days => 'توقعات المراجعات المستحقة (14 يومًا)';

  @override
  String get deepDives => 'تحليلات مفصّلة';

  @override
  String get retention => 'الاحتفاظ';

  @override
  String get matureVsYoungRetentionRates =>
      'معدلات الاحتفاظ: البطاقات الناضجة مقابل الحديثة';

  @override
  String get topics => 'المواضيع';

  @override
  String get accuracyBreakdownByTopic => 'الدقة حسب الموضوع';

  @override
  String get learningVelocity => 'سرعة التعلّم';

  @override
  String get newCardsAndMasteryRate => 'البطاقات الجديدة ومعدل الإتقان';

  @override
  String get heatmap => 'خريطة النشاط';

  @override
  String get activityOverTheLast26Weeks => 'النشاط خلال آخر 26 أسبوعًا';

  @override
  String get sessions => 'الجلسات';

  @override
  String get historyOfCompletedSessions => 'سجل الجلسات المكتملة';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes د';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get matureRetentionInterval => 'الاحتفاظ الناضج (الفاصل ≥ 7 أيام)';

  @override
  String get youngRetentionInterval => 'الاحتفاظ الحديث (الفاصل < 7 أيام)';

  @override
  String get insufficientData => 'بيانات غير كافية';

  @override
  String get comparison => 'المقارنة';

  @override
  String get mature => 'ناضجة';

  @override
  String get young => 'حديثة';

  @override
  String get topicAccuracy => 'دقة المواضيع';

  @override
  String get needAtLeast5ReviewsPerTopic =>
      'يلزم 5 مراجعات على الأقل لكل موضوع لعرض الدقة.';

  @override
  String get newCardsPerDay30Days => 'البطاقات الجديدة يوميًا (30 يومًا)';

  @override
  String get masteredPerWeek => 'المتقنة أسبوعيًا';

  @override
  String newCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جديدة',
      many: '$count جديدة',
      few: '$count جديدة',
      two: '2 جديدتان',
      one: '1 جديدة',
      zero: 'لا جديد',
    );
    return '$_temp0';
  }

  @override
  String masteredCount(int count) {
    return 'تم إتقان $count';
  }

  @override
  String get activityHeatmap => 'خريطة النشاط الحرارية';

  @override
  String get last26Weeks => 'آخر 26 أسبوعًا';

  @override
  String get weekdayMonShort => 'إثن';

  @override
  String get weekdayWedShort => 'أرب';

  @override
  String get weekdayFriShort => 'جمع';

  @override
  String get heatmapLess => 'أقل';

  @override
  String get heatmapMore => 'أكثر';

  @override
  String reviewsOnDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: 'لا مراجعات',
    );
    return '$date: $_temp0';
  }

  @override
  String get today => 'اليوم';

  @override
  String inDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '‎+$count يوم',
      many: '‎+$count يومًا',
      few: '‎+$count أيام',
      two: '‎+2 يومان',
      one: '‎+1 يوم',
      zero: '‎+0 يوم',
    );
    return '$_temp0';
  }

  @override
  String dueCount(int count) {
    return 'مستحق: $count';
  }

  @override
  String get sessionsHistory => 'سجل الجلسات';

  @override
  String get noSessionsYet => 'لا توجد جلسات بعد';

  @override
  String get completedStudySessionsWillAppearHere =>
      'ستظهر جلسات الدراسة المكتملة هنا.';

  @override
  String xpGainedBadge(int xp) {
    return '‎+$xp XP';
  }

  @override
  String get correct => 'صحيحة';

  @override
  String get wrong => 'خاطئة';

  @override
  String correctOutOfTotal(int correct, int total) {
    return '$correct / $total صحيحة';
  }

  @override
  String get xpEarned => 'XP المكتسبة';

  @override
  String streakMultiplier(String multiplier) {
    return 'مضاعف السلسلة x$multiplier';
  }

  @override
  String levelUpNowLevel(int level) {
    return 'ارتقيت مستوى! أنت الآن في المستوى $level';
  }

  @override
  String get reviewQuestionsAndAnswers => 'مراجعة الأسئلة والإجابات';

  @override
  String filterAllCount(int count) {
    return 'الكل ($count)';
  }

  @override
  String filterIncorrectCount(int count) {
    return 'خاطئة ($count)';
  }

  @override
  String filterCorrectCount(int count) {
    return 'صحيحة ($count)';
  }

  @override
  String get yourAnswer => 'إجابتك';

  @override
  String get correctAnswer => 'الإجابة الصحيحة';

  @override
  String get weakPractice => 'تدريب على نقاط الضعف';

  @override
  String get allWeakQuestions => 'جميع الأسئلة الضعيفة';

  @override
  String get selectedPackTopic => 'الحزمة/الموضوع المحدد';

  @override
  String sessionScope(String scope) {
    return 'النطاق: $scope';
  }

  @override
  String get singleRunNoRepeats => 'جولة واحدة (بدون تكرار)';

  @override
  String get singleRunNoRepeatsDescription =>
      'طرح كل سؤال مرة واحدة دون إعادة جدولته في SRS';

  @override
  String get sessionModeDaily => 'المراجعة اليومية';

  @override
  String get sessionModeWeak => 'التركيز على نقاط الضعف';

  @override
  String get sessionModeNew => 'بطاقات جديدة';

  @override
  String get sessionModeChapter => 'فصل';

  @override
  String get sessionModeCollection => 'مجموعة';

  @override
  String durationSecondsShort(int seconds) {
    return '$seconds ث';
  }

  @override
  String durationMinutesSecondsShort(int minutes, int seconds) {
    return '$minutes د $seconds ث';
  }

  @override
  String get achievementGroupConsistency => 'المواظبة';

  @override
  String get achievementGroupVolume => 'الكمّ';

  @override
  String get achievementGroupMastery => 'الإتقان';

  @override
  String get achievementGroupCollection => 'المجموعة';

  @override
  String get achievementFirstStepsName => 'الخطوات الأولى';

  @override
  String get achievementFirstStepsDescription => 'أكمل جلستك الأولى';

  @override
  String get achievementStreak7Name => 'الأسبوع الأول';

  @override
  String get achievementStreak7Description => 'حقّق سلسلة من 7 أيام';

  @override
  String get achievementStreak30Name => 'شهر كامل';

  @override
  String get achievementStreak30Description => 'حقّق سلسلة من 30 يومًا';

  @override
  String get achievementStreak100Name => 'قائد المئة';

  @override
  String get achievementStreak100Description => 'حقّق سلسلة من 100 يوم';

  @override
  String get achievementGoal50Name => 'المواظب';

  @override
  String get achievementGoal50Description => 'حقّق هدفك اليومي 50 مرة';

  @override
  String get achievementEarlyBirdName => 'الطائر المبكر';

  @override
  String get achievementEarlyBirdDescription => 'أكمل جلسة قبل الساعة 09:00';

  @override
  String get achievementReviews100Name => 'المئة الأولى';

  @override
  String get achievementReviews100Description => 'أكمل 100 مراجعة';

  @override
  String get achievementReviews1000Name => 'المثابر';

  @override
  String get achievementReviews1000Description => 'أكمل 1000 مراجعة';

  @override
  String get achievementReviews10000Name => 'الآلة';

  @override
  String get achievementReviews10000Description => 'أكمل 10000 مراجعة';

  @override
  String get achievementPerfect20Name => 'بلا أخطاء';

  @override
  String get achievementPerfect20Description =>
      'إجابات صحيحة بنسبة 100% في جلسة من 20 سؤالًا أو أكثر';

  @override
  String get achievementXp10000Name => 'جامع نقاط الخبرة';

  @override
  String get achievementXp10000Description => 'اجمع 10000 نقطة خبرة';

  @override
  String get achievementMastered50Name => 'أرض صلبة';

  @override
  String get achievementMastered50Description => 'أتقن 50 سؤالًا';

  @override
  String get achievementMastered500Name => 'الصخرة';

  @override
  String get achievementMastered500Description => 'أتقن 500 سؤال';

  @override
  String get achievementComeback25Name => 'العودة القوية';

  @override
  String get achievementComeback25Description => 'عالج 25 سؤالًا ضعيفًا';

  @override
  String get achievementTopicMasterName => 'سيد الموضوع';

  @override
  String get achievementTopicMasterDescription => 'أتقن موضوعًا واحدًا بالكامل';

  @override
  String get achievementPackCompleteName => 'حزمة مكتملة';

  @override
  String get achievementPackCompleteDescription => 'أتقن حزمة واحدة بالكامل';

  @override
  String get achievementFirstImportName => 'أمين المكتبة';

  @override
  String get achievementFirstImportDescription => 'استورد حزمتك الأولى';

  @override
  String get achievementPacks5Name => 'الجامع';

  @override
  String get achievementPacks5Description => 'امتلك 5 حزم نشطة';

  @override
  String get achievementExplorerName => 'المستكشف';

  @override
  String get achievementExplorerDescription =>
      'استخدم البحث وتصفح الأسئلة والإحصاءات';

  @override
  String get notifReadyToLearnTitle => 'مستعد للتعلّم؟';

  @override
  String notifDueQuestionsBody(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال جاهز',
      many: '$count سؤالًا جاهزًا',
      few: '$count أسئلة جاهزة',
      two: 'سؤالان جاهزان',
      one: 'سؤال واحد جاهز',
      zero: 'لا توجد أسئلة جاهزة',
    );
    return '$_temp0 · ~$minutes دقيقة';
  }

  @override
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال جاهز',
      many: '$count سؤالًا جاهزًا',
      few: '$count أسئلة جاهزة',
      two: 'سؤالان جاهزان',
      one: 'سؤال واحد جاهز',
      zero: 'لا توجد أسئلة جاهزة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weakCount,
      locale: localeName,
      other: 'منها $weakCount سؤال ضعيف',
      many: 'منها $weakCount سؤالًا ضعيفًا',
      few: 'منها $weakCount أسئلة ضعيفة',
      two: 'منها سؤالان ضعيفان',
      one: 'منها سؤال ضعيف واحد',
      zero: 'لا أسئلة ضعيفة بينها',
    );
    return '$_temp0 · ~$minutes دقيقة ($_temp1)';
  }

  @override
  String get notifNewMaterialBody => 'حان وقت تعلّم شيء جديد';

  @override
  String get notifDailySessionWaitingBody => 'جلستك اليومية بانتظارك';

  @override
  String get notifStreakAtRiskTitle => 'سلسلتك في خطر!';

  @override
  String notifStreakAtRiskBody(int streak, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining مراجعة',
      many: '$remaining مراجعة',
      few: '$remaining مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: '$remaining مراجعة',
    );
    return 'اليوم $streak من سلسلتك — $_temp0 للحفاظ عليها';
  }

  @override
  String get notifWeeklySummaryBody => 'اطّلع على أدائك هذا الأسبوع!';

  @override
  String get notifDailyRemindersChannelDescription => 'تذكيرات يومية بالدراسة';

  @override
  String get notifStreakAlertsChannelName => 'تنبيهات السلسلة';

  @override
  String get notifStreakAlertsChannelDescription => 'تنبيهات لحماية سلسلتك';

  @override
  String get notifWeeklySummaryChannelDescription => 'ملخص أسبوعي للتقدّم';

  @override
  String get fewerQuestions => 'أسئلة أقل';

  @override
  String get moreQuestions => 'أسئلة أكثر';

  @override
  String deleteNamed(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get deleteCollectionHint => 'تبقى الأسئلة في حزمك.';

  @override
  String get deleteExamHint => 'تبقى حزمك وتقدمك كما هي.';

  @override
  String get yourPicturesAndVideos => 'صورك ومقاطع الفيديو';

  @override
  String get yourMediaHint => 'لا يراها غيرك، وتبقى عند تحديث الحزمة.';

  @override
  String get addPictureOrVideo => 'إضافة صورة أو فيديو';

  @override
  String get withTheQuestion => 'مع السؤال';

  @override
  String get withTheExplanation => 'مع الشرح';

  @override
  String get deleteMediaTitle => 'حذف هذه الصورة أو الفيديو؟';

  @override
  String get deleteMediaHint => 'سيبقى السؤال.';

  @override
  String get pictureOpenFullScreen => 'صورة، فتح بملء الشاشة';

  @override
  String get fullScreen => 'ملء الشاشة';

  @override
  String get playVideo => 'تشغيل الفيديو';

  @override
  String get pauseVideo => 'إيقاف الفيديو مؤقتًا';

  @override
  String get mediaUnavailable => 'مفقود أو لا يمكن عرضه على هذا الهاتف';

  @override
  String get mediaUnsupported =>
      'نوع الملف هذا غير مدعوم. استخدم PNG أو JPEG أو GIF أو WebP أو MP4 أو WebM.';

  @override
  String get mediaTooLarge =>
      'الحجم كبير جدًا. الحد الأقصى للصور 20 ميغابايت وللفيديو 100 ميغابايت.';

  @override
  String get mediaDamaged => 'الصورة تالفة أو لا يستطيع هذا الهاتف قراءتها.';

  @override
  String mediaNotAdded(String error) {
    return 'لم تتم الإضافة: $error';
  }

  @override
  String get importFileTypes =>
      'ملف CSV، أو ملف zip يضم ملف CSV وصوره ومقاطع الفيديو';

  @override
  String get addWord => 'إضافة كلمة';

  @override
  String get editWord => 'تعديل الكلمة';

  @override
  String get chapter => 'الفصل';

  @override
  String get chooseChapter => 'اختر فصلاً';

  @override
  String get word => 'الكلمة';

  @override
  String get answer => 'الإجابة';

  @override
  String get fieldRequired => 'حقل مطلوب';

  @override
  String get optionalFields => 'اختياري';

  @override
  String get wrongAnswersHint =>
      'تُؤخذ الإجابات الخاطئة الفارغة من أسئلة أخرى في هذه الحزمة.';

  @override
  String wrongAnswerNumber(int number) {
    return 'إجابة خاطئة $number';
  }

  @override
  String get wrongAnswerIsRight => 'هذه هي الإجابة الصحيحة';

  @override
  String get wrongAnswerNeeded =>
      'لا توجد في هذه الحزمة إجابات مناسبة بعد. أدخل إجابة خاطئة واحدة على الأقل.';

  @override
  String get otherChoicesHint =>
      'تضيف الجلسة إجابات خاطئة من أسئلة أخرى في هذه الحزمة.';

  @override
  String get reference => 'المرجع';

  @override
  String wordAdded(String word, String chapter) {
    return 'أُضيفت «$word» إلى $chapter';
  }

  @override
  String get addedByYou => 'أضفتها أنت';

  @override
  String get deleteWordHint => 'سيُحذف تقدمها وملاحظتها أيضاً.';

  @override
  String get discardWordTitle => 'الخروج دون حفظ؟';

  @override
  String get discardWordHint => 'سيضيع ما كتبته.';

  @override
  String get discard => 'خروج';

  @override
  String get editQuestion => 'تعديل السؤال';

  @override
  String get editQuestionHint => 'تبقى تغييراتك عند تحديث الحزمة.';

  @override
  String get question => 'السؤال';

  @override
  String answerLetter(String letter) {
    return 'الإجابة $letter';
  }

  @override
  String get addAnswer => 'إضافة إجابة';

  @override
  String get markRightAnswer => 'حدّد الإجابة الصحيحة. تُهمل الإجابات الفارغة.';

  @override
  String get markRightAnswers =>
      'حدّد كل الإجابات الصحيحة. تُهمل الإجابات الفارغة.';

  @override
  String get rightAnswerNeeded => 'حدّد الإجابة الصحيحة.';

  @override
  String get rightAndWrongNeeded =>
      'يجب أن توجد إجابة صحيحة وأخرى خاطئة على الأقل.';

  @override
  String get twoAnswersNeeded => 'أدخل إجابتين على الأقل.';

  @override
  String get answersMustDiffer => 'توجد إجابتان متطابقتان.';

  @override
  String get editedByYou => 'عدّلتها أنت';

  @override
  String get restoreOriginal => 'استعادة الأصل';

  @override
  String get restoreOriginalTitle => 'استعادة السؤال الأصلي؟';

  @override
  String get restoreOriginalHint => 'تحل نسخة الحزمة محل تغييراتك. يبقى تقدمك.';

  @override
  String listenToWord(String word) {
    return 'استمع إلى «$word»';
  }

  @override
  String get noEnglishVoice =>
      'لا يوجد على هذا الهاتف صوت إنجليزي يمكن استخدامه الآن.';

  @override
  String get noBritishVoice =>
      'لا يوجد على هذا الهاتف صوت بريطاني، لذلك تسمع لهجة إنجليزية أخرى.';

  @override
  String get mediaVolumeIsOff => 'مستوى صوت الوسائط صفر. ارفعه للاستماع.';

  @override
  String get wordNotSaid => 'تعذّر التشغيل. حاول مرة أخرى.';

  @override
  String get voiceSettings => 'إعدادات الصوت';

  @override
  String get listen => 'استماع';

  @override
  String get stopListening => 'إيقاف';

  @override
  String get noVoiceForLanguage =>
      'لا يوجد على هذا الهاتف صوت لهذه اللغة يمكن استخدامه الآن.';

  @override
  String get packsYouStudy => 'الحزم التي تدرسها';

  @override
  String packsYouStudyCount(int studied, int total) {
    return '$studied من $total';
  }

  @override
  String get packsYouStudyHint =>
      'أوقف تشغيل حزمة لإيقافها مؤقتًا. يبقى تقدمك محفوظًا، وتنتظر مراجعاتها حتى تشغّلها من جديد.';

  @override
  String get paused => 'متوقفة مؤقتًا';

  @override
  String get allPacksPaused => 'كل الحزم متوقفة مؤقتًا';

  @override
  String get choosePacks => 'اختيار الحزم';

  @override
  String get packSwitchNotSaved => 'تعذّر حفظ التغيير. حاول مرة أخرى.';
}
