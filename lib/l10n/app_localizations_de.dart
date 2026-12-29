// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get home => 'Startseite';

  @override
  String get library => 'Bibliothek';

  @override
  String get stats => 'Statistiken';

  @override
  String get profile => 'Profil';

  @override
  String get importContent => 'Inhalt importieren';

  @override
  String get startOver => 'Von vorne beginnen';

  @override
  String get pickQecsvFile => 'Paketdatei auswählen';

  @override
  String get parsingAndValidating => 'Wird analysiert und validiert...';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get updatePack => 'Paket aktualisieren';

  @override
  String updateAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Fragen',
      one: '1 neue Frage',
    );
    return '$_temp0';
  }

  @override
  String updateChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geänderte Fragen',
      one: '1 geänderte Frage',
    );
    return '$_temp0';
  }

  @override
  String updateRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entfernte Fragen',
      one: '1 entfernte Frage',
    );
    return '$_temp0';
  }

  @override
  String get updateNoChanges =>
      'Die Fragen sind dieselben wie im installierten Paket.';

  @override
  String get updateKeepsProgress =>
      'Dein Fortschritt, deine Notizen, Sterne und bearbeiteten Fragen bleiben erhalten. Entfernte Fragen werden ausgeblendet und kommen mit ihrem Fortschritt zurück, wenn eine spätere Version sie enthält.';

  @override
  String get updateFileIsOlder =>
      'Diese Datei ist älter als das installierte Paket.';

  @override
  String get perfectNoErrorsOrWarnings =>
      'Perfekt! Keine Fehler oder Warnungen.';

  @override
  String get import => 'Importieren';

  @override
  String get writingToDatabase => 'Wird in die Datenbank geschrieben...';

  @override
  String get goToLibrary => 'Zur Bibliothek';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get next => 'Weiter';

  @override
  String get includeNewQuestions => 'Neue Fragen einbeziehen';

  @override
  String get startPractice => 'Übung starten';

  @override
  String get customPractice => 'Benutzerdefinierte Übung';

  @override
  String get deletePack => 'Paket löschen?';

  @override
  String get delete => 'Löschen';

  @override
  String get clear => 'Leeren';

  @override
  String get applyFilters => 'Filter anwenden';

  @override
  String get noActivePacks => 'Keine aktiven Pakete.';

  @override
  String get openSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String get leaveSession => 'Sitzung beenden?';

  @override
  String get progressOnAnsweredQuestionsIsSaved =>
      'Fortschritt bei beantworteten Fragen wird gespeichert.';

  @override
  String get keepLearning => 'Weiterlernen';

  @override
  String get leave => 'Verlassen';

  @override
  String get allCaughtUp => 'Alles erledigt!';

  @override
  String get backToHome => 'Zurück zur Startseite';

  @override
  String get errorNoQuestionFound => 'Fehler: Keine Frage gefunden.';

  @override
  String get tryTheSamplePack => 'Beispielpaket ausprobieren';

  @override
  String get practiceWeak => 'Schwächen üben';

  @override
  String get sessionComplete => 'Sitzung abgeschlossen';

  @override
  String get noQuestionsFound => 'Keine Fragen gefunden';

  @override
  String get noQuestionsMatchTheFilters =>
      'Keine Fragen entsprechen den Filtern';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get setDailyGoal => 'Tagesziel festlegen';

  @override
  String get gentleLearningSteps => 'Sanfte Lernschritte';

  @override
  String get fewerRepetitionsBeforeGraduation =>
      'Weniger Wiederholungen bis zum Abschluss';

  @override
  String get dailyReminders => 'Tägliche Erinnerungen';

  @override
  String get remindersWhenReviewsAreDue =>
      'Erinnerungen wenn Wiederholungen fällig sind';

  @override
  String get notificationPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert';

  @override
  String get reminderTime => 'Erinnerungszeit';

  @override
  String get streakAtRisk => 'Serie in Gefahr';

  @override
  String get remindersOnTime => 'Pünktliche Erinnerungen';

  @override
  String get remindersOnTimeAllowed =>
      'Erinnerungen kommen zur eingestellten Minute';

  @override
  String get remindersOnTimeHint =>
      'Android darf Erinnerungen bis zu eine Stunde später senden. Tippe hier, damit QeEdu pünktlich sein darf.';

  @override
  String get alertWhenYouMightLoseYourStreak =>
      'Warnung wenn deine Serie gefährdet ist';

  @override
  String get weeklySummary => 'Wochenzusammenfassung';

  @override
  String get progressReportEverySunday => 'Fortschrittsbericht jeden Sonntag';

  @override
  String get themeMode => 'Design';

  @override
  String get system => 'System';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get reduceMotion => 'Bewegung reduzieren';

  @override
  String get createBackup => 'Sicherung erstellen';

  @override
  String get saveYourProgressAndSettingsToAQebackupFile =>
      'Speichere deinen Fortschritt und deine Einstellungen in einer .qebackup-Datei';

  @override
  String get saveBackupToPhone => 'Auf diesem Handy speichern';

  @override
  String get shareBackup => 'Teilen';

  @override
  String get shareBackupDescription =>
      'Die Sicherung mit einer anderen App senden';

  @override
  String get backupShared => 'Sicherung übergeben';

  @override
  String backupSavedIn(String folder) {
    return 'Sicherung gespeichert in $folder';
  }

  @override
  String get restoreBackup => 'Sicherung wiederherstellen';

  @override
  String get restoreProgressFromAQebackupFileRequiresRestart =>
      'Fortschritt aus .qebackup-Datei wiederherstellen (Neustart erforderlich)';

  @override
  String get restoreBackup2 => 'Aus Sicherung wiederherstellen';

  @override
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed =>
      'Dies überschreibt deinen gesamten Fortschritt und deine Einstellungen dauerhaft. Die App wird nach der Wiederherstellung neu gestartet. Fortfahren?';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get restoreSuccessful => 'Wiederherstellung erfolgreich';

  @override
  String get pleaseRestartTheAppToApplyTheRestoredData =>
      'Bitte starte die App neu, um die wiederhergestellten Daten anzuwenden';

  @override
  String get restartApp => 'App neu starten';

  @override
  String get about => 'Über die App';

  @override
  String get noData => 'Keine Daten';

  @override
  String get noActivityDataYet => 'Noch keine Aktivitätsdaten';

  @override
  String get noForecastData => 'Keine Prognosedaten';

  @override
  String get generatePackWithAi => 'Paket mit KI erstellen';

  @override
  String get promptCopiedToClipboard => 'Prompt in die Zwischenablage kopiert';

  @override
  String get copyPrompt => 'Prompt kopieren';

  @override
  String get createYourOwnStudyPacks => 'Eigene Lernpakete erstellen';

  @override
  String get aiPromptStepCopy =>
      'Kopiere den Prompt mit der Schaltfläche unten.';

  @override
  String get aiPromptStepPaste =>
      'Füge ihn zusammen mit deinem Buchkapitel oder Lerntext in dein bevorzugtes KI-Modell (ChatGPT, Claude, Gemini) ein.';

  @override
  String get aiPromptStepSave => 'Speichere die Ausgabe der KI als .csv-Datei.';

  @override
  String get aiPromptStepImport => 'Importiere die Datei in die Bibliothek.';

  @override
  String get canonicalPrompt => 'Standard-Prompt';

  @override
  String get newCollection => 'Neue Sammlung';

  @override
  String get certifications => 'Zertifizierungen';

  @override
  String get packs => 'Pakete';

  @override
  String get collections => 'Sammlungen';

  @override
  String get searchPacks => 'Pakete durchsuchen';

  @override
  String get noPacksInstalled => 'Keine Pakete installiert';

  @override
  String get noPacksInstalledHint =>
      'Tippe auf die Schaltfläche unten, um ein CSV-Paket zu importieren.';

  @override
  String get noPacksMatchYourSearch => 'Keine Pakete entsprechen deiner Suche.';

  @override
  String errorWithDetails(String error) {
    return 'Fehler: $error';
  }

  @override
  String get uncategorized => 'Ohne Kategorie';

  @override
  String get renamePack => 'Paket umbenennen';

  @override
  String get packTitle => 'Pakettitel';

  @override
  String get save => 'Speichern';

  @override
  String get practiceAll => 'Alles üben';

  @override
  String get browseQuestions => 'Fragen durchsuchen';

  @override
  String get myNotes => 'Meine Notizen';

  @override
  String get chapters => 'Kapitel';

  @override
  String get noChaptersFound => 'Keine Kapitel gefunden.';

  @override
  String chapterStatsLine(int count, String mastery, int weak) {
    return '$count Fragen • $mastery% beherrscht • $weak schwach';
  }

  @override
  String errorLoadingChapters(String error) {
    return 'Fehler beim Laden der Kapitel: $error';
  }

  @override
  String get loading => 'Wird geladen...';

  @override
  String get error => 'Fehler';

  @override
  String deletePackConfirmation(String title) {
    return 'Möchtest du „$title“ wirklich löschen? Alle zugehörigen Fragen und der Fortschritt werden entfernt.';
  }

  @override
  String get chapterDetail => 'Kapiteldetails';

  @override
  String get chapterNotFound => 'Kapitel nicht gefunden';

  @override
  String get packNotFound => 'Paket nicht gefunden';

  @override
  String get packNotFoundHint => 'Es wurde vielleicht gelöscht.';

  @override
  String get chapterIntro => 'Kapiteleinführung';

  @override
  String get summary => 'Zusammenfassung';

  @override
  String get keyPoints => 'Kernpunkte';

  @override
  String get whyEssential => 'Warum wichtig';

  @override
  String get statistics => 'Statistik';

  @override
  String get totalQuestions => 'Fragen gesamt';

  @override
  String get dueForReview => 'Zur Wiederholung fällig';

  @override
  String get weak => 'Schwach';

  @override
  String get mastered => 'Beherrscht';

  @override
  String get notAvailable => 'k. A.';

  @override
  String get accuracy => 'Genauigkeit';

  @override
  String get practiceThisChapter => 'Dieses Kapitel üben';

  @override
  String get practiceWeakInThisChapter =>
      'Schwache Fragen dieses Kapitels üben';

  @override
  String get questions => 'Fragen';

  @override
  String get filterQuestions => 'Fragen filtern';

  @override
  String get topic => 'Thema';

  @override
  String chapterAndQuestion(int chapter, int question) {
    return 'Kapitel $chapter, Frage $question';
  }

  @override
  String get questionTypeSingle => 'Eine Antwort';

  @override
  String get questionTypeMulti => 'Mehrere Antworten';

  @override
  String get questionTypeTrueFalse => 'Wahr oder falsch';

  @override
  String get questionType => 'Fragetyp';

  @override
  String get rename => 'Umbenennen';

  @override
  String packQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '1 Frage',
    );
    return '$_temp0';
  }

  @override
  String importedOn(String date) {
    return 'Importiert: $date';
  }

  @override
  String questionPreviewTitle(String uid) {
    return 'Vorschau: $uid';
  }

  @override
  String get starred => 'Markierte';

  @override
  String get removeFromStarred => 'Aus Markierten entfernen';

  @override
  String get addToStarred => 'Zu Markierten hinzufügen';

  @override
  String get explanation => 'Erklärung';

  @override
  String get emptyCollection => 'Leere Sammlung';

  @override
  String get emptyOwnCollectionHint =>
      'Öffne eine Frage unter „Fragen durchsuchen“ und tippe auf das Lesezeichen, um sie hier hinzuzufügen.';

  @override
  String get addToCollection => 'Zur Sammlung hinzufügen';

  @override
  String get emptyCollectionHint =>
      'Markiere eine Frage unter „Fragen durchsuchen“ mit einem Stern, um sie hier hinzuzufügen.';

  @override
  String get practice => 'Üben';

  @override
  String get noCollectionsYet => 'Noch keine Sammlungen';

  @override
  String get noCollectionsYetHint =>
      'Tippe bei einer Frage auf den Stern, um sie zu den Markierten hinzuzufügen, oder erstelle unten eine neue Sammlung.';

  @override
  String collectionQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '1 Frage',
    );
    return '$_temp0';
  }

  @override
  String get collectionName => 'Name der Sammlung';

  @override
  String get create => 'Erstellen';

  @override
  String get manageCollection => 'Umbenennen oder löschen';

  @override
  String get renameCollection => 'Sammlung umbenennen';

  @override
  String get noCertificationsYet => 'Noch keine Zertifizierungen';

  @override
  String get noCertificationsYetHint =>
      'Lege ein Prüfungsdatum fest und verknüpfe Pakete, damit Bibliothek und Start deinen Fortschritt zeigen.';

  @override
  String get certificationNoExamDate => 'Kein Prüfungsdatum';

  @override
  String certificationDaysToExam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage bis zur Prüfung',
      one: '1 Tag bis zur Prüfung',
    );
    return '$_temp0';
  }

  @override
  String get certificationExamPassed => 'Prüfungsdatum verstrichen';

  @override
  String get newCertification => 'Neue Zertifizierung';

  @override
  String get name => 'Name';

  @override
  String get noExamDate => 'Kein Prüfungsdatum';

  @override
  String examOnDate(String date) {
    return 'Prüfung: $date';
  }

  @override
  String get certificationExamToday => 'Prüfung heute';

  @override
  String get removeExamDate => 'Prüfungsdatum entfernen';

  @override
  String get linkedPacks => 'Verknüpfte Pakete';

  @override
  String get searchQuestionsHint => 'Fragen suchen...';

  @override
  String get searchLibrary => 'Bibliothek durchsuchen';

  @override
  String get searchLibraryHint =>
      'Gib einen Suchbegriff ein, um alle Fragen zu durchsuchen.';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get noResultsHint => 'Versuche, deine Suchanfrage anzupassen.';

  @override
  String failedToReadFile(String error) {
    return 'Datei konnte nicht gelesen werden: $error';
  }

  @override
  String failedToLoadSample(String error) {
    return 'Beispiel konnte nicht geladen werden: $error';
  }

  @override
  String importFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get pasteCsvText => 'CSV-Text einfügen';

  @override
  String get pasteQecsvDataHint => 'QE-CSV-Daten hier einfügen...';

  @override
  String get parseText => 'Text analysieren';

  @override
  String get packAlreadyExists => 'Paket existiert bereits';

  @override
  String existingVersion(String version) {
    return 'Vorhandene Version: $version';
  }

  @override
  String importVersion(String version) {
    return 'Importversion: $version';
  }

  @override
  String get validationReport => 'Prüfbericht';

  @override
  String foundQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen gefunden.',
      one: '1 Frage gefunden.',
    );
    return '$_temp0';
  }

  @override
  String get importSuccessful => 'Import erfolgreich!';

  @override
  String get saving => 'Wird gespeichert…';

  @override
  String get noExplanationProvided => 'Keine Erklärung vorhanden.';

  @override
  String referenceLabel(String reference) {
    return 'Quelle: $reference';
  }

  @override
  String get noScheduledReviews => 'Keine geplanten Wiederholungen';

  @override
  String get allScheduledReviewsDone =>
      'Du hast alle geplanten SRS-Wiederholungen erledigt.';

  @override
  String get startExtraPractice => 'Zusätzlich üben';

  @override
  String sessionLearnedOfTotal(int learned, int total) {
    return '$learned / $total';
  }

  @override
  String sessionToRepeat(int count) {
    return '$count zu wiederholen';
  }

  @override
  String get optionCorrectAnswer => 'Richtige Antwort';

  @override
  String get optionYourAnswer => 'Deine Antwort';

  @override
  String get optionYourAnswerCorrect => 'Deine Antwort · richtig';

  @override
  String get goodMorning => 'Guten Morgen';

  @override
  String get goodAfternoon => 'Guten Tag';

  @override
  String get goodEvening => 'Guten Abend';

  @override
  String get couldNotLoadYourProgress =>
      'Fortschritt konnte nicht geladen werden';

  @override
  String get couldNotLoadYourProfile => 'Profil konnte nicht geladen werden';

  @override
  String get yourDataIsSafeTryAgain =>
      'Deine Daten sind sicher. Versuche es erneut.';

  @override
  String get answerNotSaved =>
      'Deine Antwort konnte nicht gespeichert werden. Prüfe den freien Speicherplatz.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get noPacksYet => 'Noch keine Pakete';

  @override
  String get importYourFirstPackHint =>
      'Importiere dein erstes Karteikartenpaket, um mit dem Lernen zu beginnen.';

  @override
  String get importPack => 'Paket importieren';

  @override
  String get examCountdownToday => 'heute';

  @override
  String examCountdownDays(int count) {
    return '$count T';
  }

  @override
  String get streakSaved => 'Serie gerettet!';

  @override
  String get streakFreezeUsedYesterday =>
      'Gestern wurde ein Serienschutz verwendet.';

  @override
  String get activeSession => 'Aktive Sitzung';

  @override
  String get youHaveASessionInProgress => 'Du hast eine laufende Sitzung.';

  @override
  String get continueAction => 'Fortsetzen';

  @override
  String weakQuestionsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count schwache Fragen brauchen Aufmerksamkeit',
      one: '1 schwache Frage braucht Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get achievements => 'Erfolge';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get trophyRoom => 'Trophäenraum';

  @override
  String get seeYourLearningMilestones => 'Sieh dir deine Lernmeilensteine an';

  @override
  String get continueLearning => 'Weiterlernen';

  @override
  String get continueSession => 'Sitzung fortsetzen';

  @override
  String get startDailySession => 'Tägliche Sitzung starten';

  @override
  String get goalCompletePracticeMore => 'Ziel erreicht – weiter üben?';

  @override
  String get allCaughtUpShort => 'Alles erledigt';

  @override
  String reviewsProgress(int done, int goal) {
    return '$done / $goal Wiederholungen';
  }

  @override
  String xpEarnedToday(int xp) {
    return '+$xp XP heute';
  }

  @override
  String get dueNow => 'Jetzt fällig';

  @override
  String get newLabel => 'Neu';

  @override
  String get settings => 'Einstellungen';

  @override
  String get accountAndProgression => 'Konto & Fortschritt';

  @override
  String reviewsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wiederholungen/Tag',
      one: '1 Wiederholung/Tag',
    );
    return '$_temp0';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wiederholungen',
      one: '1 Wiederholung',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'Lernen';

  @override
  String get newQuestionsPerDay => 'Neue Fragen pro Tag';

  @override
  String perDayValue(int count) {
    return '$count/Tag';
  }

  @override
  String get sessionSize => 'Sitzungsgröße';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen',
      one: '1 Frage',
    );
    return '$_temp0';
  }

  @override
  String get hesitationThreshold => 'Zögerschwelle';

  @override
  String secondsValue(int count) {
    return '$count s';
  }

  @override
  String get fastAnswerThreshold => 'Schwelle für schnelle Antworten';

  @override
  String get maximumInterval => 'Maximales Intervall';

  @override
  String get noLimit => 'Unbegrenzt';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get weakQuestionInjection => 'Anteil schwacher Fragen';

  @override
  String percentValue(int count) {
    return '$count %';
  }

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get appearance => 'Darstellung';

  @override
  String get systemAndData => 'System & Daten';

  @override
  String backupFailed(String error) {
    return 'Sicherung fehlgeschlagen: $error';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get undoUpdate => 'Aktualisierung rückgängig machen';

  @override
  String get restoring => 'Wird wiederhergestellt…';

  @override
  String get undoing => 'Wird rückgängig gemacht…';

  @override
  String packDeleted(String title) {
    return '„$title“ gelöscht';
  }

  @override
  String get deletingPack => 'Paket wird gelöscht…';

  @override
  String get safetyCopies => 'Sicherheitskopien';

  @override
  String get safetyCopiesDescription =>
      'Werden automatisch vor dem Aktualisieren oder Löschen eines Pakets und vor einer Wiederherstellung erstellt. Die letzten 3 bleiben erhalten.';

  @override
  String get noSafetyCopies => 'Noch keine Sicherheitskopien';

  @override
  String restoreFailed(String error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get autoBackup => 'Automatische Sicherung';

  @override
  String get autoBackupDescription =>
      'Einmal täglich beim Schließen der App automatisch sichern';

  @override
  String get backupFolder => 'Sicherungsordner';

  @override
  String get appStorageDefault => 'App-Speicher (Standard)';

  @override
  String get chooseAutoBackupFolder =>
      'Ordner für automatische Sicherung wählen';

  @override
  String get cannotWriteToFolder =>
      'Die App kann nicht in diesen Ordner schreiben. Der aktuelle bleibt erhalten.';

  @override
  String get keepLast => 'Letzte behalten';

  @override
  String backupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sicherungen',
      one: '1 Sicherung',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromAutoBackupFolder =>
      'Aus Ordner für automatische Sicherung wiederherstellen';

  @override
  String get autoBackupNoBackupYet =>
      'Sichert einmal täglich beim Schließen der App. Noch keine Sicherung.';

  @override
  String autoBackupLastFailed(String date) {
    return 'Die letzte automatische Sicherung ist am $date fehlgeschlagen. Sie wird beim nächsten Schließen der App erneut versucht.';
  }

  @override
  String lastBackupOn(String date) {
    return 'Letzte Sicherung: $date';
  }

  @override
  String get noBackupsFoundInFolder => 'Keine Sicherungen im Ordner gefunden';

  @override
  String get restoreABackup => 'Sicherung wiederherstellen';

  @override
  String fileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String get aboutQeEdu => 'Über QE Edu';

  @override
  String versionWithBuild(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutAppDescription =>
      'App zur Vorbereitung auf Ingenieurzertifizierungen mit verteilter Wiederholung.';

  @override
  String get myProfile => 'Mein Profil';

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String lifetimeXpValue(int xp) {
    return '$xp XP insgesamt';
  }

  @override
  String get lifetimeStats => 'Gesamtstatistik';

  @override
  String get reviews => 'Wiederholungen';

  @override
  String get bestStreak => 'Beste Serie';

  @override
  String get activePacks => 'Aktive Pakete';

  @override
  String get appFailedToStart => 'qeEdu konnte nicht gestartet werden';

  @override
  String get errorDetailsCopied =>
      'Fehlerdetails in die Zwischenablage kopiert';

  @override
  String get copyDetails => 'Details kopieren';

  @override
  String get achievementUnlocked => 'Erfolg freigeschaltet!';

  @override
  String get awesome => 'Super';

  @override
  String get keepPlayingToDiscoverAchievement =>
      'Lerne weiter, um diesen Erfolg zu entdecken.';

  @override
  String get questionNote => 'Notiz zur Frage';

  @override
  String get addYourPersonalNoteHint =>
      'Füge hier deine persönliche Notiz hinzu...';

  @override
  String get saveNote => 'Notiz speichern';

  @override
  String get noNotesYet => 'Noch keine Notizen';

  @override
  String get noNotesYetHint =>
      'Öffne eine Frage unter „Fragen durchsuchen“ und tippe auf das Notizsymbol, um deine erste Notiz hinzuzufügen.';

  @override
  String get editNote => 'Notiz bearbeiten';

  @override
  String get hideExplanation => 'Erklärung ausblenden';

  @override
  String get showExplanation => 'Erklärung anzeigen';

  @override
  String get sessionSummary => 'Sitzungsübersicht';

  @override
  String get couldNotLoadStatistics => 'Statistik konnte nicht geladen werden';

  @override
  String get reviewsToday => 'Wiederholungen heute';

  @override
  String get accuracy7d => 'Genauigkeit (7 T.)';

  @override
  String get currentStreak => 'Aktuelle Serie';

  @override
  String get studyTime7d => 'Lernzeit (7 T.)';

  @override
  String get lifetimeXp => 'XP gesamt';

  @override
  String get activity14Days => 'Aktivität (14 Tage)';

  @override
  String get dueForecast14Days => 'Fälligkeitsprognose (14 Tage)';

  @override
  String get deepDives => 'Detailanalysen';

  @override
  String get retention => 'Behaltensrate';

  @override
  String get matureVsYoungRetentionRates =>
      'Behaltensrate: reife vs. junge Karten';

  @override
  String get topics => 'Themen';

  @override
  String get accuracyBreakdownByTopic => 'Genauigkeit nach Thema';

  @override
  String get learningVelocity => 'Lerntempo';

  @override
  String get newCardsAndMasteryRate => 'Neue Karten und Meisterungsrate';

  @override
  String get heatmap => 'Heatmap';

  @override
  String get activityOverTheLast26Weeks => 'Aktivität der letzten 26 Wochen';

  @override
  String get sessions => 'Sitzungen';

  @override
  String get historyOfCompletedSessions => 'Verlauf abgeschlossener Sitzungen';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get matureRetentionInterval =>
      'Reife Behaltensrate (Intervall ≥ 7 T.)';

  @override
  String get youngRetentionInterval => 'Junge Behaltensrate (Intervall < 7 T.)';

  @override
  String get insufficientData => 'Nicht genügend Daten';

  @override
  String get comparison => 'Vergleich';

  @override
  String get mature => 'Reif';

  @override
  String get young => 'Jung';

  @override
  String get topicAccuracy => 'Genauigkeit nach Thema';

  @override
  String get needAtLeast5ReviewsPerTopic =>
      'Für die Genauigkeit sind mindestens 5 Wiederholungen pro Thema nötig.';

  @override
  String get newCardsPerDay30Days => 'Neue Karten pro Tag (30 Tage)';

  @override
  String get masteredPerWeek => 'Gemeistert pro Woche';

  @override
  String newCardsCount(int count) {
    return '$count neu';
  }

  @override
  String masteredCount(int count) {
    return '$count gemeistert';
  }

  @override
  String get activityHeatmap => 'Aktivitäts-Heatmap';

  @override
  String get last26Weeks => 'Letzte 26 Wochen';

  @override
  String get weekdayMonShort => 'Mo';

  @override
  String get weekdayWedShort => 'Mi';

  @override
  String get weekdayFriShort => 'Fr';

  @override
  String get heatmapLess => 'Weniger';

  @override
  String get heatmapMore => 'Mehr';

  @override
  String reviewsOnDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wiederholungen am $date',
      one: '1 Wiederholung am $date',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Heute';

  @override
  String inDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count Tage',
      one: '+1 Tag',
    );
    return '$_temp0';
  }

  @override
  String dueCount(int count) {
    return '$count fällig';
  }

  @override
  String get sessionsHistory => 'Sitzungsverlauf';

  @override
  String get noSessionsYet => 'Noch keine Sitzungen';

  @override
  String get completedStudySessionsWillAppearHere =>
      'Abgeschlossene Lernsitzungen erscheinen hier.';

  @override
  String xpGainedBadge(int xp) {
    return '+$xp XP';
  }

  @override
  String get correct => 'Richtig';

  @override
  String get wrong => 'Falsch';

  @override
  String correctOutOfTotal(int correct, int total) {
    return '$correct / $total richtig';
  }

  @override
  String get xpEarned => 'Erhaltene XP';

  @override
  String streakMultiplier(String multiplier) {
    return 'Serien-Multiplikator x$multiplier';
  }

  @override
  String levelUpNowLevel(int level) {
    return 'Level-Up! Du bist jetzt Level $level';
  }

  @override
  String get reviewQuestionsAndAnswers => 'Fragen & Antworten durchgehen';

  @override
  String filterAllCount(int count) {
    return 'Alle ($count)';
  }

  @override
  String filterIncorrectCount(int count) {
    return 'Falsch ($count)';
  }

  @override
  String filterCorrectCount(int count) {
    return 'Richtig ($count)';
  }

  @override
  String get yourAnswer => 'Deine Antwort';

  @override
  String get correctAnswer => 'Richtige Antwort';

  @override
  String get weakPractice => 'Schwächen üben';

  @override
  String get allWeakQuestions => 'Alle schwachen Fragen';

  @override
  String get selectedPackTopic => 'Ausgewähltes Paket/Thema';

  @override
  String sessionScope(String scope) {
    return 'Umfang: $scope';
  }

  @override
  String get singleRunNoRepeats => 'Einzeldurchlauf (ohne Wiederholungen)';

  @override
  String get singleRunNoRepeatsDescription =>
      'Jede Frage einmal stellen, ohne erneutes Einreihen durch SRS';

  @override
  String get sessionModeDaily => 'Tägliche Wiederholung';

  @override
  String get sessionModeWeak => 'Schwächen-Fokus';

  @override
  String get sessionModeNew => 'Neue Karten';

  @override
  String get sessionModeChapter => 'Kapitel';

  @override
  String get sessionModeCollection => 'Sammlung';

  @override
  String durationSecondsShort(int seconds) {
    return '$seconds Sek.';
  }

  @override
  String durationMinutesSecondsShort(int minutes, int seconds) {
    return '$minutes Min. $seconds Sek.';
  }

  @override
  String get achievementGroupConsistency => 'Beständigkeit';

  @override
  String get achievementGroupVolume => 'Umfang';

  @override
  String get achievementGroupMastery => 'Meisterschaft';

  @override
  String get achievementGroupCollection => 'Sammlung';

  @override
  String get achievementFirstStepsName => 'Erste Schritte';

  @override
  String get achievementFirstStepsDescription =>
      'Schließe deine erste Sitzung ab';

  @override
  String get achievementStreak7Name => 'Erste Woche';

  @override
  String get achievementStreak7Description => 'Erreiche eine Serie von 7 Tagen';

  @override
  String get achievementStreak30Name => 'Monatlich';

  @override
  String get achievementStreak30Description =>
      'Erreiche eine Serie von 30 Tagen';

  @override
  String get achievementStreak100Name => 'Zenturio';

  @override
  String get achievementStreak100Description =>
      'Erreiche eine Serie von 100 Tagen';

  @override
  String get achievementGoal50Name => 'Stammgast';

  @override
  String get achievementGoal50Description => 'Erreiche dein Tagesziel 50-mal';

  @override
  String get achievementEarlyBirdName => 'Frühaufsteher';

  @override
  String get achievementEarlyBirdDescription =>
      'Schließe eine Sitzung vor 09:00 Uhr ab';

  @override
  String get achievementReviews100Name => 'Hunderter';

  @override
  String get achievementReviews100Description =>
      'Absolviere 100 Wiederholungen';

  @override
  String get achievementReviews1000Name => 'Arbeitstier';

  @override
  String get achievementReviews1000Description =>
      'Absolviere 1.000 Wiederholungen';

  @override
  String get achievementReviews10000Name => 'Maschine';

  @override
  String get achievementReviews10000Description =>
      'Absolviere 10.000 Wiederholungen';

  @override
  String get achievementPerfect20Name => 'Makellos';

  @override
  String get achievementPerfect20Description =>
      '100 % richtig in einer Sitzung mit 20+ Fragen';

  @override
  String get achievementXp10000Name => 'XP-Sammler';

  @override
  String get achievementXp10000Description => 'Sammle 10.000 XP';

  @override
  String get achievementMastered50Name => 'Fester Boden';

  @override
  String get achievementMastered50Description => 'Meistere 50 Fragen';

  @override
  String get achievementMastered500Name => 'Fels';

  @override
  String get achievementMastered500Description => 'Meistere 500 Fragen';

  @override
  String get achievementComeback25Name => 'Comeback';

  @override
  String get achievementComeback25Description => 'Behebe 25 schwache Fragen';

  @override
  String get achievementTopicMasterName => 'Themenmeister';

  @override
  String get achievementTopicMasterDescription =>
      'Meistere ein Thema vollständig';

  @override
  String get achievementPackCompleteName => 'Paket gemeistert';

  @override
  String get achievementPackCompleteDescription =>
      'Meistere ein Paket vollständig';

  @override
  String get achievementFirstImportName => 'Bibliothekar';

  @override
  String get achievementFirstImportDescription =>
      'Importiere dein erstes Paket';

  @override
  String get achievementPacks5Name => 'Sammler';

  @override
  String get achievementPacks5Description => 'Habe 5 aktive Pakete';

  @override
  String get achievementExplorerName => 'Entdecker';

  @override
  String get achievementExplorerDescription =>
      'Nutze Suche, Fragenübersicht und Statistiken';

  @override
  String get notifReadyToLearnTitle => 'Bereit zum Lernen?';

  @override
  String notifDueQuestionsBody(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen bereit',
      one: '$count Frage bereit',
    );
    return '$_temp0 · ~$minutes Min.';
  }

  @override
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen bereit',
      one: '$count Frage bereit',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weakCount,
      locale: localeName,
      other: '$weakCount schwache',
      one: '$weakCount schwache',
    );
    return '$_temp0 · ~$minutes Min. (davon $_temp1)';
  }

  @override
  String get notifNewMaterialBody => 'Zeit, etwas Neues zu lernen';

  @override
  String get notifDailySessionWaitingBody => 'Deine tägliche Sitzung wartet';

  @override
  String get notifStreakAtRiskTitle => 'Serie in Gefahr!';

  @override
  String notifStreakAtRiskBody(int streak, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining Wiederholungen',
      one: '$remaining Wiederholung',
    );
    return 'Tag $streak deiner Serie – noch $_temp0, um sie zu halten';
  }

  @override
  String get notifWeeklySummaryBody =>
      'Sieh dir an, wie deine Woche gelaufen ist!';

  @override
  String get notifDailyRemindersChannelDescription =>
      'Tägliche Lernerinnerungen';

  @override
  String get notifStreakAlertsChannelName => 'Serien-Warnungen';

  @override
  String get notifStreakAlertsChannelDescription =>
      'Warnungen, damit deine Serie erhalten bleibt';

  @override
  String get notifWeeklySummaryChannelDescription =>
      'Wöchentliche Fortschrittsübersicht';

  @override
  String get fewerQuestions => 'Weniger Fragen';

  @override
  String get moreQuestions => 'Mehr Fragen';

  @override
  String deleteNamed(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteCollectionHint => 'Die Fragen bleiben in deinen Paketen.';

  @override
  String get deleteExamHint =>
      'Deine Pakete und dein Fortschritt bleiben erhalten.';

  @override
  String get yourPicturesAndVideos => 'Deine Bilder und Videos';

  @override
  String get yourMediaHint =>
      'Nur du siehst sie. Sie bleiben, auch wenn das Paket aktualisiert wird.';

  @override
  String get addPictureOrVideo => 'Bild oder Video hinzufügen';

  @override
  String get withTheQuestion => 'Bei der Frage';

  @override
  String get withTheExplanation => 'Bei der Erklärung';

  @override
  String get deleteMediaTitle => 'Dieses Bild oder Video löschen?';

  @override
  String get deleteMediaHint => 'Die Frage bleibt.';

  @override
  String get pictureOpenFullScreen => 'Bild, im Vollbild öffnen';

  @override
  String get fullScreen => 'Vollbild';

  @override
  String get playVideo => 'Video abspielen';

  @override
  String get pauseVideo => 'Video anhalten';

  @override
  String get mediaUnavailable =>
      'Fehlt oder kann auf diesem Telefon nicht angezeigt werden';

  @override
  String get mediaUnsupported =>
      'Dieser Dateityp wird nicht unterstützt. Verwende PNG, JPEG, GIF, WebP, MP4 oder WebM.';

  @override
  String get mediaTooLarge =>
      'Zu groß. Bilder dürfen bis zu 20 MB groß sein, Videos bis zu 100 MB.';

  @override
  String get mediaDamaged =>
      'Dieses Bild ist beschädigt oder kann auf diesem Telefon nicht gelesen werden.';

  @override
  String mediaNotAdded(String error) {
    return 'Nicht hinzugefügt: $error';
  }

  @override
  String get importFileTypes =>
      'Eine CSV-Datei oder ein ZIP mit der CSV und ihren Bildern und Videos';

  @override
  String get addWord => 'Wort hinzufügen';

  @override
  String get editWord => 'Wort bearbeiten';

  @override
  String get chapter => 'Kapitel';

  @override
  String get chooseChapter => 'Kapitel auswählen';

  @override
  String get word => 'Wort';

  @override
  String get answer => 'Antwort';

  @override
  String get fieldRequired => 'Pflichtfeld';

  @override
  String get optionalFields => 'Optional';

  @override
  String get wrongAnswersHint =>
      'Leere falsche Antworten werden aus anderen Fragen dieses Pakets übernommen.';

  @override
  String wrongAnswerNumber(int number) {
    return 'Falsche Antwort $number';
  }

  @override
  String get wrongAnswerIsRight => 'Das ist die richtige Antwort';

  @override
  String get wrongAnswerNeeded =>
      'Dieses Paket hat noch keine passenden Antworten. Gib mindestens eine falsche ein.';

  @override
  String get otherChoicesHint =>
      'In einer Sitzung kommen falsche Antworten aus anderen Fragen dieses Pakets dazu.';

  @override
  String get reference => 'Quelle';

  @override
  String wordAdded(String word, String chapter) {
    return '„$word“ hinzugefügt: $chapter';
  }

  @override
  String get addedByYou => 'Von dir hinzugefügt';

  @override
  String get deleteWordHint =>
      'Fortschritt und Notiz werden ebenfalls gelöscht.';

  @override
  String get discardWordTitle => 'Ohne Speichern verlassen?';

  @override
  String get discardWordHint => 'Deine Eingaben gehen verloren.';

  @override
  String get discard => 'Verlassen';

  @override
  String get editQuestion => 'Frage bearbeiten';

  @override
  String get editQuestionHint =>
      'Deine Änderungen bleiben, auch wenn das Paket aktualisiert wird.';

  @override
  String get question => 'Frage';

  @override
  String answerLetter(String letter) {
    return 'Antwort $letter';
  }

  @override
  String get addAnswer => 'Antwort hinzufügen';

  @override
  String get markRightAnswer =>
      'Markiere die richtige Antwort. Leere Antworten entfallen.';

  @override
  String get markRightAnswers =>
      'Markiere alle richtigen Antworten. Leere Antworten entfallen.';

  @override
  String get rightAnswerNeeded => 'Markiere die richtige Antwort.';

  @override
  String get rightAndWrongNeeded =>
      'Mindestens eine Antwort muss richtig und eine falsch sein.';

  @override
  String get twoAnswersNeeded => 'Gib mindestens zwei Antworten ein.';

  @override
  String get answersMustDiffer => 'Zwei Antworten sind gleich.';

  @override
  String get editedByYou => 'Von dir bearbeitet';

  @override
  String get restoreOriginal => 'Original wiederherstellen';

  @override
  String get restoreOriginalTitle => 'Ursprüngliche Frage wiederherstellen?';

  @override
  String get restoreOriginalHint =>
      'Die Fassung des Pakets ersetzt deine Änderungen. Dein Fortschritt bleibt.';

  @override
  String listenToWord(String word) {
    return '„$word“ anhören';
  }

  @override
  String get noEnglishVoice =>
      'Dieses Handy hat gerade keine nutzbare englische Stimme.';

  @override
  String get noBritishVoice =>
      'Dieses Handy hat keine britische Stimme, daher hörst du einen anderen englischen Akzent.';

  @override
  String get mediaVolumeIsOff =>
      'Die Medienlautstärke ist aus. Erhöhe sie zum Anhören.';

  @override
  String get wordNotSaid =>
      'Das konnte nicht abgespielt werden. Versuche es noch einmal.';

  @override
  String get voiceSettings => 'Stimmeinstellungen';

  @override
  String get listen => 'Anhören';

  @override
  String get stopListening => 'Stopp';

  @override
  String get noVoiceForLanguage =>
      'Dieses Handy hat gerade keine nutzbare Stimme für diese Sprache.';

  @override
  String get packsYouStudy => 'Pakete, die du lernst';

  @override
  String packsYouStudyCount(int studied, int total) {
    return '$studied von $total';
  }

  @override
  String get packsYouStudyHint =>
      'Schalte ein Paket aus, um es zu pausieren. Dein Fortschritt bleibt, und seine Wiederholungen warten, bis du es wieder einschaltest.';

  @override
  String get paused => 'Pausiert';

  @override
  String get allPacksPaused => 'Alle Pakete sind pausiert';

  @override
  String get choosePacks => 'Pakete auswählen';

  @override
  String get packSwitchNotSaved =>
      'Die Änderung konnte nicht gespeichert werden. Versuch es noch einmal.';
}
