// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get home => 'Главная';

  @override
  String get library => 'Библиотека';

  @override
  String get stats => 'Статистика';

  @override
  String get profile => 'Профиль';

  @override
  String get importContent => 'Импорт контента';

  @override
  String get startOver => 'Начать заново';

  @override
  String get pickQecsvFile => 'Выбрать файл набора';

  @override
  String get parsingAndValidating => 'Разбор и проверка...';

  @override
  String get cancel => 'Отмена';

  @override
  String get updatePack => 'Обновить набор';

  @override
  String updateAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового вопроса',
      many: '$count новых вопросов',
      few: '$count новых вопроса',
      one: '$count новый вопрос',
    );
    return '$_temp0';
  }

  @override
  String updateChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменённого вопроса',
      many: '$count изменённых вопросов',
      few: '$count изменённых вопроса',
      one: '$count изменённый вопрос',
    );
    return '$_temp0';
  }

  @override
  String updateRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count удалённого вопроса',
      many: '$count удалённых вопросов',
      few: '$count удалённых вопроса',
      one: '$count удалённый вопрос',
    );
    return '$_temp0';
  }

  @override
  String get updateNoChanges => 'Вопросы такие же, как в установленном наборе.';

  @override
  String get updateKeepsProgress =>
      'Прогресс, заметки, избранное и изменённые вами вопросы сохранятся. Удалённые вопросы будут скрыты и вернутся вместе с прогрессом, если появятся в новой версии.';

  @override
  String get updateFileIsOlder => 'Этот файл старее установленного набора.';

  @override
  String get perfectNoErrorsOrWarnings =>
      'Отлично! Нет ошибок или предупреждений.';

  @override
  String get import => 'Импорт';

  @override
  String get writingToDatabase => 'Запись в базу данных...';

  @override
  String get goToLibrary => 'Перейти в библиотеку';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get next => 'Далее';

  @override
  String get includeNewQuestions => 'Включить новые вопросы';

  @override
  String get startPractice => 'Начать практику';

  @override
  String get customPractice => 'Своя практика';

  @override
  String get deletePack => 'Удалить набор?';

  @override
  String get delete => 'Удалить';

  @override
  String get clear => 'Очистить';

  @override
  String get applyFilters => 'Применить фильтры';

  @override
  String get noActivePacks => 'Нет активных наборов.';

  @override
  String get openSourceLicenses => 'Лицензии с открытым исходным кодом';

  @override
  String get leaveSession => 'Выйти из сессии?';

  @override
  String get progressOnAnsweredQuestionsIsSaved =>
      'Прогресс по отвеченным вопросам сохранён.';

  @override
  String get keepLearning => 'Продолжить обучение';

  @override
  String get leave => 'Выйти';

  @override
  String get allCaughtUp => 'Всё в порядке!';

  @override
  String get backToHome => 'На главную';

  @override
  String get errorNoQuestionFound => 'Ошибка: вопрос не найден.';

  @override
  String get tryTheSamplePack => 'Попробуйте образец набора';

  @override
  String get practiceWeak => 'Отработка слабых';

  @override
  String get sessionComplete => 'Сессия завершена';

  @override
  String get noQuestionsFound => 'Вопросы не найдены';

  @override
  String get noQuestionsMatchTheFilters => 'Нет вопросов по выбранным фильтрам';

  @override
  String get dailyGoal => 'Ежедневная цель';

  @override
  String get setDailyGoal => 'Установить ежедневную цель';

  @override
  String get gentleLearningSteps => 'Мягкие шаги обучения';

  @override
  String get fewerRepetitionsBeforeGraduation =>
      'Меньше повторений до завершения курса';

  @override
  String get dailyReminders => 'Ежедневные напоминания';

  @override
  String get remindersWhenReviewsAreDue =>
      'Напоминания, когда подходит время повторения';

  @override
  String get notificationPermissionDenied =>
      'Разрешение на уведомления отклонено';

  @override
  String get reminderTime => 'Время напоминания';

  @override
  String get streakAtRisk => 'Серия под угрозой';

  @override
  String get remindersOnTime => 'Напоминания вовремя';

  @override
  String get remindersOnTimeAllowed => 'Напоминания приходят в заданную минуту';

  @override
  String get remindersOnTimeHint =>
      'Android может присылать напоминания с опозданием до часа. Нажмите, чтобы разрешить QeEdu присылать их вовремя.';

  @override
  String get alertWhenYouMightLoseYourStreak =>
      'Предупреждение при риске потери серии';

  @override
  String get weeklySummary => 'Еженедельный отчёт';

  @override
  String get progressReportEverySunday =>
      'Отчёт о прогрессе каждое воскресенье';

  @override
  String get themeMode => 'Тема';

  @override
  String get system => 'Системная';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get reduceMotion => 'Уменьшить анимацию';

  @override
  String get createBackup => 'Создать резервную копию';

  @override
  String get saveYourProgressAndSettingsToAQebackupFile =>
      'Сохраните прогресс и настройки в файл .qebackup';

  @override
  String get saveBackupToPhone => 'Сохранить на этом телефоне';

  @override
  String get shareBackup => 'Поделиться';

  @override
  String get shareBackupDescription =>
      'Отправить копию через другое приложение';

  @override
  String get backupShared => 'Резервная копия передана';

  @override
  String backupSavedIn(String folder) {
    return 'Резервная копия сохранена в $folder';
  }

  @override
  String get restoreBackup => 'Восстановить резервную копию';

  @override
  String get restoreProgressFromAQebackupFileRequiresRestart =>
      'Восстановить прогресс из файла .qebackup (требуется перезапуск)';

  @override
  String get restoreBackup2 => 'Восстановить из резервной копии';

  @override
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed =>
      'Это навсегда перезапишет весь прогресс и настройки. После восстановления приложение перезапустится. Продолжить?';

  @override
  String get restore => 'Восстановить';

  @override
  String get restoreSuccessful => 'Восстановление выполнено';

  @override
  String get pleaseRestartTheAppToApplyTheRestoredData =>
      'Перезапустите приложение для применения восстановленных данных';

  @override
  String get restartApp => 'Перезапустить приложение';

  @override
  String get about => 'О приложении';

  @override
  String get noData => 'Нет данных';

  @override
  String get noActivityDataYet => 'Данных об активности пока нет';

  @override
  String get noForecastData => 'Данных прогноза нет';

  @override
  String get generatePackWithAi => 'Создать набор с ИИ';

  @override
  String get promptCopiedToClipboard => 'Промпт скопирован в буфер обмена';

  @override
  String get copyPrompt => 'Копировать промпт';

  @override
  String get createYourOwnStudyPacks => 'Создавайте собственные учебные наборы';

  @override
  String get aiPromptStepCopy => 'Скопируйте промпт кнопкой ниже.';

  @override
  String get aiPromptStepPaste =>
      'Вставьте его в любимую ИИ-модель (ChatGPT, Claude, Gemini) вместе с главой книги или учебным текстом.';

  @override
  String get aiPromptStepSave => 'Сохраните ответ ИИ в файл .csv.';

  @override
  String get aiPromptStepImport => 'Импортируйте файл в библиотеку.';

  @override
  String get canonicalPrompt => 'Эталонный промпт';

  @override
  String get newCollection => 'Новая коллекция';

  @override
  String get certifications => 'Сертификации';

  @override
  String get packs => 'Наборы';

  @override
  String get collections => 'Коллекции';

  @override
  String get searchPacks => 'Поиск наборов';

  @override
  String get noPacksInstalled => 'Нет установленных наборов';

  @override
  String get noPacksInstalledHint =>
      'Нажмите кнопку внизу, чтобы импортировать CSV-набор.';

  @override
  String get noPacksMatchYourSearch => 'Нет наборов, соответствующих запросу.';

  @override
  String errorWithDetails(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get uncategorized => 'Без категории';

  @override
  String get renamePack => 'Переименовать набор';

  @override
  String get packTitle => 'Название набора';

  @override
  String get save => 'Сохранить';

  @override
  String get practiceAll => 'Практиковать всё';

  @override
  String get browseQuestions => 'Просмотр вопросов';

  @override
  String get myNotes => 'Мои заметки';

  @override
  String get chapters => 'Главы';

  @override
  String get noChaptersFound => 'Главы не найдены.';

  @override
  String chapterStatsLine(int count, String mastery, int weak) {
    return '$count вопр. • освоено $mastery% • слабых: $weak';
  }

  @override
  String errorLoadingChapters(String error) {
    return 'Ошибка загрузки глав: $error';
  }

  @override
  String get loading => 'Загрузка...';

  @override
  String get error => 'Ошибка';

  @override
  String deletePackConfirmation(String title) {
    return 'Удалить «$title»? Все связанные вопросы и прогресс будут удалены.';
  }

  @override
  String get chapterDetail => 'Сведения о главе';

  @override
  String get chapterNotFound => 'Глава не найдена';

  @override
  String get packNotFound => 'Набор не найден';

  @override
  String get packNotFoundHint => 'Возможно, он был удалён.';

  @override
  String get chapterIntro => 'Введение к главе';

  @override
  String get summary => 'Краткое содержание';

  @override
  String get keyPoints => 'Ключевые моменты';

  @override
  String get whyEssential => 'Почему это важно';

  @override
  String get statistics => 'Статистика';

  @override
  String get totalQuestions => 'Всего вопросов';

  @override
  String get dueForReview => 'К повторению';

  @override
  String get weak => 'Слабые';

  @override
  String get mastered => 'Освоено';

  @override
  String get notAvailable => 'Н/Д';

  @override
  String get accuracy => 'Точность';

  @override
  String get practiceThisChapter => 'Практиковать эту главу';

  @override
  String get practiceWeakInThisChapter => 'Слабые вопросы этой главы';

  @override
  String get questions => 'Вопросы';

  @override
  String get filterQuestions => 'Фильтр вопросов';

  @override
  String get topic => 'Тема';

  @override
  String chapterAndQuestion(int chapter, int question) {
    return 'Глава $chapter, вопрос $question';
  }

  @override
  String get questionTypeSingle => 'Один ответ';

  @override
  String get questionTypeMulti => 'Несколько ответов';

  @override
  String get questionTypeTrueFalse => 'Верно или неверно';

  @override
  String get questionType => 'Тип вопроса';

  @override
  String get rename => 'Переименовать';

  @override
  String packQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса',
      many: '$count вопросов',
      few: '$count вопроса',
      one: '$count вопрос',
    );
    return '$_temp0';
  }

  @override
  String importedOn(String date) {
    return 'Импортировано: $date';
  }

  @override
  String questionPreviewTitle(String uid) {
    return 'Просмотр: $uid';
  }

  @override
  String get starred => 'Избранное';

  @override
  String get removeFromStarred => 'Убрать из избранного';

  @override
  String get addToStarred => 'Добавить в избранное';

  @override
  String get explanation => 'Объяснение';

  @override
  String get emptyCollection => 'Пустая коллекция';

  @override
  String get emptyOwnCollectionHint =>
      'Откройте вопрос в разделе «Просмотр вопросов» и нажмите значок закладки, чтобы добавить его сюда.';

  @override
  String get addToCollection => 'Добавить в коллекцию';

  @override
  String get emptyCollectionHint =>
      'Отметьте вопрос звёздочкой в разделе «Просмотр вопросов», чтобы добавить его сюда.';

  @override
  String get practice => 'Практика';

  @override
  String get noCollectionsYet => 'Коллекций пока нет';

  @override
  String get noCollectionsYetHint =>
      'Нажмите на звёздочку у любого вопроса, чтобы добавить его в избранное, или создайте новую коллекцию.';

  @override
  String collectionQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса',
      many: '$count вопросов',
      few: '$count вопроса',
      one: '$count вопрос',
    );
    return '$_temp0';
  }

  @override
  String get collectionName => 'Название коллекции';

  @override
  String get create => 'Создать';

  @override
  String get manageCollection => 'Переименовать или удалить';

  @override
  String get renameCollection => 'Переименовать коллекцию';

  @override
  String get noCertificationsYet => 'Сертификаций пока нет';

  @override
  String get noCertificationsYetHint =>
      'Укажите дату экзамена и привяжите к ней наборы, чтобы видеть прогресс в библиотеке и на главной.';

  @override
  String get certificationNoExamDate => 'Дата экзамена не задана';

  @override
  String certificationDaysToExam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня до экзамена',
      many: '$count дней до экзамена',
      few: '$count дня до экзамена',
      one: '$count день до экзамена',
    );
    return '$_temp0';
  }

  @override
  String get certificationExamPassed => 'Дата экзамена прошла';

  @override
  String get newCertification => 'Новая сертификация';

  @override
  String get name => 'Название';

  @override
  String get noExamDate => 'Без даты экзамена';

  @override
  String examOnDate(String date) {
    return 'Экзамен: $date';
  }

  @override
  String get certificationExamToday => 'Экзамен сегодня';

  @override
  String get removeExamDate => 'Убрать дату экзамена';

  @override
  String get linkedPacks => 'Привязанные наборы';

  @override
  String get searchQuestionsHint => 'Поиск вопросов...';

  @override
  String get searchLibrary => 'Поиск по библиотеке';

  @override
  String get searchLibraryHint => 'Введите запрос для поиска по всем вопросам.';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get noResultsHint => 'Попробуйте изменить запрос.';

  @override
  String failedToReadFile(String error) {
    return 'Не удалось прочитать файл: $error';
  }

  @override
  String failedToLoadSample(String error) {
    return 'Не удалось загрузить пример: $error';
  }

  @override
  String importFailed(String error) {
    return 'Ошибка импорта: $error';
  }

  @override
  String get pasteCsvText => 'Вставить текст CSV';

  @override
  String get pasteQecsvDataHint => 'Вставьте данные QE-CSV сюда...';

  @override
  String get parseText => 'Разобрать текст';

  @override
  String get packAlreadyExists => 'Набор уже существует';

  @override
  String existingVersion(String version) {
    return 'Текущая версия: $version';
  }

  @override
  String importVersion(String version) {
    return 'Импортируемая версия: $version';
  }

  @override
  String get validationReport => 'Отчёт о проверке';

  @override
  String foundQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count вопроса.',
      many: 'Найдено $count вопросов.',
      few: 'Найдено $count вопроса.',
      one: 'Найден $count вопрос.',
    );
    return '$_temp0';
  }

  @override
  String get importSuccessful => 'Импорт выполнен!';

  @override
  String get saving => 'Сохранение…';

  @override
  String get noExplanationProvided => 'Пояснение отсутствует.';

  @override
  String referenceLabel(String reference) {
    return 'Источник: $reference';
  }

  @override
  String get noScheduledReviews => 'Нет запланированных повторений';

  @override
  String get allScheduledReviewsDone =>
      'Вы выполнили все запланированные SRS-повторения.';

  @override
  String get startExtraPractice => 'Дополнительная практика';

  @override
  String sessionLearnedOfTotal(int learned, int total) {
    return '$learned / $total';
  }

  @override
  String sessionToRepeat(int count) {
    return '$count на повтор';
  }

  @override
  String get optionCorrectAnswer => 'Правильный ответ';

  @override
  String get optionYourAnswer => 'Ваш ответ';

  @override
  String get optionYourAnswerCorrect => 'Ваш ответ · верно';

  @override
  String get goodMorning => 'Доброе утро';

  @override
  String get goodAfternoon => 'Добрый день';

  @override
  String get goodEvening => 'Добрый вечер';

  @override
  String get couldNotLoadYourProgress => 'Не удалось загрузить прогресс';

  @override
  String get couldNotLoadYourProfile => 'Не удалось загрузить профиль';

  @override
  String get yourDataIsSafeTryAgain =>
      'Ваши данные в безопасности. Попробуйте ещё раз.';

  @override
  String get answerNotSaved =>
      'Не удалось сохранить ответ. Проверьте свободное место на телефоне.';

  @override
  String get retry => 'Повторить';

  @override
  String get noPacksYet => 'Наборов пока нет';

  @override
  String get importYourFirstPackHint =>
      'Импортируйте первый набор карточек, чтобы начать обучение.';

  @override
  String get importPack => 'Импортировать набор';

  @override
  String get examCountdownToday => 'сегодня';

  @override
  String examCountdownDays(int count) {
    return '$count д';
  }

  @override
  String get streakSaved => 'Серия сохранена!';

  @override
  String get streakFreezeUsedYesterday =>
      'Вчера была использована заморозка серии.';

  @override
  String get activeSession => 'Активная сессия';

  @override
  String get youHaveASessionInProgress => 'У вас есть незавершённая сессия.';

  @override
  String get continueAction => 'Продолжить';

  @override
  String weakQuestionsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слабого вопроса требуют внимания',
      many: '$count слабых вопросов требуют внимания',
      few: '$count слабых вопроса требуют внимания',
      one: '$count слабый вопрос требует внимания',
    );
    return '$_temp0';
  }

  @override
  String get achievements => 'Достижения';

  @override
  String get viewAll => 'Все';

  @override
  String get trophyRoom => 'Зал трофеев';

  @override
  String get seeYourLearningMilestones => 'Ваши учебные достижения';

  @override
  String get continueLearning => 'Продолжить обучение';

  @override
  String get continueSession => 'Продолжить сессию';

  @override
  String get startDailySession => 'Начать ежедневную сессию';

  @override
  String get goalCompletePracticeMore =>
      'Цель выполнена — ещё попрактиковаться?';

  @override
  String get allCaughtUpShort => 'Всё повторено';

  @override
  String reviewsProgress(int done, int goal) {
    return '$done / $goal повторений';
  }

  @override
  String xpEarnedToday(int xp) {
    return '+$xp XP сегодня';
  }

  @override
  String get dueNow => 'К повторению';

  @override
  String get newLabel => 'Новые';

  @override
  String get settings => 'Настройки';

  @override
  String get accountAndProgression => 'Аккаунт и прогресс';

  @override
  String reviewsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения в день',
      many: '$count повторений в день',
      few: '$count повторения в день',
      one: '$count повторение в день',
    );
    return '$_temp0';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения',
      many: '$count повторений',
      few: '$count повторения',
      one: '$count повторение',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'Обучение';

  @override
  String get newQuestionsPerDay => 'Новых вопросов в день';

  @override
  String perDayValue(int count) {
    return '$count/день';
  }

  @override
  String get sessionSize => 'Размер сессии';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса',
      many: '$count вопросов',
      few: '$count вопроса',
      one: '$count вопрос',
    );
    return '$_temp0';
  }

  @override
  String get hesitationThreshold => 'Порог колебания';

  @override
  String secondsValue(int count) {
    return '$count с';
  }

  @override
  String get fastAnswerThreshold => 'Порог быстрого ответа';

  @override
  String get maximumInterval => 'Максимальный интервал';

  @override
  String get noLimit => 'Без ограничений';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get weakQuestionInjection => 'Добавление слабых вопросов';

  @override
  String percentValue(int count) {
    return '$count %';
  }

  @override
  String get notifications => 'Уведомления';

  @override
  String get appearance => 'Оформление';

  @override
  String get systemAndData => 'Система и данные';

  @override
  String backupFailed(String error) {
    return 'Не удалось создать резервную копию: $error';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get undoUpdate => 'Отменить обновление';

  @override
  String get restoring => 'Восстановление…';

  @override
  String get undoing => 'Отмена…';

  @override
  String packDeleted(String title) {
    return '«$title» удалён';
  }

  @override
  String get deletingPack => 'Удаление набора…';

  @override
  String get safetyCopies => 'Страховочные копии';

  @override
  String get safetyCopiesDescription =>
      'Создаются автоматически перед обновлением или удалением набора и перед восстановлением. Хранятся последние 3.';

  @override
  String get noSafetyCopies => 'Страховочных копий пока нет';

  @override
  String restoreFailed(String error) {
    return 'Не удалось восстановить: $error';
  }

  @override
  String get autoBackup => 'Автоматическое резервное копирование';

  @override
  String get autoBackupDescription =>
      'Автоматически создавать копию раз в день при закрытии приложения';

  @override
  String get backupFolder => 'Папка резервных копий';

  @override
  String get appStorageDefault => 'Хранилище приложения (по умолчанию)';

  @override
  String get chooseAutoBackupFolder => 'Выберите папку для автокопий';

  @override
  String get cannotWriteToFolder =>
      'Приложение не может записывать в эту папку. Оставлена текущая.';

  @override
  String get keepLast => 'Хранить последние';

  @override
  String backupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count копии',
      many: '$count копий',
      few: '$count копии',
      one: '$count копию',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromAutoBackupFolder => 'Восстановить из папки автокопий';

  @override
  String get autoBackupNoBackupYet =>
      'Копия создаётся раз в день при закрытии приложения. Копий пока нет.';

  @override
  String autoBackupLastFailed(String date) {
    return 'Последнее автокопирование не удалось $date. Повторная попытка — при следующем закрытии приложения.';
  }

  @override
  String lastBackupOn(String date) {
    return 'Последняя копия: $date';
  }

  @override
  String get noBackupsFoundInFolder => 'В папке нет резервных копий';

  @override
  String get restoreABackup => 'Восстановить копию';

  @override
  String fileSizeKb(String size) {
    return '$size КБ';
  }

  @override
  String get aboutQeEdu => 'О QE Edu';

  @override
  String versionWithBuild(String version, String build) {
    return 'Версия $version ($build)';
  }

  @override
  String get aboutAppDescription =>
      'Приложение для подготовки к инженерным сертификациям на основе интервальных повторений.';

  @override
  String get myProfile => 'Мой профиль';

  @override
  String levelN(int level) {
    return 'Уровень $level';
  }

  @override
  String lifetimeXpValue(int xp) {
    return '$xp XP за всё время';
  }

  @override
  String get lifetimeStats => 'Статистика за всё время';

  @override
  String get reviews => 'Повторения';

  @override
  String get bestStreak => 'Лучшая серия';

  @override
  String get activePacks => 'Активные наборы';

  @override
  String get appFailedToStart => 'Не удалось запустить qeEdu';

  @override
  String get errorDetailsCopied =>
      'Сведения об ошибке скопированы в буфер обмена';

  @override
  String get copyDetails => 'Копировать сведения';

  @override
  String get achievementUnlocked => 'Достижение получено!';

  @override
  String get awesome => 'Отлично';

  @override
  String get keepPlayingToDiscoverAchievement =>
      'Продолжайте заниматься, чтобы открыть это достижение.';

  @override
  String get questionNote => 'Заметка к вопросу';

  @override
  String get addYourPersonalNoteHint => 'Добавьте личную заметку…';

  @override
  String get saveNote => 'Сохранить заметку';

  @override
  String get noNotesYet => 'Заметок пока нет';

  @override
  String get noNotesYetHint =>
      'Откройте вопрос в разделе «Просмотр вопросов» и нажмите значок заметки, чтобы добавить первую заметку.';

  @override
  String get editNote => 'Редактировать заметку';

  @override
  String get hideExplanation => 'Скрыть объяснение';

  @override
  String get showExplanation => 'Показать объяснение';

  @override
  String get sessionSummary => 'Итоги сессии';

  @override
  String get couldNotLoadStatistics => 'Не удалось загрузить статистику';

  @override
  String get reviewsToday => 'Повторений сегодня';

  @override
  String get accuracy7d => 'Точность (7 дн.)';

  @override
  String get currentStreak => 'Текущая серия';

  @override
  String get studyTime7d => 'Время учёбы (7 дн.)';

  @override
  String get lifetimeXp => 'XP за всё время';

  @override
  String get activity14Days => 'Активность (14 дней)';

  @override
  String get dueForecast14Days => 'Прогноз повторений (14 дней)';

  @override
  String get deepDives => 'Подробный анализ';

  @override
  String get retention => 'Удержание';

  @override
  String get matureVsYoungRetentionRates =>
      'Удержание зрелых и молодых карточек';

  @override
  String get topics => 'Темы';

  @override
  String get accuracyBreakdownByTopic => 'Точность по темам';

  @override
  String get learningVelocity => 'Скорость обучения';

  @override
  String get newCardsAndMasteryRate => 'Новые карточки и темп освоения';

  @override
  String get heatmap => 'Тепловая карта';

  @override
  String get activityOverTheLast26Weeks => 'Активность за последние 26 недель';

  @override
  String get sessions => 'Сессии';

  @override
  String get historyOfCompletedSessions => 'История завершённых сессий';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes мин';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get matureRetentionInterval => 'Удержание зрелых (интервал ≥ 7 дн.)';

  @override
  String get youngRetentionInterval => 'Удержание молодых (интервал < 7 дн.)';

  @override
  String get insufficientData => 'Недостаточно данных';

  @override
  String get comparison => 'Сравнение';

  @override
  String get mature => 'Зрелые';

  @override
  String get young => 'Молодые';

  @override
  String get topicAccuracy => 'Точность по темам';

  @override
  String get needAtLeast5ReviewsPerTopic =>
      'Для расчёта точности нужно не менее 5 повторений по теме.';

  @override
  String get newCardsPerDay30Days => 'Новые карточки в день (30 дней)';

  @override
  String get masteredPerWeek => 'Освоено за неделю';

  @override
  String newCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новые',
      many: '$count новых',
      few: '$count новые',
      one: '$count новая',
    );
    return '$_temp0';
  }

  @override
  String masteredCount(int count) {
    return 'Освоено: $count';
  }

  @override
  String get activityHeatmap => 'Тепловая карта активности';

  @override
  String get last26Weeks => 'Последние 26 недель';

  @override
  String get weekdayMonShort => 'Пн';

  @override
  String get weekdayWedShort => 'Ср';

  @override
  String get weekdayFriShort => 'Пт';

  @override
  String get heatmapLess => 'Меньше';

  @override
  String get heatmapMore => 'Больше';

  @override
  String reviewsOnDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения',
      many: '$count повторений',
      few: '$count повторения',
      one: '$count повторение',
    );
    return '$date: $_temp0';
  }

  @override
  String get today => 'Сегодня';

  @override
  String inDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count дня',
      many: '+$count дней',
      few: '+$count дня',
      one: '+$count день',
    );
    return '$_temp0';
  }

  @override
  String dueCount(int count) {
    return 'К повторению: $count';
  }

  @override
  String get sessionsHistory => 'История сессий';

  @override
  String get noSessionsYet => 'Сессий пока нет';

  @override
  String get completedStudySessionsWillAppearHere =>
      'Здесь появятся завершённые учебные сессии.';

  @override
  String xpGainedBadge(int xp) {
    return '+$xp XP';
  }

  @override
  String get correct => 'Верно';

  @override
  String get wrong => 'Неверно';

  @override
  String correctOutOfTotal(int correct, int total) {
    return 'Верно: $correct из $total';
  }

  @override
  String get xpEarned => 'Получено XP';

  @override
  String streakMultiplier(String multiplier) {
    return 'Множитель серии x$multiplier';
  }

  @override
  String levelUpNowLevel(int level) {
    return 'Новый уровень! Теперь у вас уровень $level';
  }

  @override
  String get reviewQuestionsAndAnswers => 'Разбор вопросов и ответов';

  @override
  String filterAllCount(int count) {
    return 'Все ($count)';
  }

  @override
  String filterIncorrectCount(int count) {
    return 'Неверные ($count)';
  }

  @override
  String filterCorrectCount(int count) {
    return 'Верные ($count)';
  }

  @override
  String get yourAnswer => 'Ваш ответ';

  @override
  String get correctAnswer => 'Правильный ответ';

  @override
  String get weakPractice => 'Практика слабых';

  @override
  String get allWeakQuestions => 'Все слабые вопросы';

  @override
  String get selectedPackTopic => 'Выбранный набор/тема';

  @override
  String sessionScope(String scope) {
    return 'Охват: $scope';
  }

  @override
  String get singleRunNoRepeats => 'Один проход (без повторов)';

  @override
  String get singleRunNoRepeatsDescription =>
      'Каждый вопрос задаётся один раз, без повторной постановки в очередь SRS';

  @override
  String get sessionModeDaily => 'Ежедневное повторение';

  @override
  String get sessionModeWeak => 'Слабые места';

  @override
  String get sessionModeNew => 'Новые карточки';

  @override
  String get sessionModeChapter => 'Глава';

  @override
  String get sessionModeCollection => 'Коллекция';

  @override
  String durationSecondsShort(int seconds) {
    return '$seconds с';
  }

  @override
  String durationMinutesSecondsShort(int minutes, int seconds) {
    return '$minutes мин $seconds с';
  }

  @override
  String get achievementGroupConsistency => 'Постоянство';

  @override
  String get achievementGroupVolume => 'Объём';

  @override
  String get achievementGroupMastery => 'Мастерство';

  @override
  String get achievementGroupCollection => 'Коллекция';

  @override
  String get achievementFirstStepsName => 'Первые шаги';

  @override
  String get achievementFirstStepsDescription => 'Завершите первую сессию';

  @override
  String get achievementStreak7Name => 'Первая неделя';

  @override
  String get achievementStreak7Description => 'Наберите серию из 7 дней';

  @override
  String get achievementStreak30Name => 'Месяц подряд';

  @override
  String get achievementStreak30Description => 'Наберите серию из 30 дней';

  @override
  String get achievementStreak100Name => 'Центурион';

  @override
  String get achievementStreak100Description => 'Наберите серию из 100 дней';

  @override
  String get achievementGoal50Name => 'Завсегдатай';

  @override
  String get achievementGoal50Description => 'Выполните дневную цель 50 раз';

  @override
  String get achievementEarlyBirdName => 'Ранняя пташка';

  @override
  String get achievementEarlyBirdDescription => 'Завершите сессию до 09:00';

  @override
  String get achievementReviews100Name => 'Сотня';

  @override
  String get achievementReviews100Description => 'Выполните 100 повторений';

  @override
  String get achievementReviews1000Name => 'Трудяга';

  @override
  String get achievementReviews1000Description => 'Выполните 1000 повторений';

  @override
  String get achievementReviews10000Name => 'Машина';

  @override
  String get achievementReviews10000Description =>
      'Выполните 10 000 повторений';

  @override
  String get achievementPerfect20Name => 'Безупречно';

  @override
  String get achievementPerfect20Description =>
      '100% верных ответов в сессии из 20+ вопросов';

  @override
  String get achievementXp10000Name => 'Собиратель XP';

  @override
  String get achievementXp10000Description => 'Заработайте 10 000 XP';

  @override
  String get achievementMastered50Name => 'Твёрдая почва';

  @override
  String get achievementMastered50Description => 'Освойте 50 вопросов';

  @override
  String get achievementMastered500Name => 'Скала';

  @override
  String get achievementMastered500Description => 'Освойте 500 вопросов';

  @override
  String get achievementComeback25Name => 'Возвращение';

  @override
  String get achievementComeback25Description => 'Исправьте 25 слабых вопросов';

  @override
  String get achievementTopicMasterName => 'Знаток темы';

  @override
  String get achievementTopicMasterDescription => 'Полностью освойте одну тему';

  @override
  String get achievementPackCompleteName => 'Набор пройден';

  @override
  String get achievementPackCompleteDescription =>
      'Полностью освойте один набор';

  @override
  String get achievementFirstImportName => 'Библиотекарь';

  @override
  String get achievementFirstImportDescription => 'Импортируйте первый набор';

  @override
  String get achievementPacks5Name => 'Коллекционер';

  @override
  String get achievementPacks5Description => 'Имейте 5 активных наборов';

  @override
  String get achievementExplorerName => 'Исследователь';

  @override
  String get achievementExplorerDescription =>
      'Откройте Поиск, Просмотр вопросов и Статистику';

  @override
  String get notifReadyToLearnTitle => 'Готовы учиться?';

  @override
  String notifDueQuestionsBody(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса ждут',
      many: '$count вопросов ждут',
      few: '$count вопроса ждут',
      one: '$count вопрос ждёт',
    );
    return '$_temp0 · ~$minutes мин';
  }

  @override
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вопроса ждут',
      many: '$count вопросов ждут',
      few: '$count вопроса ждут',
      one: '$count вопрос ждёт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weakCount,
      locale: localeName,
      other: '$weakCount слабого',
      many: '$weakCount слабых',
      few: '$weakCount слабых',
      one: '$weakCount слабый',
    );
    return '$_temp0 · ~$minutes мин (из них $_temp1)';
  }

  @override
  String get notifNewMaterialBody => 'Пора узнать что-то новое';

  @override
  String get notifDailySessionWaitingBody => 'Ваша ежедневная сессия ждёт';

  @override
  String get notifStreakAtRiskTitle => 'Серия под угрозой!';

  @override
  String notifStreakAtRiskBody(int streak, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining повторения',
      many: '$remaining повторений',
      few: '$remaining повторения',
      one: '$remaining повторение',
    );
    return 'День $streak вашей серии — осталось $_temp0, чтобы её сохранить';
  }

  @override
  String get notifWeeklySummaryBody => 'Посмотрите, как прошла ваша неделя!';

  @override
  String get notifDailyRemindersChannelDescription =>
      'Ежедневные напоминания о занятиях';

  @override
  String get notifStreakAlertsChannelName => 'Оповещения о серии';

  @override
  String get notifStreakAlertsChannelDescription =>
      'Оповещения, которые помогут сохранить серию';

  @override
  String get notifWeeklySummaryChannelDescription =>
      'Еженедельный отчёт о прогрессе';

  @override
  String get fewerQuestions => 'Меньше вопросов';

  @override
  String get moreQuestions => 'Больше вопросов';

  @override
  String deleteNamed(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get deleteCollectionHint => 'Вопросы останутся в ваших наборах.';

  @override
  String get deleteExamHint => 'Ваши наборы и прогресс сохранятся.';

  @override
  String get yourPicturesAndVideos => 'Ваши изображения и видео';

  @override
  String get yourMediaHint =>
      'Их видите только вы. Они сохраняются при обновлении набора.';

  @override
  String get addPictureOrVideo => 'Добавить изображение или видео';

  @override
  String get withTheQuestion => 'Вместе с вопросом';

  @override
  String get withTheExplanation => 'Вместе с объяснением';

  @override
  String get deleteMediaTitle => 'Удалить это изображение или видео?';

  @override
  String get deleteMediaHint => 'Вопрос останется.';

  @override
  String get pictureOpenFullScreen => 'Изображение, открыть на весь экран';

  @override
  String get fullScreen => 'На весь экран';

  @override
  String get playVideo => 'Воспроизвести видео';

  @override
  String get pauseVideo => 'Приостановить видео';

  @override
  String get mediaUnavailable =>
      'Файла нет, или этот телефон не может его показать';

  @override
  String get mediaUnsupported =>
      'Этот тип файла не поддерживается. Используйте PNG, JPEG, GIF, WebP, MP4 или WebM.';

  @override
  String get mediaTooLarge =>
      'Слишком большой файл. Изображения — до 20 МБ, видео — до 100 МБ.';

  @override
  String get mediaDamaged =>
      'Изображение повреждено, или этот телефон не может его прочитать.';

  @override
  String mediaNotAdded(String error) {
    return 'Не добавлено: $error';
  }

  @override
  String get importFileTypes =>
      'Файл CSV или zip-архив с CSV, изображениями и видео';

  @override
  String get addWord => 'Добавить слово';

  @override
  String get editWord => 'Изменить слово';

  @override
  String get chapter => 'Глава';

  @override
  String get chooseChapter => 'Выберите главу';

  @override
  String get word => 'Слово';

  @override
  String get answer => 'Ответ';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get optionalFields => 'Необязательно';

  @override
  String get wrongAnswersHint =>
      'Пустые неправильные ответы берутся из других вопросов этого набора.';

  @override
  String wrongAnswerNumber(int number) {
    return 'Неправильный ответ $number';
  }

  @override
  String get wrongAnswerIsRight => 'Это правильный ответ';

  @override
  String get wrongAnswerNeeded =>
      'В этом наборе пока нет подходящих ответов. Введите хотя бы один неправильный.';

  @override
  String get otherChoicesHint =>
      'Во время занятия добавятся неправильные ответы из других вопросов этого набора.';

  @override
  String get reference => 'Источник';

  @override
  String wordAdded(String word, String chapter) {
    return '«$word» добавлено: $chapter';
  }

  @override
  String get addedByYou => 'Добавлено вами';

  @override
  String get deleteWordHint => 'Прогресс и заметка тоже будут удалены.';

  @override
  String get discardWordTitle => 'Выйти без сохранения?';

  @override
  String get discardWordHint => 'Введённый текст будет потерян.';

  @override
  String get discard => 'Выйти';

  @override
  String get editQuestion => 'Изменить вопрос';

  @override
  String get editQuestionHint =>
      'Ваши изменения сохраняются при обновлении набора.';

  @override
  String get question => 'Вопрос';

  @override
  String answerLetter(String letter) {
    return 'Ответ $letter';
  }

  @override
  String get addAnswer => 'Добавить ответ';

  @override
  String get markRightAnswer =>
      'Отметьте правильный ответ. Пустые ответы не сохраняются.';

  @override
  String get markRightAnswers =>
      'Отметьте все правильные ответы. Пустые ответы не сохраняются.';

  @override
  String get rightAnswerNeeded => 'Отметьте правильный ответ.';

  @override
  String get rightAndWrongNeeded =>
      'Нужен хотя бы один правильный и один неправильный ответ.';

  @override
  String get twoAnswersNeeded => 'Введите хотя бы два ответа.';

  @override
  String get answersMustDiffer => 'Два ответа совпадают.';

  @override
  String get editedByYou => 'Изменено вами';

  @override
  String get restoreOriginal => 'Вернуть исходный вопрос';

  @override
  String get restoreOriginalTitle => 'Вернуть исходный вопрос?';

  @override
  String get restoreOriginalHint =>
      'Версия из набора заменит ваши изменения. Прогресс сохранится.';

  @override
  String listenToWord(String word) {
    return 'Прослушать «$word»';
  }

  @override
  String get noEnglishVoice =>
      'На телефоне нет английского голоса, который можно использовать сейчас.';

  @override
  String get noBritishVoice =>
      'На телефоне нет британского голоса, поэтому звучит другой английский акцент.';

  @override
  String get mediaVolumeIsOff =>
      'Громкость мультимедиа на нуле. Прибавьте звук.';

  @override
  String get wordNotSaid => 'Не удалось воспроизвести. Попробуйте ещё раз.';

  @override
  String get voiceSettings => 'Настройки голоса';

  @override
  String get listen => 'Прослушать';

  @override
  String get stopListening => 'Стоп';

  @override
  String get noVoiceForLanguage =>
      'На телефоне нет голоса для этого языка, который можно использовать сейчас.';

  @override
  String get packsYouStudy => 'Наборы для изучения';

  @override
  String packsYouStudyCount(int studied, int total) {
    return '$studied из $total';
  }

  @override
  String get packsYouStudyHint =>
      'Выключите набор, чтобы приостановить его. Прогресс сохранится, а повторения подождут, пока вы не включите набор снова.';

  @override
  String get paused => 'Приостановлен';

  @override
  String get allPacksPaused => 'Все наборы приостановлены';

  @override
  String get choosePacks => 'Выбрать наборы';

  @override
  String get packSwitchNotSaved =>
      'Не удалось сохранить изменение. Попробуйте ещё раз.';
}
