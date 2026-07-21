import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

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

  /// No description provided for @dragDropQecsvHere.
  ///
  /// In en, this message translates to:
  /// **'Drag & Drop QE-CSV Here'**
  String get dragDropQecsvHere;

  /// No description provided for @pickQecsvFile.
  ///
  /// In en, this message translates to:
  /// **'Pick QE-CSV File'**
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

  /// No description provided for @overwrite.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get overwrite;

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

  /// No description provided for @thisIsAQepanelItHasACustomBackgroundColorAndSmallBorderRadius.
  ///
  /// In en, this message translates to:
  /// **'thisIsAQepanelItHasACustomBackgroundColorAndSmallBorderRadius'**
  String get thisIsAQepanelItHasACustomBackgroundColorAndSmallBorderRadius;

  /// No description provided for @thisContentIsRevealedWhenExpanded.
  ///
  /// In en, this message translates to:
  /// **'thisContentIsRevealedWhenExpanded'**
  String get thisContentIsRevealedWhenExpanded;

  /// No description provided for @one.
  ///
  /// In en, this message translates to:
  /// **'one'**
  String get one;

  /// No description provided for @two.
  ///
  /// In en, this message translates to:
  /// **'two'**
  String get two;

  /// No description provided for @tryTheSamplePack.
  ///
  /// In en, this message translates to:
  /// **'tryTheSamplePack'**
  String get tryTheSamplePack;

  /// No description provided for @practiceWeak.
  ///
  /// In en, this message translates to:
  /// **'practiceWeak'**
  String get practiceWeak;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'sessionComplete'**
  String get sessionComplete;

  /// No description provided for @noQuestionsFound.
  ///
  /// In en, this message translates to:
  /// **'noQuestionsFound'**
  String get noQuestionsFound;

  /// No description provided for @noQuestionsMatchTheFilters.
  ///
  /// In en, this message translates to:
  /// **'noQuestionsMatchTheFilters'**
  String get noQuestionsMatchTheFilters;

  /// No description provided for @dailyGoal.
  ///
  /// In en, this message translates to:
  /// **'dailyGoal'**
  String get dailyGoal;

  /// No description provided for @setDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'setDailyGoal'**
  String get setDailyGoal;

  /// No description provided for @gentleLearningSteps.
  ///
  /// In en, this message translates to:
  /// **'gentleLearningSteps'**
  String get gentleLearningSteps;

  /// No description provided for @fewerRepetitionsBeforeGraduation.
  ///
  /// In en, this message translates to:
  /// **'fewerRepetitionsBeforeGraduation'**
  String get fewerRepetitionsBeforeGraduation;

  /// No description provided for @dailyReminders.
  ///
  /// In en, this message translates to:
  /// **'dailyReminders'**
  String get dailyReminders;

  /// No description provided for @remindersWhenReviewsAreDue.
  ///
  /// In en, this message translates to:
  /// **'remindersWhenReviewsAreDue'**
  String get remindersWhenReviewsAreDue;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'notificationPermissionDenied'**
  String get notificationPermissionDenied;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'reminderTime'**
  String get reminderTime;

  /// No description provided for @streakAtRisk.
  ///
  /// In en, this message translates to:
  /// **'streakAtRisk'**
  String get streakAtRisk;

  /// No description provided for @alertWhenYouMightLoseYourStreak.
  ///
  /// In en, this message translates to:
  /// **'alertWhenYouMightLoseYourStreak'**
  String get alertWhenYouMightLoseYourStreak;

  /// No description provided for @weeklySummary.
  ///
  /// In en, this message translates to:
  /// **'weeklySummary'**
  String get weeklySummary;

  /// No description provided for @progressReportEverySunday.
  ///
  /// In en, this message translates to:
  /// **'progressReportEverySunday'**
  String get progressReportEverySunday;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'themeMode'**
  String get themeMode;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'dark'**
  String get dark;

  /// No description provided for @reduceMotion.
  ///
  /// In en, this message translates to:
  /// **'reduceMotion'**
  String get reduceMotion;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'createBackup'**
  String get createBackup;

  /// No description provided for @saveYourProgressAndSettingsToAQebackupFile.
  ///
  /// In en, this message translates to:
  /// **'saveYourProgressAndSettingsToAQebackupFile'**
  String get saveYourProgressAndSettingsToAQebackupFile;

  /// No description provided for @backupSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'backupSavedSuccessfully'**
  String get backupSavedSuccessfully;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'restoreBackup'**
  String get restoreBackup;

  /// No description provided for @restoreProgressFromAQebackupFileRequiresRestart.
  ///
  /// In en, this message translates to:
  /// **'restoreProgressFromAQebackupFileRequiresRestart'**
  String get restoreProgressFromAQebackupFileRequiresRestart;

  /// No description provided for @restoreBackup2.
  ///
  /// In en, this message translates to:
  /// **'restoreBackup2'**
  String get restoreBackup2;

  /// No description provided for @thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed.
  ///
  /// In en, this message translates to:
  /// **'thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed'**
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'restore'**
  String get restore;

  /// No description provided for @restoreSuccessful.
  ///
  /// In en, this message translates to:
  /// **'restoreSuccessful'**
  String get restoreSuccessful;

  /// No description provided for @pleaseRestartTheAppToApplyTheRestoredData.
  ///
  /// In en, this message translates to:
  /// **'pleaseRestartTheAppToApplyTheRestoredData'**
  String get pleaseRestartTheAppToApplyTheRestoredData;

  /// No description provided for @exitApp.
  ///
  /// In en, this message translates to:
  /// **'exitApp'**
  String get exitApp;

  /// No description provided for @replayOnboarding.
  ///
  /// In en, this message translates to:
  /// **'replayOnboarding'**
  String get replayOnboarding;

  /// No description provided for @viewTheIntroductoryScreensAgain.
  ///
  /// In en, this message translates to:
  /// **'viewTheIntroductoryScreensAgain'**
  String get viewTheIntroductoryScreensAgain;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'about'**
  String get about;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'noData'**
  String get noData;

  /// No description provided for @noActivityDataYet.
  ///
  /// In en, this message translates to:
  /// **'noActivityDataYet'**
  String get noActivityDataYet;

  /// No description provided for @noForecastData.
  ///
  /// In en, this message translates to:
  /// **'noForecastData'**
  String get noForecastData;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
