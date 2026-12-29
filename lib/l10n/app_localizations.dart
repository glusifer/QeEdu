// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ru.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('ru'),
  ];

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @importContent.
  ///
  /// In en, this message translates to:
  /// **'Import Content'**
  String get importContent;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start Over'**
  String get startOver;

  /// No description provided for @pickQecsvFile.
  ///
  /// In en, this message translates to:
  /// **'Pick pack file'**
  String get pickQecsvFile;

  /// No description provided for @parsingAndValidating.
  ///
  /// In en, this message translates to:
  /// **'Parsing and Validating...'**
  String get parsingAndValidating;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @updatePack.
  ///
  /// In en, this message translates to:
  /// **'Update pack'**
  String get updatePack;

  /// No description provided for @updateAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new question} other{{count} new questions}}'**
  String updateAddedCount(int count);

  /// No description provided for @updateChangedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 changed question} other{{count} changed questions}}'**
  String updateChangedCount(int count);

  /// No description provided for @updateRemovedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 removed question} other{{count} removed questions}}'**
  String updateRemovedCount(int count);

  /// No description provided for @updateNoChanges.
  ///
  /// In en, this message translates to:
  /// **'The questions are the same as in the installed pack.'**
  String get updateNoChanges;

  /// No description provided for @updateKeepsProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress, notes, stars and edited questions are kept. Removed questions are hidden, and return with their progress if a later version includes them.'**
  String get updateKeepsProgress;

  /// No description provided for @updateFileIsOlder.
  ///
  /// In en, this message translates to:
  /// **'This file is older than the installed pack.'**
  String get updateFileIsOlder;

  /// No description provided for @perfectNoErrorsOrWarnings.
  ///
  /// In en, this message translates to:
  /// **'Perfect! No errors or warnings.'**
  String get perfectNoErrorsOrWarnings;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @writingToDatabase.
  ///
  /// In en, this message translates to:
  /// **'Writing to Database...'**
  String get writingToDatabase;

  /// No description provided for @goToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Go to Library'**
  String get goToLibrary;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @includeNewQuestions.
  ///
  /// In en, this message translates to:
  /// **'Include new questions'**
  String get includeNewQuestions;

  /// No description provided for @startPractice.
  ///
  /// In en, this message translates to:
  /// **'Start Practice'**
  String get startPractice;

  /// No description provided for @customPractice.
  ///
  /// In en, this message translates to:
  /// **'Custom Practice'**
  String get customPractice;

  /// No description provided for @deletePack.
  ///
  /// In en, this message translates to:
  /// **'Delete Pack?'**
  String get deletePack;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @noActivePacks.
  ///
  /// In en, this message translates to:
  /// **'No active packs.'**
  String get noActivePacks;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @leaveSession.
  ///
  /// In en, this message translates to:
  /// **'Leave Session?'**
  String get leaveSession;

  /// No description provided for @progressOnAnsweredQuestionsIsSaved.
  ///
  /// In en, this message translates to:
  /// **'Progress on answered questions is saved.'**
  String get progressOnAnsweredQuestionsIsSaved;

  /// No description provided for @keepLearning.
  ///
  /// In en, this message translates to:
  /// **'Keep Learning'**
  String get keepLearning;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All Caught Up!'**
  String get allCaughtUp;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @errorNoQuestionFound.
  ///
  /// In en, this message translates to:
  /// **'Error: No question found.'**
  String get errorNoQuestionFound;

  /// No description provided for @tryTheSamplePack.
  ///
  /// In en, this message translates to:
  /// **'Try the Sample Pack'**
  String get tryTheSamplePack;

  /// No description provided for @practiceWeak.
  ///
  /// In en, this message translates to:
  /// **'Practice Weak'**
  String get practiceWeak;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session Complete'**
  String get sessionComplete;

  /// No description provided for @noQuestionsFound.
  ///
  /// In en, this message translates to:
  /// **'No Questions Found'**
  String get noQuestionsFound;

  /// No description provided for @noQuestionsMatchTheFilters.
  ///
  /// In en, this message translates to:
  /// **'No questions match the filters'**
  String get noQuestionsMatchTheFilters;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily Goal'**
  String get dailyGoal;

  /// No description provided for @setDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Set Daily Goal'**
  String get setDailyGoal;

  /// No description provided for @gentleLearningSteps.
  ///
  /// In en, this message translates to:
  /// **'Gentle Learning Steps'**
  String get gentleLearningSteps;

  /// No description provided for @fewerRepetitionsBeforeGraduation.
  ///
  /// In en, this message translates to:
  /// **'Fewer Repetitions Before Graduation'**
  String get fewerRepetitionsBeforeGraduation;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminders'**
  String get dailyReminders;

  /// No description provided for @remindersWhenReviewsAreDue.
  ///
  /// In en, this message translates to:
  /// **'Reminders when reviews are due'**
  String get remindersWhenReviewsAreDue;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied'**
  String get notificationPermissionDenied;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @streakAtRisk.
  ///
  /// In en, this message translates to:
  /// **'Streak at Risk'**
  String get streakAtRisk;

  /// No description provided for @remindersOnTime.
  ///
  /// In en, this message translates to:
  /// **'Reminders on time'**
  String get remindersOnTime;

  /// No description provided for @remindersOnTimeAllowed.
  ///
  /// In en, this message translates to:
  /// **'Reminders come at the minute you set'**
  String get remindersOnTimeAllowed;

  /// No description provided for @remindersOnTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Android may send reminders up to an hour late. Tap to allow QeEdu to be on time.'**
  String get remindersOnTimeHint;

  /// No description provided for @alertWhenYouMightLoseYourStreak.
  ///
  /// In en, this message translates to:
  /// **'Alert when you might lose your streak'**
  String get alertWhenYouMightLoseYourStreak;

  /// No description provided for @weeklySummary.
  ///
  /// In en, this message translates to:
  /// **'Weekly Summary'**
  String get weeklySummary;

  /// No description provided for @progressReportEverySunday.
  ///
  /// In en, this message translates to:
  /// **'Progress report every Sunday'**
  String get progressReportEverySunday;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeMode;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce Motion'**
  String get reduceMotion;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get createBackup;

  /// No description provided for @saveYourProgressAndSettingsToAQebackupFile.
  ///
  /// In en, this message translates to:
  /// **'Save your progress and settings to a .qebackup file'**
  String get saveYourProgressAndSettingsToAQebackupFile;

  /// No description provided for @saveBackupToPhone.
  ///
  /// In en, this message translates to:
  /// **'Save to this phone'**
  String get saveBackupToPhone;

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareBackup;

  /// No description provided for @shareBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Send the backup with another app'**
  String get shareBackupDescription;

  /// No description provided for @backupShared.
  ///
  /// In en, this message translates to:
  /// **'Backup handed over'**
  String get backupShared;

  /// No description provided for @backupSavedIn.
  ///
  /// In en, this message translates to:
  /// **'Backup saved in {folder}'**
  String backupSavedIn(String folder);

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreBackup;

  /// No description provided for @restoreProgressFromAQebackupFileRequiresRestart.
  ///
  /// In en, this message translates to:
  /// **'Restore progress from a .qebackup file (requires restart)'**
  String get restoreProgressFromAQebackupFileRequiresRestart;

  /// No description provided for @restoreBackup2.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get restoreBackup2;

  /// No description provided for @thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed.
  ///
  /// In en, this message translates to:
  /// **'This will permanently overwrite all your current progress and settings. The app will restart after restoration. Proceed?'**
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Restore Successful'**
  String get restoreSuccessful;

  /// No description provided for @pleaseRestartTheAppToApplyTheRestoredData.
  ///
  /// In en, this message translates to:
  /// **'Please restart the app to apply the restored data'**
  String get pleaseRestartTheAppToApplyTheRestoredData;

  /// No description provided for @restartApp.
  ///
  /// In en, this message translates to:
  /// **'Restart app'**
  String get restartApp;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get noData;

  /// No description provided for @noActivityDataYet.
  ///
  /// In en, this message translates to:
  /// **'No activity data yet'**
  String get noActivityDataYet;

  /// No description provided for @noForecastData.
  ///
  /// In en, this message translates to:
  /// **'No forecast data'**
  String get noForecastData;

  /// No description provided for @generatePackWithAi.
  ///
  /// In en, this message translates to:
  /// **'Generate Pack with AI'**
  String get generatePackWithAi;

  /// No description provided for @promptCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Prompt copied to clipboard'**
  String get promptCopiedToClipboard;

  /// No description provided for @copyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Copy Prompt'**
  String get copyPrompt;

  /// No description provided for @createYourOwnStudyPacks.
  ///
  /// In en, this message translates to:
  /// **'Create your own study packs'**
  String get createYourOwnStudyPacks;

  /// No description provided for @aiPromptStepCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt using the button below.'**
  String get aiPromptStepCopy;

  /// No description provided for @aiPromptStepPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste it into your favorite AI model (ChatGPT, Claude, Gemini) along with your book chapter or study text.'**
  String get aiPromptStepPaste;

  /// No description provided for @aiPromptStepSave.
  ///
  /// In en, this message translates to:
  /// **'Save the AI\'s output as a .csv file.'**
  String get aiPromptStepSave;

  /// No description provided for @aiPromptStepImport.
  ///
  /// In en, this message translates to:
  /// **'Import the file into the Library.'**
  String get aiPromptStepImport;

  /// No description provided for @canonicalPrompt.
  ///
  /// In en, this message translates to:
  /// **'Canonical Prompt'**
  String get canonicalPrompt;

  /// No description provided for @newCollection.
  ///
  /// In en, this message translates to:
  /// **'New Collection'**
  String get newCollection;

  /// No description provided for @certifications.
  ///
  /// In en, this message translates to:
  /// **'Certifications'**
  String get certifications;

  /// No description provided for @packs.
  ///
  /// In en, this message translates to:
  /// **'Packs'**
  String get packs;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @searchPacks.
  ///
  /// In en, this message translates to:
  /// **'Search Packs'**
  String get searchPacks;

  /// No description provided for @noPacksInstalled.
  ///
  /// In en, this message translates to:
  /// **'No Packs Installed'**
  String get noPacksInstalled;

  /// No description provided for @noPacksInstalledHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to import a CSV pack.'**
  String get noPacksInstalledHint;

  /// No description provided for @noPacksMatchYourSearch.
  ///
  /// In en, this message translates to:
  /// **'No packs match your search.'**
  String get noPacksMatchYourSearch;

  /// No description provided for @errorWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorWithDetails(String error);

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @renamePack.
  ///
  /// In en, this message translates to:
  /// **'Rename Pack'**
  String get renamePack;

  /// No description provided for @packTitle.
  ///
  /// In en, this message translates to:
  /// **'Pack Title'**
  String get packTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @practiceAll.
  ///
  /// In en, this message translates to:
  /// **'Practice All'**
  String get practiceAll;

  /// No description provided for @browseQuestions.
  ///
  /// In en, this message translates to:
  /// **'Browse Questions'**
  String get browseQuestions;

  /// No description provided for @myNotes.
  ///
  /// In en, this message translates to:
  /// **'My Notes'**
  String get myNotes;

  /// No description provided for @chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chapters;

  /// No description provided for @noChaptersFound.
  ///
  /// In en, this message translates to:
  /// **'No chapters found.'**
  String get noChaptersFound;

  /// No description provided for @chapterStatsLine.
  ///
  /// In en, this message translates to:
  /// **'{count} Qs • {mastery}% Mastered • {weak} Weak'**
  String chapterStatsLine(int count, String mastery, int weak);

  /// No description provided for @errorLoadingChapters.
  ///
  /// In en, this message translates to:
  /// **'Error loading chapters: {error}'**
  String errorLoadingChapters(String error);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @deletePackConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? This will remove all associated questions and progress.'**
  String deletePackConfirmation(String title);

  /// No description provided for @chapterDetail.
  ///
  /// In en, this message translates to:
  /// **'Chapter Detail'**
  String get chapterDetail;

  /// No description provided for @chapterNotFound.
  ///
  /// In en, this message translates to:
  /// **'Chapter not found'**
  String get chapterNotFound;

  /// No description provided for @packNotFound.
  ///
  /// In en, this message translates to:
  /// **'Pack not found'**
  String get packNotFound;

  /// No description provided for @packNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get packNotFoundHint;

  /// No description provided for @chapterIntro.
  ///
  /// In en, this message translates to:
  /// **'Chapter Intro'**
  String get chapterIntro;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @keyPoints.
  ///
  /// In en, this message translates to:
  /// **'Key Points'**
  String get keyPoints;

  /// No description provided for @whyEssential.
  ///
  /// In en, this message translates to:
  /// **'Why Essential'**
  String get whyEssential;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @totalQuestions.
  ///
  /// In en, this message translates to:
  /// **'Total Questions'**
  String get totalQuestions;

  /// No description provided for @dueForReview.
  ///
  /// In en, this message translates to:
  /// **'Due for Review'**
  String get dueForReview;

  /// No description provided for @weak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get weak;

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @practiceThisChapter.
  ///
  /// In en, this message translates to:
  /// **'Practice this chapter'**
  String get practiceThisChapter;

  /// No description provided for @practiceWeakInThisChapter.
  ///
  /// In en, this message translates to:
  /// **'Practice weak in this chapter'**
  String get practiceWeakInThisChapter;

  /// No description provided for @questions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get questions;

  /// No description provided for @filterQuestions.
  ///
  /// In en, this message translates to:
  /// **'Filter Questions'**
  String get filterQuestions;

  /// No description provided for @topic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get topic;

  /// No description provided for @chapterAndQuestion.
  ///
  /// In en, this message translates to:
  /// **'Chapter {chapter}, Question {question}'**
  String chapterAndQuestion(int chapter, int question);

  /// No description provided for @questionTypeSingle.
  ///
  /// In en, this message translates to:
  /// **'One answer'**
  String get questionTypeSingle;

  /// No description provided for @questionTypeMulti.
  ///
  /// In en, this message translates to:
  /// **'Several answers'**
  String get questionTypeMulti;

  /// No description provided for @questionTypeTrueFalse.
  ///
  /// In en, this message translates to:
  /// **'True or false'**
  String get questionTypeTrueFalse;

  /// No description provided for @questionType.
  ///
  /// In en, this message translates to:
  /// **'Question Type'**
  String get questionType;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @packQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Question} other{{count} Questions}}'**
  String packQuestionCount(int count);

  /// No description provided for @importedOn.
  ///
  /// In en, this message translates to:
  /// **'Imported: {date}'**
  String importedOn(String date);

  /// No description provided for @questionPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview: {uid}'**
  String questionPreviewTitle(String uid);

  /// No description provided for @starred.
  ///
  /// In en, this message translates to:
  /// **'Starred'**
  String get starred;

  /// No description provided for @removeFromStarred.
  ///
  /// In en, this message translates to:
  /// **'Remove from Starred'**
  String get removeFromStarred;

  /// No description provided for @addToStarred.
  ///
  /// In en, this message translates to:
  /// **'Add to Starred'**
  String get addToStarred;

  /// No description provided for @explanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanation;

  /// No description provided for @emptyCollection.
  ///
  /// In en, this message translates to:
  /// **'Empty Collection'**
  String get emptyCollection;

  /// No description provided for @emptyOwnCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'Open a question in Browse Questions and tap the bookmark icon to add it here.'**
  String get emptyOwnCollectionHint;

  /// No description provided for @addToCollection.
  ///
  /// In en, this message translates to:
  /// **'Add to collection'**
  String get addToCollection;

  /// No description provided for @emptyCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'Star a question from Browse Questions to add it here.'**
  String get emptyCollectionHint;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @noCollectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No Collections Yet'**
  String get noCollectionsYet;

  /// No description provided for @noCollectionsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the star icon on any question to add it to your Starred collection, or create a new one below.'**
  String get noCollectionsYetHint;

  /// No description provided for @collectionQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String collectionQuestionCount(int count);

  /// No description provided for @collectionName.
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get collectionName;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @manageCollection.
  ///
  /// In en, this message translates to:
  /// **'Rename or delete'**
  String get manageCollection;

  /// No description provided for @renameCollection.
  ///
  /// In en, this message translates to:
  /// **'Rename Collection'**
  String get renameCollection;

  /// No description provided for @noCertificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No Certifications Yet'**
  String get noCertificationsYet;

  /// No description provided for @noCertificationsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Track an exam date and link packs to it so Library and Home can show your progress.'**
  String get noCertificationsYetHint;

  /// No description provided for @certificationNoExamDate.
  ///
  /// In en, this message translates to:
  /// **'No exam date set'**
  String get certificationNoExamDate;

  /// No description provided for @certificationDaysToExam.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day to exam} other{{count} days to exam}}'**
  String certificationDaysToExam(int count);

  /// No description provided for @certificationExamPassed.
  ///
  /// In en, this message translates to:
  /// **'Exam date passed'**
  String get certificationExamPassed;

  /// No description provided for @newCertification.
  ///
  /// In en, this message translates to:
  /// **'New Certification'**
  String get newCertification;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @noExamDate.
  ///
  /// In en, this message translates to:
  /// **'No exam date'**
  String get noExamDate;

  /// No description provided for @examOnDate.
  ///
  /// In en, this message translates to:
  /// **'Exam: {date}'**
  String examOnDate(String date);

  /// No description provided for @certificationExamToday.
  ///
  /// In en, this message translates to:
  /// **'Exam today'**
  String get certificationExamToday;

  /// No description provided for @removeExamDate.
  ///
  /// In en, this message translates to:
  /// **'Remove exam date'**
  String get removeExamDate;

  /// No description provided for @linkedPacks.
  ///
  /// In en, this message translates to:
  /// **'Linked packs'**
  String get linkedPacks;

  /// No description provided for @searchQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search questions...'**
  String get searchQuestionsHint;

  /// No description provided for @searchLibrary.
  ///
  /// In en, this message translates to:
  /// **'Search Library'**
  String get searchLibrary;

  /// No description provided for @searchLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Type a query to search across all questions.'**
  String get searchLibraryHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No Results'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search query.'**
  String get noResultsHint;

  /// No description provided for @failedToReadFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to read file: {error}'**
  String failedToReadFile(String error);

  /// No description provided for @failedToLoadSample.
  ///
  /// In en, this message translates to:
  /// **'Failed to load sample: {error}'**
  String failedToLoadSample(String error);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @pasteCsvText.
  ///
  /// In en, this message translates to:
  /// **'Paste CSV Text'**
  String get pasteCsvText;

  /// No description provided for @pasteQecsvDataHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your QE-CSV data here...'**
  String get pasteQecsvDataHint;

  /// No description provided for @parseText.
  ///
  /// In en, this message translates to:
  /// **'Parse Text'**
  String get parseText;

  /// No description provided for @packAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Pack Already Exists'**
  String get packAlreadyExists;

  /// No description provided for @existingVersion.
  ///
  /// In en, this message translates to:
  /// **'Existing Version: {version}'**
  String existingVersion(String version);

  /// No description provided for @importVersion.
  ///
  /// In en, this message translates to:
  /// **'Import Version: {version}'**
  String importVersion(String version);

  /// No description provided for @validationReport.
  ///
  /// In en, this message translates to:
  /// **'Validation Report'**
  String get validationReport;

  /// No description provided for @foundQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found 1 question.} other{Found {count} questions.}}'**
  String foundQuestionCount(int count);

  /// No description provided for @importSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Import Successful!'**
  String get importSuccessful;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @noExplanationProvided.
  ///
  /// In en, this message translates to:
  /// **'No explanation provided.'**
  String get noExplanationProvided;

  /// No description provided for @referenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference: {reference}'**
  String referenceLabel(String reference);

  /// No description provided for @noScheduledReviews.
  ///
  /// In en, this message translates to:
  /// **'No scheduled reviews'**
  String get noScheduledReviews;

  /// No description provided for @allScheduledReviewsDone.
  ///
  /// In en, this message translates to:
  /// **'You have completed all scheduled SRS reviews.'**
  String get allScheduledReviewsDone;

  /// No description provided for @startExtraPractice.
  ///
  /// In en, this message translates to:
  /// **'Start Extra Practice'**
  String get startExtraPractice;

  /// No description provided for @sessionLearnedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{learned} / {total}'**
  String sessionLearnedOfTotal(int learned, int total);

  /// No description provided for @sessionToRepeat.
  ///
  /// In en, this message translates to:
  /// **'{count} to repeat'**
  String sessionToRepeat(int count);

  /// No description provided for @optionCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get optionCorrectAnswer;

  /// No description provided for @optionYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get optionYourAnswer;

  /// No description provided for @optionYourAnswerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Your answer · correct'**
  String get optionYourAnswerCorrect;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @couldNotLoadYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your progress'**
  String get couldNotLoadYourProgress;

  /// No description provided for @couldNotLoadYourProfile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your profile'**
  String get couldNotLoadYourProfile;

  /// No description provided for @yourDataIsSafeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. Try again.'**
  String get yourDataIsSafeTryAgain;

  /// No description provided for @answerNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your answer couldn\'t be saved. Check the free space on your phone.'**
  String get answerNotSaved;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noPacksYet.
  ///
  /// In en, this message translates to:
  /// **'No Packs Yet'**
  String get noPacksYet;

  /// No description provided for @importYourFirstPackHint.
  ///
  /// In en, this message translates to:
  /// **'Import your first flashcard pack to start learning.'**
  String get importYourFirstPackHint;

  /// No description provided for @importPack.
  ///
  /// In en, this message translates to:
  /// **'Import Pack'**
  String get importPack;

  /// No description provided for @examCountdownToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get examCountdownToday;

  /// No description provided for @examCountdownDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d'**
  String examCountdownDays(int count);

  /// No description provided for @streakSaved.
  ///
  /// In en, this message translates to:
  /// **'Streak Saved!'**
  String get streakSaved;

  /// No description provided for @streakFreezeUsedYesterday.
  ///
  /// In en, this message translates to:
  /// **'A streak freeze was used yesterday.'**
  String get streakFreezeUsedYesterday;

  /// No description provided for @activeSession.
  ///
  /// In en, this message translates to:
  /// **'Active Session'**
  String get activeSession;

  /// No description provided for @youHaveASessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'You have a session in progress.'**
  String get youHaveASessionInProgress;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @weakQuestionsNeedAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 weak question needs attention} other{{count} weak questions need attention}}'**
  String weakQuestionsNeedAttention(int count);

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @trophyRoom.
  ///
  /// In en, this message translates to:
  /// **'Trophy Room'**
  String get trophyRoom;

  /// No description provided for @seeYourLearningMilestones.
  ///
  /// In en, this message translates to:
  /// **'See your learning milestones'**
  String get seeYourLearningMilestones;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue Learning'**
  String get continueLearning;

  /// No description provided for @continueSession.
  ///
  /// In en, this message translates to:
  /// **'Continue session'**
  String get continueSession;

  /// No description provided for @startDailySession.
  ///
  /// In en, this message translates to:
  /// **'Start daily session'**
  String get startDailySession;

  /// No description provided for @goalCompletePracticeMore.
  ///
  /// In en, this message translates to:
  /// **'Goal complete — practice more?'**
  String get goalCompletePracticeMore;

  /// No description provided for @allCaughtUpShort.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUpShort;

  /// No description provided for @reviewsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {goal} reviews'**
  String reviewsProgress(int done, int goal);

  /// No description provided for @xpEarnedToday.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP today'**
  String xpEarnedToday(int xp);

  /// No description provided for @dueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dueNow;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @accountAndProgression.
  ///
  /// In en, this message translates to:
  /// **'Account & Progression'**
  String get accountAndProgression;

  /// No description provided for @reviewsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review/day} other{{count} reviews/day}}'**
  String reviewsPerDay(int count);

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @newQuestionsPerDay.
  ///
  /// In en, this message translates to:
  /// **'New questions per day'**
  String get newQuestionsPerDay;

  /// No description provided for @perDayValue.
  ///
  /// In en, this message translates to:
  /// **'{count}/day'**
  String perDayValue(int count);

  /// No description provided for @sessionSize.
  ///
  /// In en, this message translates to:
  /// **'Session size'**
  String get sessionSize;

  /// No description provided for @questionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String questionsCount(int count);

  /// No description provided for @hesitationThreshold.
  ///
  /// In en, this message translates to:
  /// **'Hesitation threshold'**
  String get hesitationThreshold;

  /// No description provided for @secondsValue.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String secondsValue(int count);

  /// No description provided for @fastAnswerThreshold.
  ///
  /// In en, this message translates to:
  /// **'Fast-answer threshold'**
  String get fastAnswerThreshold;

  /// No description provided for @maximumInterval.
  ///
  /// In en, this message translates to:
  /// **'Maximum interval'**
  String get maximumInterval;

  /// No description provided for @noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noLimit;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @weakQuestionInjection.
  ///
  /// In en, this message translates to:
  /// **'Weak-question injection'**
  String get weakQuestionInjection;

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{count} %'**
  String percentValue(int count);

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @systemAndData.
  ///
  /// In en, this message translates to:
  /// **'System & Data'**
  String get systemAndData;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backupFailed(String error);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Undo update'**
  String get undoUpdate;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoring;

  /// No description provided for @undoing.
  ///
  /// In en, this message translates to:
  /// **'Undoing…'**
  String get undoing;

  /// No description provided for @packDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" deleted'**
  String packDeleted(String title);

  /// No description provided for @deletingPack.
  ///
  /// In en, this message translates to:
  /// **'Deleting pack…'**
  String get deletingPack;

  /// No description provided for @safetyCopies.
  ///
  /// In en, this message translates to:
  /// **'Safety copies'**
  String get safetyCopies;

  /// No description provided for @safetyCopiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Made automatically before a pack update, a pack deletion or a restore. The last 3 are kept.'**
  String get safetyCopiesDescription;

  /// No description provided for @noSafetyCopies.
  ///
  /// In en, this message translates to:
  /// **'No safety copies yet'**
  String get noSafetyCopies;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String restoreFailed(String error);

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup'**
  String get autoBackup;

  /// No description provided for @autoBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Back up automatically once a day when the app closes'**
  String get autoBackupDescription;

  /// No description provided for @backupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get backupFolder;

  /// No description provided for @appStorageDefault.
  ///
  /// In en, this message translates to:
  /// **'App storage (default)'**
  String get appStorageDefault;

  /// No description provided for @chooseAutoBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose auto-backup folder'**
  String get chooseAutoBackupFolder;

  /// No description provided for @cannotWriteToFolder.
  ///
  /// In en, this message translates to:
  /// **'The app can\'t write to that folder. Keeping the current one.'**
  String get cannotWriteToFolder;

  /// No description provided for @keepLast.
  ///
  /// In en, this message translates to:
  /// **'Keep last'**
  String get keepLast;

  /// No description provided for @backupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 backup} other{{count} backups}}'**
  String backupsCount(int count);

  /// No description provided for @restoreFromAutoBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Restore from auto-backup folder'**
  String get restoreFromAutoBackupFolder;

  /// No description provided for @autoBackupNoBackupYet.
  ///
  /// In en, this message translates to:
  /// **'Backs up once a day when the app closes. No backup yet.'**
  String get autoBackupNoBackupYet;

  /// No description provided for @autoBackupLastFailed.
  ///
  /// In en, this message translates to:
  /// **'Last auto-backup failed on {date}. It will retry when the app next closes.'**
  String autoBackupLastFailed(String date);

  /// No description provided for @lastBackupOn.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String lastBackupOn(String date);

  /// No description provided for @noBackupsFoundInFolder.
  ///
  /// In en, this message translates to:
  /// **'No backups found in folder'**
  String get noBackupsFoundInFolder;

  /// No description provided for @restoreABackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreABackup;

  /// No description provided for @fileSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String fileSizeKb(String size);

  /// No description provided for @aboutQeEdu.
  ///
  /// In en, this message translates to:
  /// **'About QE Edu'**
  String get aboutQeEdu;

  /// No description provided for @versionWithBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String versionWithBuild(String version, String build);

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Engineering certification preparation app utilizing spaced repetition.'**
  String get aboutAppDescription;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @levelN.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelN(int level);

  /// No description provided for @lifetimeXpValue.
  ///
  /// In en, this message translates to:
  /// **'{xp} Lifetime XP'**
  String lifetimeXpValue(int xp);

  /// No description provided for @lifetimeStats.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Stats'**
  String get lifetimeStats;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best Streak'**
  String get bestStreak;

  /// No description provided for @activePacks.
  ///
  /// In en, this message translates to:
  /// **'Active Packs'**
  String get activePacks;

  /// No description provided for @appFailedToStart.
  ///
  /// In en, this message translates to:
  /// **'qeEdu failed to start'**
  String get appFailedToStart;

  /// No description provided for @errorDetailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Error details copied to clipboard'**
  String get errorDetailsCopied;

  /// No description provided for @copyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy Details'**
  String get copyDetails;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement Unlocked!'**
  String get achievementUnlocked;

  /// No description provided for @awesome.
  ///
  /// In en, this message translates to:
  /// **'Awesome'**
  String get awesome;

  /// No description provided for @keepPlayingToDiscoverAchievement.
  ///
  /// In en, this message translates to:
  /// **'Keep playing to discover this achievement.'**
  String get keepPlayingToDiscoverAchievement;

  /// No description provided for @questionNote.
  ///
  /// In en, this message translates to:
  /// **'Question Note'**
  String get questionNote;

  /// No description provided for @addYourPersonalNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add your personal note here...'**
  String get addYourPersonalNoteHint;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save Note'**
  String get saveNote;

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No Notes Yet'**
  String get noNotesYet;

  /// No description provided for @noNotesYetHint.
  ///
  /// In en, this message translates to:
  /// **'Open a question in Browse Questions and tap the note icon to add your first note.'**
  String get noNotesYetHint;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @hideExplanation.
  ///
  /// In en, this message translates to:
  /// **'Hide explanation'**
  String get hideExplanation;

  /// No description provided for @showExplanation.
  ///
  /// In en, this message translates to:
  /// **'Show explanation'**
  String get showExplanation;

  /// No description provided for @sessionSummary.
  ///
  /// In en, this message translates to:
  /// **'Session Summary'**
  String get sessionSummary;

  /// No description provided for @couldNotLoadStatistics.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load statistics'**
  String get couldNotLoadStatistics;

  /// No description provided for @reviewsToday.
  ///
  /// In en, this message translates to:
  /// **'Reviews today'**
  String get reviewsToday;

  /// No description provided for @accuracy7d.
  ///
  /// In en, this message translates to:
  /// **'Accuracy (7d)'**
  String get accuracy7d;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @studyTime7d.
  ///
  /// In en, this message translates to:
  /// **'Study time (7d)'**
  String get studyTime7d;

  /// No description provided for @lifetimeXp.
  ///
  /// In en, this message translates to:
  /// **'Lifetime XP'**
  String get lifetimeXp;

  /// No description provided for @activity14Days.
  ///
  /// In en, this message translates to:
  /// **'Activity (14 days)'**
  String get activity14Days;

  /// No description provided for @dueForecast14Days.
  ///
  /// In en, this message translates to:
  /// **'Due forecast (14 days)'**
  String get dueForecast14Days;

  /// No description provided for @deepDives.
  ///
  /// In en, this message translates to:
  /// **'Deep Dives'**
  String get deepDives;

  /// No description provided for @retention.
  ///
  /// In en, this message translates to:
  /// **'Retention'**
  String get retention;

  /// No description provided for @matureVsYoungRetentionRates.
  ///
  /// In en, this message translates to:
  /// **'Mature vs young retention rates'**
  String get matureVsYoungRetentionRates;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @accuracyBreakdownByTopic.
  ///
  /// In en, this message translates to:
  /// **'Accuracy breakdown by topic'**
  String get accuracyBreakdownByTopic;

  /// No description provided for @learningVelocity.
  ///
  /// In en, this message translates to:
  /// **'Learning Velocity'**
  String get learningVelocity;

  /// No description provided for @newCardsAndMasteryRate.
  ///
  /// In en, this message translates to:
  /// **'New cards and mastery rate'**
  String get newCardsAndMasteryRate;

  /// No description provided for @heatmap.
  ///
  /// In en, this message translates to:
  /// **'Heatmap'**
  String get heatmap;

  /// No description provided for @activityOverTheLast26Weeks.
  ///
  /// In en, this message translates to:
  /// **'Activity over the last 26 weeks'**
  String get activityOverTheLast26Weeks;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @historyOfCompletedSessions.
  ///
  /// In en, this message translates to:
  /// **'History of completed sessions'**
  String get historyOfCompletedSessions;

  /// No description provided for @durationMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String durationMinutesShort(int minutes);

  /// No description provided for @durationHoursMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String durationHoursMinutesShort(int hours, int minutes);

  /// No description provided for @matureRetentionInterval.
  ///
  /// In en, this message translates to:
  /// **'Mature Retention (interval ≥ 7d)'**
  String get matureRetentionInterval;

  /// No description provided for @youngRetentionInterval.
  ///
  /// In en, this message translates to:
  /// **'Young Retention (interval < 7d)'**
  String get youngRetentionInterval;

  /// No description provided for @insufficientData.
  ///
  /// In en, this message translates to:
  /// **'Insufficient data'**
  String get insufficientData;

  /// No description provided for @comparison.
  ///
  /// In en, this message translates to:
  /// **'Comparison'**
  String get comparison;

  /// No description provided for @mature.
  ///
  /// In en, this message translates to:
  /// **'Mature'**
  String get mature;

  /// No description provided for @young.
  ///
  /// In en, this message translates to:
  /// **'Young'**
  String get young;

  /// No description provided for @topicAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Topic Accuracy'**
  String get topicAccuracy;

  /// No description provided for @needAtLeast5ReviewsPerTopic.
  ///
  /// In en, this message translates to:
  /// **'Need at least 5 reviews per topic to show accuracy.'**
  String get needAtLeast5ReviewsPerTopic;

  /// No description provided for @newCardsPerDay30Days.
  ///
  /// In en, this message translates to:
  /// **'New cards per day (30 days)'**
  String get newCardsPerDay30Days;

  /// No description provided for @masteredPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Mastered per week'**
  String get masteredPerWeek;

  /// No description provided for @newCardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String newCardsCount(int count);

  /// No description provided for @masteredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} mastered'**
  String masteredCount(int count);

  /// No description provided for @activityHeatmap.
  ///
  /// In en, this message translates to:
  /// **'Activity Heatmap'**
  String get activityHeatmap;

  /// No description provided for @last26Weeks.
  ///
  /// In en, this message translates to:
  /// **'Last 26 Weeks'**
  String get last26Weeks;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMonShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWedShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFriShort;

  /// No description provided for @heatmapLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get heatmapLess;

  /// No description provided for @heatmapMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get heatmapMore;

  /// No description provided for @reviewsOnDate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review on {date}} other{{count} reviews on {date}}}'**
  String reviewsOnDate(int count, String date);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @inDaysShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 day} other{+{count} days}}'**
  String inDaysShort(int count);

  /// No description provided for @dueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String dueCount(int count);

  /// No description provided for @sessionsHistory.
  ///
  /// In en, this message translates to:
  /// **'Sessions History'**
  String get sessionsHistory;

  /// No description provided for @noSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No Sessions Yet'**
  String get noSessionsYet;

  /// No description provided for @completedStudySessionsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Completed study sessions will appear here.'**
  String get completedStudySessionsWillAppearHere;

  /// No description provided for @xpGainedBadge.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpGainedBadge(int xp);

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get wrong;

  /// No description provided for @correctOutOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total} correct'**
  String correctOutOfTotal(int correct, int total);

  /// No description provided for @xpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP Earned'**
  String get xpEarned;

  /// No description provided for @streakMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Streak Multiplier x{multiplier}'**
  String streakMultiplier(String multiplier);

  /// No description provided for @levelUpNowLevel.
  ///
  /// In en, this message translates to:
  /// **'Level Up! You are now Level {level}'**
  String levelUpNowLevel(int level);

  /// No description provided for @reviewQuestionsAndAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Questions & Answers'**
  String get reviewQuestionsAndAnswers;

  /// No description provided for @filterAllCount.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String filterAllCount(int count);

  /// No description provided for @filterIncorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Incorrect ({count})'**
  String filterIncorrectCount(int count);

  /// No description provided for @filterCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct ({count})'**
  String filterCorrectCount(int count);

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your Answer'**
  String get yourAnswer;

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer'**
  String get correctAnswer;

  /// No description provided for @weakPractice.
  ///
  /// In en, this message translates to:
  /// **'Weak Practice'**
  String get weakPractice;

  /// No description provided for @allWeakQuestions.
  ///
  /// In en, this message translates to:
  /// **'All weak questions'**
  String get allWeakQuestions;

  /// No description provided for @selectedPackTopic.
  ///
  /// In en, this message translates to:
  /// **'Selected pack/topic'**
  String get selectedPackTopic;

  /// No description provided for @sessionScope.
  ///
  /// In en, this message translates to:
  /// **'Scope: {scope}'**
  String sessionScope(String scope);

  /// No description provided for @singleRunNoRepeats.
  ///
  /// In en, this message translates to:
  /// **'Single Run (No Repeats)'**
  String get singleRunNoRepeats;

  /// No description provided for @singleRunNoRepeatsDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask each question once without SRS re-queuing'**
  String get singleRunNoRepeatsDescription;

  /// No description provided for @sessionModeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Review'**
  String get sessionModeDaily;

  /// No description provided for @sessionModeWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak Focus'**
  String get sessionModeWeak;

  /// No description provided for @sessionModeNew.
  ///
  /// In en, this message translates to:
  /// **'New Cards'**
  String get sessionModeNew;

  /// No description provided for @sessionModeChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get sessionModeChapter;

  /// No description provided for @sessionModeCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get sessionModeCollection;

  /// No description provided for @durationSecondsShort.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String durationSecondsShort(int seconds);

  /// No description provided for @durationMinutesSecondsShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String durationMinutesSecondsShort(int minutes, int seconds);

  /// No description provided for @achievementGroupConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get achievementGroupConsistency;

  /// No description provided for @achievementGroupVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get achievementGroupVolume;

  /// No description provided for @achievementGroupMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get achievementGroupMastery;

  /// No description provided for @achievementGroupCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get achievementGroupCollection;

  /// No description provided for @achievementFirstStepsName.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get achievementFirstStepsName;

  /// No description provided for @achievementFirstStepsDescription.
  ///
  /// In en, this message translates to:
  /// **'Finish your first session'**
  String get achievementFirstStepsDescription;

  /// No description provided for @achievementStreak7Name.
  ///
  /// In en, this message translates to:
  /// **'Week One'**
  String get achievementStreak7Name;

  /// No description provided for @achievementStreak7Description.
  ///
  /// In en, this message translates to:
  /// **'Reach a 7-day streak'**
  String get achievementStreak7Description;

  /// No description provided for @achievementStreak30Name.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get achievementStreak30Name;

  /// No description provided for @achievementStreak30Description.
  ///
  /// In en, this message translates to:
  /// **'Reach a 30-day streak'**
  String get achievementStreak30Description;

  /// No description provided for @achievementStreak100Name.
  ///
  /// In en, this message translates to:
  /// **'Centurion'**
  String get achievementStreak100Name;

  /// No description provided for @achievementStreak100Description.
  ///
  /// In en, this message translates to:
  /// **'Reach a 100-day streak'**
  String get achievementStreak100Description;

  /// No description provided for @achievementGoal50Name.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get achievementGoal50Name;

  /// No description provided for @achievementGoal50Description.
  ///
  /// In en, this message translates to:
  /// **'Meet your daily goal 50 times'**
  String get achievementGoal50Description;

  /// No description provided for @achievementEarlyBirdName.
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get achievementEarlyBirdName;

  /// No description provided for @achievementEarlyBirdDescription.
  ///
  /// In en, this message translates to:
  /// **'Finish a session before 09:00'**
  String get achievementEarlyBirdDescription;

  /// No description provided for @achievementReviews100Name.
  ///
  /// In en, this message translates to:
  /// **'Century'**
  String get achievementReviews100Name;

  /// No description provided for @achievementReviews100Description.
  ///
  /// In en, this message translates to:
  /// **'Complete 100 reviews'**
  String get achievementReviews100Description;

  /// No description provided for @achievementReviews1000Name.
  ///
  /// In en, this message translates to:
  /// **'Grinder'**
  String get achievementReviews1000Name;

  /// No description provided for @achievementReviews1000Description.
  ///
  /// In en, this message translates to:
  /// **'Complete 1,000 reviews'**
  String get achievementReviews1000Description;

  /// No description provided for @achievementReviews10000Name.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get achievementReviews10000Name;

  /// No description provided for @achievementReviews10000Description.
  ///
  /// In en, this message translates to:
  /// **'Complete 10,000 reviews'**
  String get achievementReviews10000Description;

  /// No description provided for @achievementPerfect20Name.
  ///
  /// In en, this message translates to:
  /// **'Flawless'**
  String get achievementPerfect20Name;

  /// No description provided for @achievementPerfect20Description.
  ///
  /// In en, this message translates to:
  /// **'100% correct in a 20+ question session'**
  String get achievementPerfect20Description;

  /// No description provided for @achievementXp10000Name.
  ///
  /// In en, this message translates to:
  /// **'XP Collector'**
  String get achievementXp10000Name;

  /// No description provided for @achievementXp10000Description.
  ///
  /// In en, this message translates to:
  /// **'Earn 10,000 XP'**
  String get achievementXp10000Description;

  /// No description provided for @achievementMastered50Name.
  ///
  /// In en, this message translates to:
  /// **'Solid Ground'**
  String get achievementMastered50Name;

  /// No description provided for @achievementMastered50Description.
  ///
  /// In en, this message translates to:
  /// **'Master 50 questions'**
  String get achievementMastered50Description;

  /// No description provided for @achievementMastered500Name.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get achievementMastered500Name;

  /// No description provided for @achievementMastered500Description.
  ///
  /// In en, this message translates to:
  /// **'Master 500 questions'**
  String get achievementMastered500Description;

  /// No description provided for @achievementComeback25Name.
  ///
  /// In en, this message translates to:
  /// **'Comeback'**
  String get achievementComeback25Name;

  /// No description provided for @achievementComeback25Description.
  ///
  /// In en, this message translates to:
  /// **'Cure 25 weak questions'**
  String get achievementComeback25Description;

  /// No description provided for @achievementTopicMasterName.
  ///
  /// In en, this message translates to:
  /// **'Topic Master'**
  String get achievementTopicMasterName;

  /// No description provided for @achievementTopicMasterDescription.
  ///
  /// In en, this message translates to:
  /// **'Fully master one topic'**
  String get achievementTopicMasterDescription;

  /// No description provided for @achievementPackCompleteName.
  ///
  /// In en, this message translates to:
  /// **'Pack Complete'**
  String get achievementPackCompleteName;

  /// No description provided for @achievementPackCompleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Fully master one pack'**
  String get achievementPackCompleteDescription;

  /// No description provided for @achievementFirstImportName.
  ///
  /// In en, this message translates to:
  /// **'Librarian'**
  String get achievementFirstImportName;

  /// No description provided for @achievementFirstImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Import your first pack'**
  String get achievementFirstImportDescription;

  /// No description provided for @achievementPacks5Name.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get achievementPacks5Name;

  /// No description provided for @achievementPacks5Description.
  ///
  /// In en, this message translates to:
  /// **'Have 5 active packs'**
  String get achievementPacks5Description;

  /// No description provided for @achievementExplorerName.
  ///
  /// In en, this message translates to:
  /// **'Explorer'**
  String get achievementExplorerName;

  /// No description provided for @achievementExplorerDescription.
  ///
  /// In en, this message translates to:
  /// **'Use Search, Browser, and Stats'**
  String get achievementExplorerDescription;

  /// No description provided for @notifReadyToLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to learn?'**
  String get notifReadyToLearnTitle;

  /// No description provided for @notifDueQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} question ready} other{{count} questions ready}} · ~{minutes} min'**
  String notifDueQuestionsBody(int count, int minutes);

  /// No description provided for @notifDueQuestionsWithWeakBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} question ready} other{{count} questions ready}} · ~{minutes} min (including {weakCount, plural, one{{weakCount} weak} other{{weakCount} weak}})'**
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount);

  /// No description provided for @notifNewMaterialBody.
  ///
  /// In en, this message translates to:
  /// **'Time to learn something new'**
  String get notifNewMaterialBody;

  /// No description provided for @notifDailySessionWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily session is waiting'**
  String get notifDailySessionWaitingBody;

  /// No description provided for @notifStreakAtRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak at risk!'**
  String get notifStreakAtRiskTitle;

  /// No description provided for @notifStreakAtRiskBody.
  ///
  /// In en, this message translates to:
  /// **'Day {streak} of your streak — {remaining, plural, one{{remaining} review} other{{remaining} reviews}} to keep it'**
  String notifStreakAtRiskBody(int streak, int remaining);

  /// No description provided for @notifWeeklySummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Check out how you did this week!'**
  String get notifWeeklySummaryBody;

  /// No description provided for @notifDailyRemindersChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily study reminders'**
  String get notifDailyRemindersChannelDescription;

  /// No description provided for @notifStreakAlertsChannelName.
  ///
  /// In en, this message translates to:
  /// **'Streak Alerts'**
  String get notifStreakAlertsChannelName;

  /// No description provided for @notifStreakAlertsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts to protect your streak'**
  String get notifStreakAlertsChannelDescription;

  /// No description provided for @notifWeeklySummaryChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Weekly progress summary'**
  String get notifWeeklySummaryChannelDescription;

  /// No description provided for @fewerQuestions.
  ///
  /// In en, this message translates to:
  /// **'Fewer questions'**
  String get fewerQuestions;

  /// No description provided for @moreQuestions.
  ///
  /// In en, this message translates to:
  /// **'More questions'**
  String get moreQuestions;

  /// No description provided for @deleteNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteNamed(String name);

  /// No description provided for @deleteCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'The questions stay in your packs.'**
  String get deleteCollectionHint;

  /// No description provided for @deleteExamHint.
  ///
  /// In en, this message translates to:
  /// **'Your packs and progress stay.'**
  String get deleteExamHint;

  /// No description provided for @yourPicturesAndVideos.
  ///
  /// In en, this message translates to:
  /// **'Your pictures and videos'**
  String get yourPicturesAndVideos;

  /// No description provided for @yourMediaHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see them. They stay when the pack is updated.'**
  String get yourMediaHint;

  /// No description provided for @addPictureOrVideo.
  ///
  /// In en, this message translates to:
  /// **'Add picture or video'**
  String get addPictureOrVideo;

  /// No description provided for @withTheQuestion.
  ///
  /// In en, this message translates to:
  /// **'With the question'**
  String get withTheQuestion;

  /// No description provided for @withTheExplanation.
  ///
  /// In en, this message translates to:
  /// **'With the explanation'**
  String get withTheExplanation;

  /// No description provided for @deleteMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this picture or video?'**
  String get deleteMediaTitle;

  /// No description provided for @deleteMediaHint.
  ///
  /// In en, this message translates to:
  /// **'The question stays.'**
  String get deleteMediaHint;

  /// No description provided for @pictureOpenFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Picture, open full screen'**
  String get pictureOpenFullScreen;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @playVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get playVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get pauseVideo;

  /// No description provided for @mediaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Missing, or this phone can’t show it'**
  String get mediaUnavailable;

  /// No description provided for @mediaUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This file type isn’t supported. Use PNG, JPEG, GIF, WebP, MP4 or WebM.'**
  String get mediaUnsupported;

  /// No description provided for @mediaTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Too large. Pictures can take up to 20 MB, videos up to 100 MB.'**
  String get mediaTooLarge;

  /// No description provided for @mediaDamaged.
  ///
  /// In en, this message translates to:
  /// **'This picture is damaged, or this phone can’t read it.'**
  String get mediaDamaged;

  /// No description provided for @mediaNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added: {error}'**
  String mediaNotAdded(String error);

  /// No description provided for @importFileTypes.
  ///
  /// In en, this message translates to:
  /// **'A CSV file, or a zip with the CSV and its pictures and videos'**
  String get importFileTypes;

  /// No description provided for @addWord.
  ///
  /// In en, this message translates to:
  /// **'Add word'**
  String get addWord;

  /// No description provided for @editWord.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get editWord;

  /// No description provided for @chapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter'**
  String get chapter;

  /// No description provided for @chooseChapter.
  ///
  /// In en, this message translates to:
  /// **'Choose a chapter'**
  String get chooseChapter;

  /// No description provided for @word.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get word;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @optionalFields.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalFields;

  /// No description provided for @wrongAnswersHint.
  ///
  /// In en, this message translates to:
  /// **'Wrong answers you leave empty are borrowed from other questions of this pack.'**
  String get wrongAnswersHint;

  /// No description provided for @wrongAnswerNumber.
  ///
  /// In en, this message translates to:
  /// **'Wrong answer {number}'**
  String wrongAnswerNumber(int number);

  /// No description provided for @wrongAnswerIsRight.
  ///
  /// In en, this message translates to:
  /// **'This is the right answer'**
  String get wrongAnswerIsRight;

  /// No description provided for @wrongAnswerNeeded.
  ///
  /// In en, this message translates to:
  /// **'This pack has no answers to borrow yet. Enter at least one wrong answer.'**
  String get wrongAnswerNeeded;

  /// No description provided for @otherChoicesHint.
  ///
  /// In en, this message translates to:
  /// **'A session adds wrong answers from other questions of this pack.'**
  String get otherChoicesHint;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @wordAdded.
  ///
  /// In en, this message translates to:
  /// **'“{word}” added to {chapter}'**
  String wordAdded(String word, String chapter);

  /// No description provided for @addedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get addedByYou;

  /// No description provided for @deleteWordHint.
  ///
  /// In en, this message translates to:
  /// **'Its progress and note are deleted too.'**
  String get deleteWordHint;

  /// No description provided for @discardWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get discardWordTitle;

  /// No description provided for @discardWordHint.
  ///
  /// In en, this message translates to:
  /// **'What you typed will be lost.'**
  String get discardWordHint;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get discard;

  /// No description provided for @editQuestion.
  ///
  /// In en, this message translates to:
  /// **'Edit question'**
  String get editQuestion;

  /// No description provided for @editQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Your changes stay when the pack is updated.'**
  String get editQuestionHint;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @answerLetter.
  ///
  /// In en, this message translates to:
  /// **'Answer {letter}'**
  String answerLetter(String letter);

  /// No description provided for @addAnswer.
  ///
  /// In en, this message translates to:
  /// **'Add answer'**
  String get addAnswer;

  /// No description provided for @markRightAnswer.
  ///
  /// In en, this message translates to:
  /// **'Mark the right answer. Empty answers are left out.'**
  String get markRightAnswer;

  /// No description provided for @markRightAnswers.
  ///
  /// In en, this message translates to:
  /// **'Mark every right answer. Empty answers are left out.'**
  String get markRightAnswers;

  /// No description provided for @rightAnswerNeeded.
  ///
  /// In en, this message translates to:
  /// **'Mark the right answer.'**
  String get rightAnswerNeeded;

  /// No description provided for @rightAndWrongNeeded.
  ///
  /// In en, this message translates to:
  /// **'Mark at least one right answer and leave at least one wrong.'**
  String get rightAndWrongNeeded;

  /// No description provided for @twoAnswersNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter at least two answers.'**
  String get twoAnswersNeeded;

  /// No description provided for @answersMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'Two answers are the same.'**
  String get answersMustDiffer;

  /// No description provided for @editedByYou.
  ///
  /// In en, this message translates to:
  /// **'Edited by you'**
  String get editedByYou;

  /// No description provided for @restoreOriginal.
  ///
  /// In en, this message translates to:
  /// **'Restore original'**
  String get restoreOriginal;

  /// No description provided for @restoreOriginalTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore the original question?'**
  String get restoreOriginalTitle;

  /// No description provided for @restoreOriginalHint.
  ///
  /// In en, this message translates to:
  /// **'The pack’s version replaces your changes. Your progress stays.'**
  String get restoreOriginalHint;

  /// No description provided for @listenToWord.
  ///
  /// In en, this message translates to:
  /// **'Listen to “{word}”'**
  String listenToWord(String word);

  /// No description provided for @noEnglishVoice.
  ///
  /// In en, this message translates to:
  /// **'This phone has no English voice it can use now.'**
  String get noEnglishVoice;

  /// No description provided for @noBritishVoice.
  ///
  /// In en, this message translates to:
  /// **'This phone has no British voice, so you hear another English accent.'**
  String get noBritishVoice;

  /// No description provided for @mediaVolumeIsOff.
  ///
  /// In en, this message translates to:
  /// **'The media volume is off. Turn it up to listen.'**
  String get mediaVolumeIsOff;

  /// No description provided for @wordNotSaid.
  ///
  /// In en, this message translates to:
  /// **'It couldn’t be played. Try again.'**
  String get wordNotSaid;

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice settings'**
  String get voiceSettings;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @noVoiceForLanguage.
  ///
  /// In en, this message translates to:
  /// **'This phone has no voice for this language it can use now.'**
  String get noVoiceForLanguage;

  /// No description provided for @packsYouStudy.
  ///
  /// In en, this message translates to:
  /// **'Packs you study'**
  String get packsYouStudy;

  /// No description provided for @packsYouStudyCount.
  ///
  /// In en, this message translates to:
  /// **'{studied} of {total}'**
  String packsYouStudyCount(int studied, int total);

  /// No description provided for @packsYouStudyHint.
  ///
  /// In en, this message translates to:
  /// **'Switch a pack off to pause it. Your progress stays, and its reviews wait until you switch it on again.'**
  String get packsYouStudyHint;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @allPacksPaused.
  ///
  /// In en, this message translates to:
  /// **'All packs are paused'**
  String get allPacksPaused;

  /// No description provided for @choosePacks.
  ///
  /// In en, this message translates to:
  /// **'Choose packs'**
  String get choosePacks;

  /// No description provided for @packSwitchNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The change couldn’t be saved. Try again.'**
  String get packSwitchNotSaved;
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
      <String>['ar', 'de', 'en', 'es', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
