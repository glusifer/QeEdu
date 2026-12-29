// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get home => 'Home';

  @override
  String get library => 'Library';

  @override
  String get stats => 'Stats';

  @override
  String get profile => 'Profile';

  @override
  String get importContent => 'Import Content';

  @override
  String get startOver => 'Start Over';

  @override
  String get pickQecsvFile => 'Pick pack file';

  @override
  String get parsingAndValidating => 'Parsing and Validating...';

  @override
  String get cancel => 'Cancel';

  @override
  String get updatePack => 'Update pack';

  @override
  String updateAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new questions',
      one: '1 new question',
    );
    return '$_temp0';
  }

  @override
  String updateChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changed questions',
      one: '1 changed question',
    );
    return '$_temp0';
  }

  @override
  String updateRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count removed questions',
      one: '1 removed question',
    );
    return '$_temp0';
  }

  @override
  String get updateNoChanges =>
      'The questions are the same as in the installed pack.';

  @override
  String get updateKeepsProgress =>
      'Your progress, notes, stars and edited questions are kept. Removed questions are hidden, and return with their progress if a later version includes them.';

  @override
  String get updateFileIsOlder => 'This file is older than the installed pack.';

  @override
  String get perfectNoErrorsOrWarnings => 'Perfect! No errors or warnings.';

  @override
  String get import => 'Import';

  @override
  String get writingToDatabase => 'Writing to Database...';

  @override
  String get goToLibrary => 'Go to Library';

  @override
  String get confirm => 'Confirm';

  @override
  String get next => 'Next';

  @override
  String get includeNewQuestions => 'Include new questions';

  @override
  String get startPractice => 'Start Practice';

  @override
  String get customPractice => 'Custom Practice';

  @override
  String get deletePack => 'Delete Pack?';

  @override
  String get delete => 'Delete';

  @override
  String get clear => 'Clear';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get noActivePacks => 'No active packs.';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get leaveSession => 'Leave Session?';

  @override
  String get progressOnAnsweredQuestionsIsSaved =>
      'Progress on answered questions is saved.';

  @override
  String get keepLearning => 'Keep Learning';

  @override
  String get leave => 'Leave';

  @override
  String get allCaughtUp => 'All Caught Up!';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get errorNoQuestionFound => 'Error: No question found.';

  @override
  String get tryTheSamplePack => 'Try the Sample Pack';

  @override
  String get practiceWeak => 'Practice Weak';

  @override
  String get sessionComplete => 'Session Complete';

  @override
  String get noQuestionsFound => 'No Questions Found';

  @override
  String get noQuestionsMatchTheFilters => 'No questions match the filters';

  @override
  String get dailyGoal => 'Daily Goal';

  @override
  String get setDailyGoal => 'Set Daily Goal';

  @override
  String get gentleLearningSteps => 'Gentle Learning Steps';

  @override
  String get fewerRepetitionsBeforeGraduation =>
      'Fewer Repetitions Before Graduation';

  @override
  String get dailyReminders => 'Daily Reminders';

  @override
  String get remindersWhenReviewsAreDue => 'Reminders when reviews are due';

  @override
  String get notificationPermissionDenied => 'Notification permission denied';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get streakAtRisk => 'Streak at Risk';

  @override
  String get remindersOnTime => 'Reminders on time';

  @override
  String get remindersOnTimeAllowed => 'Reminders come at the minute you set';

  @override
  String get remindersOnTimeHint =>
      'Android may send reminders up to an hour late. Tap to allow QeEdu to be on time.';

  @override
  String get alertWhenYouMightLoseYourStreak =>
      'Alert when you might lose your streak';

  @override
  String get weeklySummary => 'Weekly Summary';

  @override
  String get progressReportEverySunday => 'Progress report every Sunday';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get reduceMotion => 'Reduce Motion';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get saveYourProgressAndSettingsToAQebackupFile =>
      'Save your progress and settings to a .qebackup file';

  @override
  String get saveBackupToPhone => 'Save to this phone';

  @override
  String get shareBackup => 'Share';

  @override
  String get shareBackupDescription => 'Send the backup with another app';

  @override
  String get backupShared => 'Backup handed over';

  @override
  String backupSavedIn(String folder) {
    return 'Backup saved in $folder';
  }

  @override
  String get restoreBackup => 'Restore Backup';

  @override
  String get restoreProgressFromAQebackupFileRequiresRestart =>
      'Restore progress from a .qebackup file (requires restart)';

  @override
  String get restoreBackup2 => 'Restore from Backup';

  @override
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed =>
      'This will permanently overwrite all your current progress and settings. The app will restart after restoration. Proceed?';

  @override
  String get restore => 'Restore';

  @override
  String get restoreSuccessful => 'Restore Successful';

  @override
  String get pleaseRestartTheAppToApplyTheRestoredData =>
      'Please restart the app to apply the restored data';

  @override
  String get restartApp => 'Restart app';

  @override
  String get about => 'About';

  @override
  String get noData => 'No Data';

  @override
  String get noActivityDataYet => 'No activity data yet';

  @override
  String get noForecastData => 'No forecast data';

  @override
  String get generatePackWithAi => 'Generate Pack with AI';

  @override
  String get promptCopiedToClipboard => 'Prompt copied to clipboard';

  @override
  String get copyPrompt => 'Copy Prompt';

  @override
  String get createYourOwnStudyPacks => 'Create your own study packs';

  @override
  String get aiPromptStepCopy => 'Copy the prompt using the button below.';

  @override
  String get aiPromptStepPaste =>
      'Paste it into your favorite AI model (ChatGPT, Claude, Gemini) along with your book chapter or study text.';

  @override
  String get aiPromptStepSave => 'Save the AI\'s output as a .csv file.';

  @override
  String get aiPromptStepImport => 'Import the file into the Library.';

  @override
  String get canonicalPrompt => 'Canonical Prompt';

  @override
  String get newCollection => 'New Collection';

  @override
  String get certifications => 'Certifications';

  @override
  String get packs => 'Packs';

  @override
  String get collections => 'Collections';

  @override
  String get searchPacks => 'Search Packs';

  @override
  String get noPacksInstalled => 'No Packs Installed';

  @override
  String get noPacksInstalledHint =>
      'Tap the button below to import a CSV pack.';

  @override
  String get noPacksMatchYourSearch => 'No packs match your search.';

  @override
  String errorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get renamePack => 'Rename Pack';

  @override
  String get packTitle => 'Pack Title';

  @override
  String get save => 'Save';

  @override
  String get practiceAll => 'Practice All';

  @override
  String get browseQuestions => 'Browse Questions';

  @override
  String get myNotes => 'My Notes';

  @override
  String get chapters => 'Chapters';

  @override
  String get noChaptersFound => 'No chapters found.';

  @override
  String chapterStatsLine(int count, String mastery, int weak) {
    return '$count Qs • $mastery% Mastered • $weak Weak';
  }

  @override
  String errorLoadingChapters(String error) {
    return 'Error loading chapters: $error';
  }

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String deletePackConfirmation(String title) {
    return 'Are you sure you want to delete \"$title\"? This will remove all associated questions and progress.';
  }

  @override
  String get chapterDetail => 'Chapter Detail';

  @override
  String get chapterNotFound => 'Chapter not found';

  @override
  String get packNotFound => 'Pack not found';

  @override
  String get packNotFoundHint => 'It may have been deleted.';

  @override
  String get chapterIntro => 'Chapter Intro';

  @override
  String get summary => 'Summary';

  @override
  String get keyPoints => 'Key Points';

  @override
  String get whyEssential => 'Why Essential';

  @override
  String get statistics => 'Statistics';

  @override
  String get totalQuestions => 'Total Questions';

  @override
  String get dueForReview => 'Due for Review';

  @override
  String get weak => 'Weak';

  @override
  String get mastered => 'Mastered';

  @override
  String get notAvailable => 'N/A';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get practiceThisChapter => 'Practice this chapter';

  @override
  String get practiceWeakInThisChapter => 'Practice weak in this chapter';

  @override
  String get questions => 'Questions';

  @override
  String get filterQuestions => 'Filter Questions';

  @override
  String get topic => 'Topic';

  @override
  String chapterAndQuestion(int chapter, int question) {
    return 'Chapter $chapter, Question $question';
  }

  @override
  String get questionTypeSingle => 'One answer';

  @override
  String get questionTypeMulti => 'Several answers';

  @override
  String get questionTypeTrueFalse => 'True or false';

  @override
  String get questionType => 'Question Type';

  @override
  String get rename => 'Rename';

  @override
  String packQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Questions',
      one: '1 Question',
    );
    return '$_temp0';
  }

  @override
  String importedOn(String date) {
    return 'Imported: $date';
  }

  @override
  String questionPreviewTitle(String uid) {
    return 'Preview: $uid';
  }

  @override
  String get starred => 'Starred';

  @override
  String get removeFromStarred => 'Remove from Starred';

  @override
  String get addToStarred => 'Add to Starred';

  @override
  String get explanation => 'Explanation';

  @override
  String get emptyCollection => 'Empty Collection';

  @override
  String get emptyOwnCollectionHint =>
      'Open a question in Browse Questions and tap the bookmark icon to add it here.';

  @override
  String get addToCollection => 'Add to collection';

  @override
  String get emptyCollectionHint =>
      'Star a question from Browse Questions to add it here.';

  @override
  String get practice => 'Practice';

  @override
  String get noCollectionsYet => 'No Collections Yet';

  @override
  String get noCollectionsYetHint =>
      'Tap the star icon on any question to add it to your Starred collection, or create a new one below.';

  @override
  String collectionQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get collectionName => 'Collection name';

  @override
  String get create => 'Create';

  @override
  String get manageCollection => 'Rename or delete';

  @override
  String get renameCollection => 'Rename Collection';

  @override
  String get noCertificationsYet => 'No Certifications Yet';

  @override
  String get noCertificationsYetHint =>
      'Track an exam date and link packs to it so Library and Home can show your progress.';

  @override
  String get certificationNoExamDate => 'No exam date set';

  @override
  String certificationDaysToExam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to exam',
      one: '1 day to exam',
    );
    return '$_temp0';
  }

  @override
  String get certificationExamPassed => 'Exam date passed';

  @override
  String get newCertification => 'New Certification';

  @override
  String get name => 'Name';

  @override
  String get noExamDate => 'No exam date';

  @override
  String examOnDate(String date) {
    return 'Exam: $date';
  }

  @override
  String get certificationExamToday => 'Exam today';

  @override
  String get removeExamDate => 'Remove exam date';

  @override
  String get linkedPacks => 'Linked packs';

  @override
  String get searchQuestionsHint => 'Search questions...';

  @override
  String get searchLibrary => 'Search Library';

  @override
  String get searchLibraryHint =>
      'Type a query to search across all questions.';

  @override
  String get noResults => 'No Results';

  @override
  String get noResultsHint => 'Try adjusting your search query.';

  @override
  String failedToReadFile(String error) {
    return 'Failed to read file: $error';
  }

  @override
  String failedToLoadSample(String error) {
    return 'Failed to load sample: $error';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get pasteCsvText => 'Paste CSV Text';

  @override
  String get pasteQecsvDataHint => 'Paste your QE-CSV data here...';

  @override
  String get parseText => 'Parse Text';

  @override
  String get packAlreadyExists => 'Pack Already Exists';

  @override
  String existingVersion(String version) {
    return 'Existing Version: $version';
  }

  @override
  String importVersion(String version) {
    return 'Import Version: $version';
  }

  @override
  String get validationReport => 'Validation Report';

  @override
  String foundQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count questions.',
      one: 'Found 1 question.',
    );
    return '$_temp0';
  }

  @override
  String get importSuccessful => 'Import Successful!';

  @override
  String get saving => 'Saving…';

  @override
  String get noExplanationProvided => 'No explanation provided.';

  @override
  String referenceLabel(String reference) {
    return 'Reference: $reference';
  }

  @override
  String get noScheduledReviews => 'No scheduled reviews';

  @override
  String get allScheduledReviewsDone =>
      'You have completed all scheduled SRS reviews.';

  @override
  String get startExtraPractice => 'Start Extra Practice';

  @override
  String sessionLearnedOfTotal(int learned, int total) {
    return '$learned / $total';
  }

  @override
  String sessionToRepeat(int count) {
    return '$count to repeat';
  }

  @override
  String get optionCorrectAnswer => 'Correct answer';

  @override
  String get optionYourAnswer => 'Your answer';

  @override
  String get optionYourAnswerCorrect => 'Your answer · correct';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get couldNotLoadYourProgress => 'Couldn\'t load your progress';

  @override
  String get couldNotLoadYourProfile => 'Couldn\'t load your profile';

  @override
  String get yourDataIsSafeTryAgain => 'Your data is safe. Try again.';

  @override
  String get answerNotSaved =>
      'Your answer couldn\'t be saved. Check the free space on your phone.';

  @override
  String get retry => 'Retry';

  @override
  String get noPacksYet => 'No Packs Yet';

  @override
  String get importYourFirstPackHint =>
      'Import your first flashcard pack to start learning.';

  @override
  String get importPack => 'Import Pack';

  @override
  String get examCountdownToday => 'today';

  @override
  String examCountdownDays(int count) {
    return '${count}d';
  }

  @override
  String get streakSaved => 'Streak Saved!';

  @override
  String get streakFreezeUsedYesterday => 'A streak freeze was used yesterday.';

  @override
  String get activeSession => 'Active Session';

  @override
  String get youHaveASessionInProgress => 'You have a session in progress.';

  @override
  String get continueAction => 'Continue';

  @override
  String weakQuestionsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weak questions need attention',
      one: '1 weak question needs attention',
    );
    return '$_temp0';
  }

  @override
  String get achievements => 'Achievements';

  @override
  String get viewAll => 'View all';

  @override
  String get trophyRoom => 'Trophy Room';

  @override
  String get seeYourLearningMilestones => 'See your learning milestones';

  @override
  String get continueLearning => 'Continue Learning';

  @override
  String get continueSession => 'Continue session';

  @override
  String get startDailySession => 'Start daily session';

  @override
  String get goalCompletePracticeMore => 'Goal complete — practice more?';

  @override
  String get allCaughtUpShort => 'All caught up';

  @override
  String reviewsProgress(int done, int goal) {
    return '$done / $goal reviews';
  }

  @override
  String xpEarnedToday(int xp) {
    return '+$xp XP today';
  }

  @override
  String get dueNow => 'Due now';

  @override
  String get newLabel => 'New';

  @override
  String get settings => 'Settings';

  @override
  String get accountAndProgression => 'Account & Progression';

  @override
  String reviewsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews/day',
      one: '1 review/day',
    );
    return '$_temp0';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'Learning';

  @override
  String get newQuestionsPerDay => 'New questions per day';

  @override
  String perDayValue(int count) {
    return '$count/day';
  }

  @override
  String get sessionSize => 'Session size';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get hesitationThreshold => 'Hesitation threshold';

  @override
  String secondsValue(int count) {
    return '$count s';
  }

  @override
  String get fastAnswerThreshold => 'Fast-answer threshold';

  @override
  String get maximumInterval => 'Maximum interval';

  @override
  String get noLimit => 'No limit';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get weakQuestionInjection => 'Weak-question injection';

  @override
  String percentValue(int count) {
    return '$count %';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get appearance => 'Appearance';

  @override
  String get systemAndData => 'System & Data';

  @override
  String backupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get undo => 'Undo';

  @override
  String get undoUpdate => 'Undo update';

  @override
  String get restoring => 'Restoring…';

  @override
  String get undoing => 'Undoing…';

  @override
  String packDeleted(String title) {
    return '\"$title\" deleted';
  }

  @override
  String get deletingPack => 'Deleting pack…';

  @override
  String get safetyCopies => 'Safety copies';

  @override
  String get safetyCopiesDescription =>
      'Made automatically before a pack update, a pack deletion or a restore. The last 3 are kept.';

  @override
  String get noSafetyCopies => 'No safety copies yet';

  @override
  String restoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get autoBackup => 'Auto-backup';

  @override
  String get autoBackupDescription =>
      'Back up automatically once a day when the app closes';

  @override
  String get backupFolder => 'Backup folder';

  @override
  String get appStorageDefault => 'App storage (default)';

  @override
  String get chooseAutoBackupFolder => 'Choose auto-backup folder';

  @override
  String get cannotWriteToFolder =>
      'The app can\'t write to that folder. Keeping the current one.';

  @override
  String get keepLast => 'Keep last';

  @override
  String backupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups',
      one: '1 backup',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromAutoBackupFolder => 'Restore from auto-backup folder';

  @override
  String get autoBackupNoBackupYet =>
      'Backs up once a day when the app closes. No backup yet.';

  @override
  String autoBackupLastFailed(String date) {
    return 'Last auto-backup failed on $date. It will retry when the app next closes.';
  }

  @override
  String lastBackupOn(String date) {
    return 'Last backup: $date';
  }

  @override
  String get noBackupsFoundInFolder => 'No backups found in folder';

  @override
  String get restoreABackup => 'Restore a backup';

  @override
  String fileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String get aboutQeEdu => 'About QE Edu';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutAppDescription =>
      'Engineering certification preparation app utilizing spaced repetition.';

  @override
  String get myProfile => 'My Profile';

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String lifetimeXpValue(int xp) {
    return '$xp Lifetime XP';
  }

  @override
  String get lifetimeStats => 'Lifetime Stats';

  @override
  String get reviews => 'Reviews';

  @override
  String get bestStreak => 'Best Streak';

  @override
  String get activePacks => 'Active Packs';

  @override
  String get appFailedToStart => 'qeEdu failed to start';

  @override
  String get errorDetailsCopied => 'Error details copied to clipboard';

  @override
  String get copyDetails => 'Copy Details';

  @override
  String get achievementUnlocked => 'Achievement Unlocked!';

  @override
  String get awesome => 'Awesome';

  @override
  String get keepPlayingToDiscoverAchievement =>
      'Keep playing to discover this achievement.';

  @override
  String get questionNote => 'Question Note';

  @override
  String get addYourPersonalNoteHint => 'Add your personal note here...';

  @override
  String get saveNote => 'Save Note';

  @override
  String get noNotesYet => 'No Notes Yet';

  @override
  String get noNotesYetHint =>
      'Open a question in Browse Questions and tap the note icon to add your first note.';

  @override
  String get editNote => 'Edit note';

  @override
  String get hideExplanation => 'Hide explanation';

  @override
  String get showExplanation => 'Show explanation';

  @override
  String get sessionSummary => 'Session Summary';

  @override
  String get couldNotLoadStatistics => 'Couldn\'t load statistics';

  @override
  String get reviewsToday => 'Reviews today';

  @override
  String get accuracy7d => 'Accuracy (7d)';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get studyTime7d => 'Study time (7d)';

  @override
  String get lifetimeXp => 'Lifetime XP';

  @override
  String get activity14Days => 'Activity (14 days)';

  @override
  String get dueForecast14Days => 'Due forecast (14 days)';

  @override
  String get deepDives => 'Deep Dives';

  @override
  String get retention => 'Retention';

  @override
  String get matureVsYoungRetentionRates => 'Mature vs young retention rates';

  @override
  String get topics => 'Topics';

  @override
  String get accuracyBreakdownByTopic => 'Accuracy breakdown by topic';

  @override
  String get learningVelocity => 'Learning Velocity';

  @override
  String get newCardsAndMasteryRate => 'New cards and mastery rate';

  @override
  String get heatmap => 'Heatmap';

  @override
  String get activityOverTheLast26Weeks => 'Activity over the last 26 weeks';

  @override
  String get sessions => 'Sessions';

  @override
  String get historyOfCompletedSessions => 'History of completed sessions';

  @override
  String durationMinutesShort(int minutes) {
    return '${minutes}m';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get matureRetentionInterval => 'Mature Retention (interval ≥ 7d)';

  @override
  String get youngRetentionInterval => 'Young Retention (interval < 7d)';

  @override
  String get insufficientData => 'Insufficient data';

  @override
  String get comparison => 'Comparison';

  @override
  String get mature => 'Mature';

  @override
  String get young => 'Young';

  @override
  String get topicAccuracy => 'Topic Accuracy';

  @override
  String get needAtLeast5ReviewsPerTopic =>
      'Need at least 5 reviews per topic to show accuracy.';

  @override
  String get newCardsPerDay30Days => 'New cards per day (30 days)';

  @override
  String get masteredPerWeek => 'Mastered per week';

  @override
  String newCardsCount(int count) {
    return '$count new';
  }

  @override
  String masteredCount(int count) {
    return '$count mastered';
  }

  @override
  String get activityHeatmap => 'Activity Heatmap';

  @override
  String get last26Weeks => 'Last 26 Weeks';

  @override
  String get weekdayMonShort => 'Mon';

  @override
  String get weekdayWedShort => 'Wed';

  @override
  String get weekdayFriShort => 'Fri';

  @override
  String get heatmapLess => 'Less';

  @override
  String get heatmapMore => 'More';

  @override
  String reviewsOnDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews on $date',
      one: '1 review on $date',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String inDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count days',
      one: '+1 day',
    );
    return '$_temp0';
  }

  @override
  String dueCount(int count) {
    return '$count due';
  }

  @override
  String get sessionsHistory => 'Sessions History';

  @override
  String get noSessionsYet => 'No Sessions Yet';

  @override
  String get completedStudySessionsWillAppearHere =>
      'Completed study sessions will appear here.';

  @override
  String xpGainedBadge(int xp) {
    return '+$xp XP';
  }

  @override
  String get correct => 'Correct';

  @override
  String get wrong => 'Wrong';

  @override
  String correctOutOfTotal(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String get xpEarned => 'XP Earned';

  @override
  String streakMultiplier(String multiplier) {
    return 'Streak Multiplier x$multiplier';
  }

  @override
  String levelUpNowLevel(int level) {
    return 'Level Up! You are now Level $level';
  }

  @override
  String get reviewQuestionsAndAnswers => 'Review Questions & Answers';

  @override
  String filterAllCount(int count) {
    return 'All ($count)';
  }

  @override
  String filterIncorrectCount(int count) {
    return 'Incorrect ($count)';
  }

  @override
  String filterCorrectCount(int count) {
    return 'Correct ($count)';
  }

  @override
  String get yourAnswer => 'Your Answer';

  @override
  String get correctAnswer => 'Correct Answer';

  @override
  String get weakPractice => 'Weak Practice';

  @override
  String get allWeakQuestions => 'All weak questions';

  @override
  String get selectedPackTopic => 'Selected pack/topic';

  @override
  String sessionScope(String scope) {
    return 'Scope: $scope';
  }

  @override
  String get singleRunNoRepeats => 'Single Run (No Repeats)';

  @override
  String get singleRunNoRepeatsDescription =>
      'Ask each question once without SRS re-queuing';

  @override
  String get sessionModeDaily => 'Daily Review';

  @override
  String get sessionModeWeak => 'Weak Focus';

  @override
  String get sessionModeNew => 'New Cards';

  @override
  String get sessionModeChapter => 'Chapter';

  @override
  String get sessionModeCollection => 'Collection';

  @override
  String durationSecondsShort(int seconds) {
    return '${seconds}s';
  }

  @override
  String durationMinutesSecondsShort(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get achievementGroupConsistency => 'Consistency';

  @override
  String get achievementGroupVolume => 'Volume';

  @override
  String get achievementGroupMastery => 'Mastery';

  @override
  String get achievementGroupCollection => 'Collection';

  @override
  String get achievementFirstStepsName => 'First Steps';

  @override
  String get achievementFirstStepsDescription => 'Finish your first session';

  @override
  String get achievementStreak7Name => 'Week One';

  @override
  String get achievementStreak7Description => 'Reach a 7-day streak';

  @override
  String get achievementStreak30Name => 'Monthly';

  @override
  String get achievementStreak30Description => 'Reach a 30-day streak';

  @override
  String get achievementStreak100Name => 'Centurion';

  @override
  String get achievementStreak100Description => 'Reach a 100-day streak';

  @override
  String get achievementGoal50Name => 'Regular';

  @override
  String get achievementGoal50Description => 'Meet your daily goal 50 times';

  @override
  String get achievementEarlyBirdName => 'Early Bird';

  @override
  String get achievementEarlyBirdDescription => 'Finish a session before 09:00';

  @override
  String get achievementReviews100Name => 'Century';

  @override
  String get achievementReviews100Description => 'Complete 100 reviews';

  @override
  String get achievementReviews1000Name => 'Grinder';

  @override
  String get achievementReviews1000Description => 'Complete 1,000 reviews';

  @override
  String get achievementReviews10000Name => 'Machine';

  @override
  String get achievementReviews10000Description => 'Complete 10,000 reviews';

  @override
  String get achievementPerfect20Name => 'Flawless';

  @override
  String get achievementPerfect20Description =>
      '100% correct in a 20+ question session';

  @override
  String get achievementXp10000Name => 'XP Collector';

  @override
  String get achievementXp10000Description => 'Earn 10,000 XP';

  @override
  String get achievementMastered50Name => 'Solid Ground';

  @override
  String get achievementMastered50Description => 'Master 50 questions';

  @override
  String get achievementMastered500Name => 'Rock';

  @override
  String get achievementMastered500Description => 'Master 500 questions';

  @override
  String get achievementComeback25Name => 'Comeback';

  @override
  String get achievementComeback25Description => 'Cure 25 weak questions';

  @override
  String get achievementTopicMasterName => 'Topic Master';

  @override
  String get achievementTopicMasterDescription => 'Fully master one topic';

  @override
  String get achievementPackCompleteName => 'Pack Complete';

  @override
  String get achievementPackCompleteDescription => 'Fully master one pack';

  @override
  String get achievementFirstImportName => 'Librarian';

  @override
  String get achievementFirstImportDescription => 'Import your first pack';

  @override
  String get achievementPacks5Name => 'Collector';

  @override
  String get achievementPacks5Description => 'Have 5 active packs';

  @override
  String get achievementExplorerName => 'Explorer';

  @override
  String get achievementExplorerDescription => 'Use Search, Browser, and Stats';

  @override
  String get notifReadyToLearnTitle => 'Ready to learn?';

  @override
  String notifDueQuestionsBody(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions ready',
      one: '$count question ready',
    );
    return '$_temp0 · ~$minutes min';
  }

  @override
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions ready',
      one: '$count question ready',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weakCount,
      locale: localeName,
      other: '$weakCount weak',
      one: '$weakCount weak',
    );
    return '$_temp0 · ~$minutes min (including $_temp1)';
  }

  @override
  String get notifNewMaterialBody => 'Time to learn something new';

  @override
  String get notifDailySessionWaitingBody => 'Your daily session is waiting';

  @override
  String get notifStreakAtRiskTitle => 'Streak at risk!';

  @override
  String notifStreakAtRiskBody(int streak, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining reviews',
      one: '$remaining review',
    );
    return 'Day $streak of your streak — $_temp0 to keep it';
  }

  @override
  String get notifWeeklySummaryBody => 'Check out how you did this week!';

  @override
  String get notifDailyRemindersChannelDescription => 'Daily study reminders';

  @override
  String get notifStreakAlertsChannelName => 'Streak Alerts';

  @override
  String get notifStreakAlertsChannelDescription =>
      'Alerts to protect your streak';

  @override
  String get notifWeeklySummaryChannelDescription => 'Weekly progress summary';

  @override
  String get fewerQuestions => 'Fewer questions';

  @override
  String get moreQuestions => 'More questions';

  @override
  String deleteNamed(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteCollectionHint => 'The questions stay in your packs.';

  @override
  String get deleteExamHint => 'Your packs and progress stay.';

  @override
  String get yourPicturesAndVideos => 'Your pictures and videos';

  @override
  String get yourMediaHint =>
      'Only you see them. They stay when the pack is updated.';

  @override
  String get addPictureOrVideo => 'Add picture or video';

  @override
  String get withTheQuestion => 'With the question';

  @override
  String get withTheExplanation => 'With the explanation';

  @override
  String get deleteMediaTitle => 'Delete this picture or video?';

  @override
  String get deleteMediaHint => 'The question stays.';

  @override
  String get pictureOpenFullScreen => 'Picture, open full screen';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get playVideo => 'Play video';

  @override
  String get pauseVideo => 'Pause video';

  @override
  String get mediaUnavailable => 'Missing, or this phone can’t show it';

  @override
  String get mediaUnsupported =>
      'This file type isn’t supported. Use PNG, JPEG, GIF, WebP, MP4 or WebM.';

  @override
  String get mediaTooLarge =>
      'Too large. Pictures can take up to 20 MB, videos up to 100 MB.';

  @override
  String get mediaDamaged =>
      'This picture is damaged, or this phone can’t read it.';

  @override
  String mediaNotAdded(String error) {
    return 'Not added: $error';
  }

  @override
  String get importFileTypes =>
      'A CSV file, or a zip with the CSV and its pictures and videos';

  @override
  String get addWord => 'Add word';

  @override
  String get editWord => 'Edit word';

  @override
  String get chapter => 'Chapter';

  @override
  String get chooseChapter => 'Choose a chapter';

  @override
  String get word => 'Word';

  @override
  String get answer => 'Answer';

  @override
  String get fieldRequired => 'Required';

  @override
  String get optionalFields => 'Optional';

  @override
  String get wrongAnswersHint =>
      'Wrong answers you leave empty are borrowed from other questions of this pack.';

  @override
  String wrongAnswerNumber(int number) {
    return 'Wrong answer $number';
  }

  @override
  String get wrongAnswerIsRight => 'This is the right answer';

  @override
  String get wrongAnswerNeeded =>
      'This pack has no answers to borrow yet. Enter at least one wrong answer.';

  @override
  String get otherChoicesHint =>
      'A session adds wrong answers from other questions of this pack.';

  @override
  String get reference => 'Reference';

  @override
  String wordAdded(String word, String chapter) {
    return '“$word” added to $chapter';
  }

  @override
  String get addedByYou => 'Added by you';

  @override
  String get deleteWordHint => 'Its progress and note are deleted too.';

  @override
  String get discardWordTitle => 'Leave without saving?';

  @override
  String get discardWordHint => 'What you typed will be lost.';

  @override
  String get discard => 'Leave';

  @override
  String get editQuestion => 'Edit question';

  @override
  String get editQuestionHint => 'Your changes stay when the pack is updated.';

  @override
  String get question => 'Question';

  @override
  String answerLetter(String letter) {
    return 'Answer $letter';
  }

  @override
  String get addAnswer => 'Add answer';

  @override
  String get markRightAnswer =>
      'Mark the right answer. Empty answers are left out.';

  @override
  String get markRightAnswers =>
      'Mark every right answer. Empty answers are left out.';

  @override
  String get rightAnswerNeeded => 'Mark the right answer.';

  @override
  String get rightAndWrongNeeded =>
      'Mark at least one right answer and leave at least one wrong.';

  @override
  String get twoAnswersNeeded => 'Enter at least two answers.';

  @override
  String get answersMustDiffer => 'Two answers are the same.';

  @override
  String get editedByYou => 'Edited by you';

  @override
  String get restoreOriginal => 'Restore original';

  @override
  String get restoreOriginalTitle => 'Restore the original question?';

  @override
  String get restoreOriginalHint =>
      'The pack’s version replaces your changes. Your progress stays.';

  @override
  String listenToWord(String word) {
    return 'Listen to “$word”';
  }

  @override
  String get noEnglishVoice =>
      'This phone has no English voice it can use now.';

  @override
  String get noBritishVoice =>
      'This phone has no British voice, so you hear another English accent.';

  @override
  String get mediaVolumeIsOff =>
      'The media volume is off. Turn it up to listen.';

  @override
  String get wordNotSaid => 'It couldn’t be played. Try again.';

  @override
  String get voiceSettings => 'Voice settings';

  @override
  String get listen => 'Listen';

  @override
  String get stopListening => 'Stop';

  @override
  String get noVoiceForLanguage =>
      'This phone has no voice for this language it can use now.';

  @override
  String get packsYouStudy => 'Packs you study';

  @override
  String packsYouStudyCount(int studied, int total) {
    return '$studied of $total';
  }

  @override
  String get packsYouStudyHint =>
      'Switch a pack off to pause it. Your progress stays, and its reviews wait until you switch it on again.';

  @override
  String get paused => 'Paused';

  @override
  String get allPacksPaused => 'All packs are paused';

  @override
  String get choosePacks => 'Choose packs';

  @override
  String get packSwitchNotSaved => 'The change couldn’t be saved. Try again.';
}
