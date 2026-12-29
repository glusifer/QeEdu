// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get home => 'Inicio';

  @override
  String get library => 'Biblioteca';

  @override
  String get stats => 'Estadísticas';

  @override
  String get profile => 'Perfil';

  @override
  String get importContent => 'Importar contenido';

  @override
  String get startOver => 'Empezar de nuevo';

  @override
  String get pickQecsvFile => 'Elegir archivo del paquete';

  @override
  String get parsingAndValidating => 'Analizando y validando...';

  @override
  String get cancel => 'Cancelar';

  @override
  String get updatePack => 'Actualizar paquete';

  @override
  String updateAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas nuevas',
      one: '1 pregunta nueva',
    );
    return '$_temp0';
  }

  @override
  String updateChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas modificadas',
      one: '1 pregunta modificada',
    );
    return '$_temp0';
  }

  @override
  String updateRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas retiradas',
      one: '1 pregunta retirada',
    );
    return '$_temp0';
  }

  @override
  String get updateNoChanges =>
      'Las preguntas son las mismas que en el paquete instalado.';

  @override
  String get updateKeepsProgress =>
      'Tu progreso, tus notas, tus favoritas y tus preguntas editadas se conservan. Las preguntas retiradas se ocultan y vuelven con su progreso si una versión posterior las incluye.';

  @override
  String get updateFileIsOlder =>
      'Este archivo es más antiguo que el paquete instalado.';

  @override
  String get perfectNoErrorsOrWarnings =>
      '¡Perfecto! Sin errores ni advertencias.';

  @override
  String get import => 'Importar';

  @override
  String get writingToDatabase => 'Escribiendo en la base de datos...';

  @override
  String get goToLibrary => 'Ir a la biblioteca';

  @override
  String get confirm => 'Confirmar';

  @override
  String get next => 'Siguiente';

  @override
  String get includeNewQuestions => 'Incluir nuevas preguntas';

  @override
  String get startPractice => 'Iniciar práctica';

  @override
  String get customPractice => 'Práctica personalizada';

  @override
  String get deletePack => '¿Eliminar paquete?';

  @override
  String get delete => 'Eliminar';

  @override
  String get clear => 'Limpiar';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get noActivePacks => 'No hay paquetes activos.';

  @override
  String get openSourceLicenses => 'Licencias de código abierto';

  @override
  String get leaveSession => '¿Salir de la sesión?';

  @override
  String get progressOnAnsweredQuestionsIsSaved =>
      'El progreso de las preguntas respondidas se guarda.';

  @override
  String get keepLearning => 'Seguir aprendiendo';

  @override
  String get leave => 'Salir';

  @override
  String get allCaughtUp => '¡Todo al día!';

  @override
  String get backToHome => 'Volver al inicio';

  @override
  String get errorNoQuestionFound => 'Error: no se encontró la pregunta.';

  @override
  String get tryTheSamplePack => 'Prueba el paquete de muestra';

  @override
  String get practiceWeak => 'Practicar puntos débiles';

  @override
  String get sessionComplete => 'Sesión completa';

  @override
  String get noQuestionsFound => 'No se encontraron preguntas';

  @override
  String get noQuestionsMatchTheFilters =>
      'Ninguna pregunta coincide con los filtros';

  @override
  String get dailyGoal => 'Meta diaria';

  @override
  String get setDailyGoal => 'Establecer meta diaria';

  @override
  String get gentleLearningSteps => 'Pasos de aprendizaje suaves';

  @override
  String get fewerRepetitionsBeforeGraduation =>
      'Menos repeticiones antes de graduarse';

  @override
  String get dailyReminders => 'Recordatorios diarios';

  @override
  String get remindersWhenReviewsAreDue => 'Recordatorios cuando toca repasar';

  @override
  String get notificationPermissionDenied => 'Permiso de notificación denegado';

  @override
  String get reminderTime => 'Hora del recordatorio';

  @override
  String get streakAtRisk => 'Racha en riesgo';

  @override
  String get remindersOnTime => 'Recordatorios puntuales';

  @override
  String get remindersOnTimeAllowed =>
      'Los recordatorios llegan en el minuto elegido';

  @override
  String get remindersOnTimeHint =>
      'Android puede enviar los recordatorios hasta una hora tarde. Toca para permitir que QeEdu sea puntual.';

  @override
  String get alertWhenYouMightLoseYourStreak =>
      'Alerta cuando puedas perder tu racha';

  @override
  String get weeklySummary => 'Resumen semanal';

  @override
  String get progressReportEverySunday => 'Informe de progreso cada domingo';

  @override
  String get themeMode => 'Tema';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get reduceMotion => 'Reducir movimiento';

  @override
  String get createBackup => 'Crear copia de seguridad';

  @override
  String get saveYourProgressAndSettingsToAQebackupFile =>
      'Guarda tu progreso y configuración en un archivo .qebackup';

  @override
  String get saveBackupToPhone => 'Guardar en este teléfono';

  @override
  String get shareBackup => 'Compartir';

  @override
  String get shareBackupDescription => 'Enviar la copia con otra aplicación';

  @override
  String get backupShared => 'Copia de seguridad entregada';

  @override
  String backupSavedIn(String folder) {
    return 'Copia de seguridad guardada en $folder';
  }

  @override
  String get restoreBackup => 'Restaurar copia de seguridad';

  @override
  String get restoreProgressFromAQebackupFileRequiresRestart =>
      'Restaurar progreso desde .qebackup (requiere reinicio)';

  @override
  String get restoreBackup2 => 'Restaurar desde copia de seguridad';

  @override
  String
  get thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed =>
      'Esto sobrescribirá permanentemente tu progreso y configuración. La app se reiniciará tras la restauración. ¿Continuar?';

  @override
  String get restore => 'Restaurar';

  @override
  String get restoreSuccessful => 'Restauración completada';

  @override
  String get pleaseRestartTheAppToApplyTheRestoredData =>
      'Reinicia la app para aplicar los datos restaurados';

  @override
  String get restartApp => 'Reiniciar la app';

  @override
  String get about => 'Acerca de';

  @override
  String get noData => 'Sin datos';

  @override
  String get noActivityDataYet => 'Sin datos de actividad todavía';

  @override
  String get noForecastData => 'Sin datos de previsión';

  @override
  String get generatePackWithAi => 'Generar paquete con IA';

  @override
  String get promptCopiedToClipboard => 'Prompt copiado al portapapeles';

  @override
  String get copyPrompt => 'Copiar prompt';

  @override
  String get createYourOwnStudyPacks => 'Crea tus propios paquetes de estudio';

  @override
  String get aiPromptStepCopy => 'Copia el prompt con el botón de abajo.';

  @override
  String get aiPromptStepPaste =>
      'Pégalo en tu modelo de IA favorito (ChatGPT, Claude, Gemini) junto con el capítulo del libro o el texto de estudio.';

  @override
  String get aiPromptStepSave =>
      'Guarda la respuesta de la IA como archivo .csv.';

  @override
  String get aiPromptStepImport => 'Importa el archivo en la Biblioteca.';

  @override
  String get canonicalPrompt => 'Prompt canónico';

  @override
  String get newCollection => 'Nueva colección';

  @override
  String get certifications => 'Certificaciones';

  @override
  String get packs => 'Paquetes';

  @override
  String get collections => 'Colecciones';

  @override
  String get searchPacks => 'Buscar paquetes';

  @override
  String get noPacksInstalled => 'No hay paquetes instalados';

  @override
  String get noPacksInstalledHint =>
      'Toca el botón de abajo para importar un paquete CSV.';

  @override
  String get noPacksMatchYourSearch =>
      'Ningún paquete coincide con tu búsqueda.';

  @override
  String errorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get uncategorized => 'Sin categoría';

  @override
  String get renamePack => 'Renombrar paquete';

  @override
  String get packTitle => 'Título del paquete';

  @override
  String get save => 'Guardar';

  @override
  String get practiceAll => 'Practicar todo';

  @override
  String get browseQuestions => 'Explorar preguntas';

  @override
  String get myNotes => 'Mis notas';

  @override
  String get chapters => 'Capítulos';

  @override
  String get noChaptersFound => 'No se encontraron capítulos.';

  @override
  String chapterStatsLine(int count, String mastery, int weak) {
    return '$count preg. • $mastery% dominado • $weak débiles';
  }

  @override
  String errorLoadingChapters(String error) {
    return 'Error al cargar los capítulos: $error';
  }

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String deletePackConfirmation(String title) {
    return '¿Seguro que quieres eliminar «$title»? Se eliminarán todas las preguntas y el progreso asociados.';
  }

  @override
  String get chapterDetail => 'Detalle del capítulo';

  @override
  String get chapterNotFound => 'Capítulo no encontrado';

  @override
  String get packNotFound => 'Paquete no encontrado';

  @override
  String get packNotFoundHint => 'Es posible que se haya eliminado.';

  @override
  String get chapterIntro => 'Introducción del capítulo';

  @override
  String get summary => 'Resumen';

  @override
  String get keyPoints => 'Puntos clave';

  @override
  String get whyEssential => 'Por qué es esencial';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get totalQuestions => 'Total de preguntas';

  @override
  String get dueForReview => 'Pendientes de repaso';

  @override
  String get weak => 'Débiles';

  @override
  String get mastered => 'Dominadas';

  @override
  String get notAvailable => 'N/D';

  @override
  String get accuracy => 'Precisión';

  @override
  String get practiceThisChapter => 'Practicar este capítulo';

  @override
  String get practiceWeakInThisChapter =>
      'Practicar las débiles de este capítulo';

  @override
  String get questions => 'Preguntas';

  @override
  String get filterQuestions => 'Filtrar preguntas';

  @override
  String get topic => 'Tema';

  @override
  String chapterAndQuestion(int chapter, int question) {
    return 'Capítulo $chapter, pregunta $question';
  }

  @override
  String get questionTypeSingle => 'Una respuesta';

  @override
  String get questionTypeMulti => 'Varias respuestas';

  @override
  String get questionTypeTrueFalse => 'Verdadero o falso';

  @override
  String get questionType => 'Tipo de pregunta';

  @override
  String get rename => 'Renombrar';

  @override
  String packQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String importedOn(String date) {
    return 'Importado: $date';
  }

  @override
  String questionPreviewTitle(String uid) {
    return 'Vista previa: $uid';
  }

  @override
  String get starred => 'Destacadas';

  @override
  String get removeFromStarred => 'Quitar de Destacadas';

  @override
  String get addToStarred => 'Añadir a Destacadas';

  @override
  String get explanation => 'Explicación';

  @override
  String get emptyCollection => 'Colección vacía';

  @override
  String get emptyOwnCollectionHint =>
      'Abre una pregunta en Explorar preguntas y toca el icono de marcador para añadirla aquí.';

  @override
  String get addToCollection => 'Añadir a una colección';

  @override
  String get emptyCollectionHint =>
      'Marca una pregunta con estrella en Explorar preguntas para añadirla aquí.';

  @override
  String get practice => 'Practicar';

  @override
  String get noCollectionsYet => 'Aún no hay colecciones';

  @override
  String get noCollectionsYetHint =>
      'Toca la estrella de cualquier pregunta para añadirla a Destacadas o crea una colección nueva.';

  @override
  String collectionQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String get collectionName => 'Nombre de la colección';

  @override
  String get create => 'Crear';

  @override
  String get manageCollection => 'Renombrar o eliminar';

  @override
  String get renameCollection => 'Renombrar colección';

  @override
  String get noCertificationsYet => 'Aún no hay certificaciones';

  @override
  String get noCertificationsYetHint =>
      'Registra la fecha del examen y vincula paquetes para ver tu progreso en Biblioteca e Inicio.';

  @override
  String get certificationNoExamDate => 'Sin fecha de examen';

  @override
  String certificationDaysToExam(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días para el examen',
      one: '1 día para el examen',
    );
    return '$_temp0';
  }

  @override
  String get certificationExamPassed => 'La fecha del examen ya pasó';

  @override
  String get newCertification => 'Nueva certificación';

  @override
  String get name => 'Nombre';

  @override
  String get noExamDate => 'Sin fecha de examen';

  @override
  String examOnDate(String date) {
    return 'Examen: $date';
  }

  @override
  String get certificationExamToday => 'El examen es hoy';

  @override
  String get removeExamDate => 'Quitar la fecha del examen';

  @override
  String get linkedPacks => 'Paquetes vinculados';

  @override
  String get searchQuestionsHint => 'Buscar preguntas...';

  @override
  String get searchLibrary => 'Buscar en la biblioteca';

  @override
  String get searchLibraryHint =>
      'Escribe una consulta para buscar en todas las preguntas.';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get noResultsHint => 'Prueba a ajustar tu búsqueda.';

  @override
  String failedToReadFile(String error) {
    return 'No se pudo leer el archivo: $error';
  }

  @override
  String failedToLoadSample(String error) {
    return 'No se pudo cargar el ejemplo: $error';
  }

  @override
  String importFailed(String error) {
    return 'Error de importación: $error';
  }

  @override
  String get pasteCsvText => 'Pegar texto CSV';

  @override
  String get pasteQecsvDataHint => 'Pega aquí tus datos QE-CSV...';

  @override
  String get parseText => 'Analizar texto';

  @override
  String get packAlreadyExists => 'El paquete ya existe';

  @override
  String existingVersion(String version) {
    return 'Versión existente: $version';
  }

  @override
  String importVersion(String version) {
    return 'Versión a importar: $version';
  }

  @override
  String get validationReport => 'Informe de validación';

  @override
  String foundQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count preguntas.',
      one: 'Se encontró 1 pregunta.',
    );
    return '$_temp0';
  }

  @override
  String get importSuccessful => '¡Importación completada!';

  @override
  String get saving => 'Guardando…';

  @override
  String get noExplanationProvided => 'No hay explicación.';

  @override
  String referenceLabel(String reference) {
    return 'Referencia: $reference';
  }

  @override
  String get noScheduledReviews => 'No hay repasos programados';

  @override
  String get allScheduledReviewsDone =>
      'Has completado todos los repasos SRS programados.';

  @override
  String get startExtraPractice => 'Práctica adicional';

  @override
  String sessionLearnedOfTotal(int learned, int total) {
    return '$learned / $total';
  }

  @override
  String sessionToRepeat(int count) {
    return '$count por repetir';
  }

  @override
  String get optionCorrectAnswer => 'Respuesta correcta';

  @override
  String get optionYourAnswer => 'Tu respuesta';

  @override
  String get optionYourAnswerCorrect => 'Tu respuesta · correcta';

  @override
  String get goodMorning => 'Buenos días';

  @override
  String get goodAfternoon => 'Buenas tardes';

  @override
  String get goodEvening => 'Buenas noches';

  @override
  String get couldNotLoadYourProgress => 'No se pudo cargar tu progreso';

  @override
  String get couldNotLoadYourProfile => 'No se pudo cargar tu perfil';

  @override
  String get yourDataIsSafeTryAgain =>
      'Tus datos están a salvo. Inténtalo de nuevo.';

  @override
  String get answerNotSaved =>
      'No se pudo guardar tu respuesta. Revisa el espacio libre del teléfono.';

  @override
  String get retry => 'Reintentar';

  @override
  String get noPacksYet => 'Aún no hay paquetes';

  @override
  String get importYourFirstPackHint =>
      'Importa tu primer paquete de tarjetas para empezar a aprender.';

  @override
  String get importPack => 'Importar paquete';

  @override
  String get examCountdownToday => 'hoy';

  @override
  String examCountdownDays(int count) {
    return '$count d';
  }

  @override
  String get streakSaved => '¡Racha salvada!';

  @override
  String get streakFreezeUsedYesterday => 'Ayer se usó un congelador de racha.';

  @override
  String get activeSession => 'Sesión activa';

  @override
  String get youHaveASessionInProgress => 'Tienes una sesión en curso.';

  @override
  String get continueAction => 'Continuar';

  @override
  String weakQuestionsNeedAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas débiles requieren atención',
      one: '1 pregunta débil requiere atención',
    );
    return '$_temp0';
  }

  @override
  String get achievements => 'Logros';

  @override
  String get viewAll => 'Ver todo';

  @override
  String get trophyRoom => 'Sala de trofeos';

  @override
  String get seeYourLearningMilestones => 'Consulta tus hitos de aprendizaje';

  @override
  String get continueLearning => 'Continuar aprendiendo';

  @override
  String get continueSession => 'Continuar sesión';

  @override
  String get startDailySession => 'Iniciar sesión diaria';

  @override
  String get goalCompletePracticeMore => 'Meta cumplida — ¿practicar más?';

  @override
  String get allCaughtUpShort => 'Todo al día';

  @override
  String reviewsProgress(int done, int goal) {
    return '$done / $goal repasos';
  }

  @override
  String xpEarnedToday(int xp) {
    return '+$xp XP hoy';
  }

  @override
  String get dueNow => 'Pendientes';

  @override
  String get newLabel => 'Nuevas';

  @override
  String get settings => 'Ajustes';

  @override
  String get accountAndProgression => 'Cuenta y progreso';

  @override
  String reviewsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repasos/día',
      one: '1 repaso/día',
    );
    return '$_temp0';
  }

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repasos',
      one: '1 repaso',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'Aprendizaje';

  @override
  String get newQuestionsPerDay => 'Preguntas nuevas por día';

  @override
  String perDayValue(int count) {
    return '$count/día';
  }

  @override
  String get sessionSize => 'Tamaño de la sesión';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String get hesitationThreshold => 'Umbral de vacilación';

  @override
  String secondsValue(int count) {
    return '$count s';
  }

  @override
  String get fastAnswerThreshold => 'Umbral de respuesta rápida';

  @override
  String get maximumInterval => 'Intervalo máximo';

  @override
  String get noLimit => 'Sin límite';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get weakQuestionInjection => 'Inclusión de preguntas débiles';

  @override
  String percentValue(int count) {
    return '$count %';
  }

  @override
  String get notifications => 'Notificaciones';

  @override
  String get appearance => 'Apariencia';

  @override
  String get systemAndData => 'Sistema y datos';

  @override
  String backupFailed(String error) {
    return 'Error en la copia de seguridad: $error';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get undoUpdate => 'Deshacer actualización';

  @override
  String get restoring => 'Restaurando…';

  @override
  String get undoing => 'Deshaciendo…';

  @override
  String packDeleted(String title) {
    return '«$title» eliminado';
  }

  @override
  String get deletingPack => 'Eliminando paquete…';

  @override
  String get safetyCopies => 'Copias de seguridad previas';

  @override
  String get safetyCopiesDescription =>
      'Se crean automáticamente antes de actualizar o eliminar un paquete o de restaurar. Se guardan las 3 últimas.';

  @override
  String get noSafetyCopies => 'Aún no hay copias previas';

  @override
  String restoreFailed(String error) {
    return 'Error en la restauración: $error';
  }

  @override
  String get autoBackup => 'Copia de seguridad automática';

  @override
  String get autoBackupDescription =>
      'Copia de seguridad automática una vez al día al cerrar la app';

  @override
  String get backupFolder => 'Carpeta de copias de seguridad';

  @override
  String get appStorageDefault => 'Almacenamiento de la app (predeterminado)';

  @override
  String get chooseAutoBackupFolder => 'Elige la carpeta de copias automáticas';

  @override
  String get cannotWriteToFolder =>
      'La app no puede escribir en esa carpeta. Se mantiene la actual.';

  @override
  String get keepLast => 'Conservar las últimas';

  @override
  String backupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias',
      one: '1 copia',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromAutoBackupFolder =>
      'Restaurar desde la carpeta de copias automáticas';

  @override
  String get autoBackupNoBackupYet =>
      'Se hace una copia al día al cerrar la app. Aún no hay copias.';

  @override
  String autoBackupLastFailed(String date) {
    return 'La última copia automática falló el $date. Se reintentará la próxima vez que se cierre la app.';
  }

  @override
  String lastBackupOn(String date) {
    return 'Última copia: $date';
  }

  @override
  String get noBackupsFoundInFolder => 'No se encontraron copias en la carpeta';

  @override
  String get restoreABackup => 'Restaurar una copia';

  @override
  String fileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String get aboutQeEdu => 'Acerca de QE Edu';

  @override
  String versionWithBuild(String version, String build) {
    return 'Versión $version ($build)';
  }

  @override
  String get aboutAppDescription =>
      'App de preparación para certificaciones de ingeniería basada en repetición espaciada.';

  @override
  String get myProfile => 'Mi perfil';

  @override
  String levelN(int level) {
    return 'Nivel $level';
  }

  @override
  String lifetimeXpValue(int xp) {
    return '$xp XP en total';
  }

  @override
  String get lifetimeStats => 'Estadísticas totales';

  @override
  String get reviews => 'Repasos';

  @override
  String get bestStreak => 'Mejor racha';

  @override
  String get activePacks => 'Paquetes activos';

  @override
  String get appFailedToStart => 'qeEdu no pudo iniciarse';

  @override
  String get errorDetailsCopied =>
      'Detalles del error copiados al portapapeles';

  @override
  String get copyDetails => 'Copiar detalles';

  @override
  String get achievementUnlocked => '¡Logro desbloqueado!';

  @override
  String get awesome => 'Genial';

  @override
  String get keepPlayingToDiscoverAchievement =>
      'Sigue practicando para descubrir este logro.';

  @override
  String get questionNote => 'Nota de la pregunta';

  @override
  String get addYourPersonalNoteHint => 'Añade tu nota personal aquí...';

  @override
  String get saveNote => 'Guardar nota';

  @override
  String get noNotesYet => 'Aún no hay notas';

  @override
  String get noNotesYetHint =>
      'Abre una pregunta en Explorar preguntas y toca el icono de nota para añadir tu primera nota.';

  @override
  String get editNote => 'Editar nota';

  @override
  String get hideExplanation => 'Ocultar explicación';

  @override
  String get showExplanation => 'Mostrar explicación';

  @override
  String get sessionSummary => 'Resumen de la sesión';

  @override
  String get couldNotLoadStatistics => 'No se pudieron cargar las estadísticas';

  @override
  String get reviewsToday => 'Repasos hoy';

  @override
  String get accuracy7d => 'Precisión (7 d)';

  @override
  String get currentStreak => 'Racha actual';

  @override
  String get studyTime7d => 'Tiempo de estudio (7 d)';

  @override
  String get lifetimeXp => 'XP total';

  @override
  String get activity14Days => 'Actividad (14 días)';

  @override
  String get dueForecast14Days => 'Previsión de pendientes (14 días)';

  @override
  String get deepDives => 'Análisis detallado';

  @override
  String get retention => 'Retención';

  @override
  String get matureVsYoungRetentionRates =>
      'Retención de tarjetas maduras frente a jóvenes';

  @override
  String get topics => 'Temas';

  @override
  String get accuracyBreakdownByTopic => 'Precisión por tema';

  @override
  String get learningVelocity => 'Velocidad de aprendizaje';

  @override
  String get newCardsAndMasteryRate => 'Tarjetas nuevas y ritmo de dominio';

  @override
  String get heatmap => 'Mapa de calor';

  @override
  String get activityOverTheLast26Weeks =>
      'Actividad de las últimas 26 semanas';

  @override
  String get sessions => 'Sesiones';

  @override
  String get historyOfCompletedSessions => 'Historial de sesiones completadas';

  @override
  String durationMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHoursMinutesShort(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get matureRetentionInterval => 'Retención madura (intervalo ≥ 7 d)';

  @override
  String get youngRetentionInterval => 'Retención joven (intervalo < 7 d)';

  @override
  String get insufficientData => 'Datos insuficientes';

  @override
  String get comparison => 'Comparación';

  @override
  String get mature => 'Maduras';

  @override
  String get young => 'Jóvenes';

  @override
  String get topicAccuracy => 'Precisión por tema';

  @override
  String get needAtLeast5ReviewsPerTopic =>
      'Se necesitan al menos 5 repasos por tema para mostrar la precisión.';

  @override
  String get newCardsPerDay30Days => 'Tarjetas nuevas por día (30 días)';

  @override
  String get masteredPerWeek => 'Dominadas por semana';

  @override
  String newCardsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuevas',
      one: '1 nueva',
    );
    return '$_temp0';
  }

  @override
  String masteredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dominadas',
      one: '1 dominada',
    );
    return '$_temp0';
  }

  @override
  String get activityHeatmap => 'Mapa de calor de actividad';

  @override
  String get last26Weeks => 'Últimas 26 semanas';

  @override
  String get weekdayMonShort => 'lun';

  @override
  String get weekdayWedShort => 'mié';

  @override
  String get weekdayFriShort => 'vie';

  @override
  String get heatmapLess => 'Menos';

  @override
  String get heatmapMore => 'Más';

  @override
  String reviewsOnDate(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repasos el $date',
      one: '1 repaso el $date',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Hoy';

  @override
  String inDaysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count días',
      one: '+1 día',
    );
    return '$_temp0';
  }

  @override
  String dueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
    );
    return '$_temp0';
  }

  @override
  String get sessionsHistory => 'Historial de sesiones';

  @override
  String get noSessionsYet => 'Aún no hay sesiones';

  @override
  String get completedStudySessionsWillAppearHere =>
      'Las sesiones de estudio completadas aparecerán aquí.';

  @override
  String xpGainedBadge(int xp) {
    return '+$xp XP';
  }

  @override
  String get correct => 'Correctas';

  @override
  String get wrong => 'Incorrectas';

  @override
  String correctOutOfTotal(int correct, int total) {
    return '$correct / $total correctas';
  }

  @override
  String get xpEarned => 'XP obtenidos';

  @override
  String streakMultiplier(String multiplier) {
    return 'Multiplicador de racha x$multiplier';
  }

  @override
  String levelUpNowLevel(int level) {
    return '¡Subes de nivel! Ahora eres nivel $level';
  }

  @override
  String get reviewQuestionsAndAnswers => 'Revisar preguntas y respuestas';

  @override
  String filterAllCount(int count) {
    return 'Todas ($count)';
  }

  @override
  String filterIncorrectCount(int count) {
    return 'Incorrectas ($count)';
  }

  @override
  String filterCorrectCount(int count) {
    return 'Correctas ($count)';
  }

  @override
  String get yourAnswer => 'Tu respuesta';

  @override
  String get correctAnswer => 'Respuesta correcta';

  @override
  String get weakPractice => 'Práctica de débiles';

  @override
  String get allWeakQuestions => 'Todas las preguntas débiles';

  @override
  String get selectedPackTopic => 'Paquete/tema seleccionado';

  @override
  String sessionScope(String scope) {
    return 'Alcance: $scope';
  }

  @override
  String get singleRunNoRepeats => 'Una pasada (sin repeticiones)';

  @override
  String get singleRunNoRepeatsDescription =>
      'Cada pregunta se hace una vez, sin volver a la cola SRS';

  @override
  String get sessionModeDaily => 'Repaso diario';

  @override
  String get sessionModeWeak => 'Puntos débiles';

  @override
  String get sessionModeNew => 'Tarjetas nuevas';

  @override
  String get sessionModeChapter => 'Capítulo';

  @override
  String get sessionModeCollection => 'Colección';

  @override
  String durationSecondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutesSecondsShort(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get achievementGroupConsistency => 'Constancia';

  @override
  String get achievementGroupVolume => 'Volumen';

  @override
  String get achievementGroupMastery => 'Dominio';

  @override
  String get achievementGroupCollection => 'Colección';

  @override
  String get achievementFirstStepsName => 'Primeros pasos';

  @override
  String get achievementFirstStepsDescription => 'Termina tu primera sesión';

  @override
  String get achievementStreak7Name => 'Primera semana';

  @override
  String get achievementStreak7Description => 'Alcanza una racha de 7 días';

  @override
  String get achievementStreak30Name => 'Mensual';

  @override
  String get achievementStreak30Description => 'Alcanza una racha de 30 días';

  @override
  String get achievementStreak100Name => 'Centurión';

  @override
  String get achievementStreak100Description => 'Alcanza una racha de 100 días';

  @override
  String get achievementGoal50Name => 'Habitual';

  @override
  String get achievementGoal50Description => 'Cumple tu meta diaria 50 veces';

  @override
  String get achievementEarlyBirdName => 'Madrugador';

  @override
  String get achievementEarlyBirdDescription =>
      'Termina una sesión antes de las 09:00';

  @override
  String get achievementReviews100Name => 'Centenario';

  @override
  String get achievementReviews100Description => 'Completa 100 repasos';

  @override
  String get achievementReviews1000Name => 'Incansable';

  @override
  String get achievementReviews1000Description => 'Completa 1000 repasos';

  @override
  String get achievementReviews10000Name => 'Máquina';

  @override
  String get achievementReviews10000Description => 'Completa 10 000 repasos';

  @override
  String get achievementPerfect20Name => 'Impecable';

  @override
  String get achievementPerfect20Description =>
      '100 % de aciertos en una sesión de 20 o más preguntas';

  @override
  String get achievementXp10000Name => 'Coleccionista de XP';

  @override
  String get achievementXp10000Description => 'Gana 10 000 XP';

  @override
  String get achievementMastered50Name => 'Terreno firme';

  @override
  String get achievementMastered50Description => 'Domina 50 preguntas';

  @override
  String get achievementMastered500Name => 'Roca';

  @override
  String get achievementMastered500Description => 'Domina 500 preguntas';

  @override
  String get achievementComeback25Name => 'Remontada';

  @override
  String get achievementComeback25Description => 'Supera 25 preguntas débiles';

  @override
  String get achievementTopicMasterName => 'Maestro del tema';

  @override
  String get achievementTopicMasterDescription => 'Domina por completo un tema';

  @override
  String get achievementPackCompleteName => 'Paquete completo';

  @override
  String get achievementPackCompleteDescription =>
      'Domina por completo un paquete';

  @override
  String get achievementFirstImportName => 'Bibliotecario';

  @override
  String get achievementFirstImportDescription => 'Importa tu primer paquete';

  @override
  String get achievementPacks5Name => 'Coleccionista';

  @override
  String get achievementPacks5Description => 'Ten 5 paquetes activos';

  @override
  String get achievementExplorerName => 'Explorador';

  @override
  String get achievementExplorerDescription =>
      'Usa Búsqueda, Explorar preguntas y Estadísticas';

  @override
  String get notifReadyToLearnTitle => '¿Listo para aprender?';

  @override
  String notifDueQuestionsBody(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas listas',
      one: '$count pregunta lista',
    );
    return '$_temp0 · ~$minutes min';
  }

  @override
  String notifDueQuestionsWithWeakBody(int count, int minutes, int weakCount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas listas',
      one: '$count pregunta lista',
    );
    String _temp1 = intl.Intl.pluralLogic(
      weakCount,
      locale: localeName,
      other: '$weakCount débiles',
      one: '$weakCount débil',
    );
    return '$_temp0 · ~$minutes min (incluidas $_temp1)';
  }

  @override
  String get notifNewMaterialBody => 'Es hora de aprender algo nuevo';

  @override
  String get notifDailySessionWaitingBody => 'Tu sesión diaria te espera';

  @override
  String get notifStreakAtRiskTitle => '¡Tu racha está en riesgo!';

  @override
  String notifStreakAtRiskBody(int streak, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining repasos',
      one: '$remaining repaso',
    );
    return 'Día $streak de tu racha: $_temp0 para mantenerla';
  }

  @override
  String get notifWeeklySummaryBody => '¡Mira cómo te fue esta semana!';

  @override
  String get notifDailyRemindersChannelDescription =>
      'Recordatorios diarios de estudio';

  @override
  String get notifStreakAlertsChannelName => 'Alertas de racha';

  @override
  String get notifStreakAlertsChannelDescription =>
      'Alertas para proteger tu racha';

  @override
  String get notifWeeklySummaryChannelDescription =>
      'Resumen semanal del progreso';

  @override
  String get fewerQuestions => 'Menos preguntas';

  @override
  String get moreQuestions => 'Más preguntas';

  @override
  String deleteNamed(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteCollectionHint => 'Las preguntas siguen en tus paquetes.';

  @override
  String get deleteExamHint => 'Tus paquetes y tu progreso se conservan.';

  @override
  String get yourPicturesAndVideos => 'Tus imágenes y vídeos';

  @override
  String get yourMediaHint =>
      'Solo tú los ves. Se conservan al actualizar el paquete.';

  @override
  String get addPictureOrVideo => 'Añadir imagen o vídeo';

  @override
  String get withTheQuestion => 'Con la pregunta';

  @override
  String get withTheExplanation => 'Con la explicación';

  @override
  String get deleteMediaTitle => '¿Eliminar esta imagen o vídeo?';

  @override
  String get deleteMediaHint => 'La pregunta se conserva.';

  @override
  String get pictureOpenFullScreen => 'Imagen, abrir a pantalla completa';

  @override
  String get fullScreen => 'Pantalla completa';

  @override
  String get playVideo => 'Reproducir vídeo';

  @override
  String get pauseVideo => 'Pausar vídeo';

  @override
  String get mediaUnavailable => 'Falta o este teléfono no puede mostrarlo';

  @override
  String get mediaUnsupported =>
      'Este tipo de archivo no es compatible. Usa PNG, JPEG, GIF, WebP, MP4 o WebM.';

  @override
  String get mediaTooLarge =>
      'Demasiado grande. Las imágenes pueden ocupar hasta 20 MB y los vídeos hasta 100 MB.';

  @override
  String get mediaDamaged =>
      'La imagen está dañada o este teléfono no puede leerla.';

  @override
  String mediaNotAdded(String error) {
    return 'No se ha añadido: $error';
  }

  @override
  String get importFileTypes =>
      'Un archivo CSV, o un zip con el CSV y sus imágenes y vídeos';

  @override
  String get addWord => 'Añadir palabra';

  @override
  String get editWord => 'Editar palabra';

  @override
  String get chapter => 'Capítulo';

  @override
  String get chooseChapter => 'Elige un capítulo';

  @override
  String get word => 'Palabra';

  @override
  String get answer => 'Respuesta';

  @override
  String get fieldRequired => 'Obligatorio';

  @override
  String get optionalFields => 'Opcional';

  @override
  String get wrongAnswersHint =>
      'Las respuestas incorrectas vacías se toman de otras preguntas de este paquete.';

  @override
  String wrongAnswerNumber(int number) {
    return 'Respuesta incorrecta $number';
  }

  @override
  String get wrongAnswerIsRight => 'Esta es la respuesta correcta';

  @override
  String get wrongAnswerNeeded =>
      'Este paquete aún no tiene respuestas que tomar. Escribe al menos una incorrecta.';

  @override
  String get otherChoicesHint =>
      'En una sesión se añaden respuestas incorrectas de otras preguntas de este paquete.';

  @override
  String get reference => 'Referencia';

  @override
  String wordAdded(String word, String chapter) {
    return '«$word» añadida a $chapter';
  }

  @override
  String get addedByYou => 'Añadida por ti';

  @override
  String get deleteWordHint => 'También se eliminan su progreso y su nota.';

  @override
  String get discardWordTitle => '¿Salir sin guardar?';

  @override
  String get discardWordHint => 'Se perderá lo que has escrito.';

  @override
  String get discard => 'Salir';

  @override
  String get editQuestion => 'Editar pregunta';

  @override
  String get editQuestionHint =>
      'Tus cambios se conservan al actualizar el paquete.';

  @override
  String get question => 'Pregunta';

  @override
  String answerLetter(String letter) {
    return 'Respuesta $letter';
  }

  @override
  String get addAnswer => 'Añadir respuesta';

  @override
  String get markRightAnswer =>
      'Marca la respuesta correcta. Las vacías se omiten.';

  @override
  String get markRightAnswers =>
      'Marca todas las respuestas correctas. Las vacías se omiten.';

  @override
  String get rightAnswerNeeded => 'Marca la respuesta correcta.';

  @override
  String get rightAndWrongNeeded =>
      'Debe haber al menos una respuesta correcta y una incorrecta.';

  @override
  String get twoAnswersNeeded => 'Escribe al menos dos respuestas.';

  @override
  String get answersMustDiffer => 'Hay dos respuestas iguales.';

  @override
  String get editedByYou => 'Editada por ti';

  @override
  String get restoreOriginal => 'Restaurar original';

  @override
  String get restoreOriginalTitle => '¿Restaurar la pregunta original?';

  @override
  String get restoreOriginalHint =>
      'La versión del paquete reemplaza tus cambios. Tu progreso se conserva.';

  @override
  String listenToWord(String word) {
    return 'Escuchar «$word»';
  }

  @override
  String get noEnglishVoice =>
      'Este teléfono no tiene ahora ninguna voz en inglés que pueda usar.';

  @override
  String get noBritishVoice =>
      'Este teléfono no tiene voz británica, así que oyes otro acento inglés.';

  @override
  String get mediaVolumeIsOff =>
      'El volumen multimedia está a cero. Súbelo para escuchar.';

  @override
  String get wordNotSaid => 'No se pudo reproducir. Inténtalo de nuevo.';

  @override
  String get voiceSettings => 'Ajustes de voz';

  @override
  String get listen => 'Escuchar';

  @override
  String get stopListening => 'Parar';

  @override
  String get noVoiceForLanguage =>
      'Este teléfono no tiene ahora ninguna voz para este idioma que pueda usar.';

  @override
  String get packsYouStudy => 'Paquetes que estudias';

  @override
  String packsYouStudyCount(int studied, int total) {
    return '$studied de $total';
  }

  @override
  String get packsYouStudyHint =>
      'Desactiva un paquete para pausarlo. Tu progreso se conserva y sus repasos esperan hasta que lo actives de nuevo.';

  @override
  String get paused => 'En pausa';

  @override
  String get allPacksPaused => 'Todos los paquetes están en pausa';

  @override
  String get choosePacks => 'Elegir paquetes';

  @override
  String get packSwitchNotSaved =>
      'No se pudo guardar el cambio. Inténtalo de nuevo.';
}
