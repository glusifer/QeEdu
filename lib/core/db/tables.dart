import 'package:drift/drift.dart';

@DataClassName('Pack')
class Packs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get packUid => text().unique()();
  TextColumn get title => text()();
  TextColumn get certification => text().withDefault(const Constant(''))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get schemaVersion => integer()();
  TextColumn get language => text().withDefault(const Constant('en'))();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get sourceFile => text().withDefault(const Constant(''))();
  IntColumn get questionCount => integer()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// The learner left the pack out of daily study: no new cards, no due
  /// reviews. It stays in the library and keeps its schedule.
  BoolColumn get isPaused => boolean().withDefault(const Constant(false))();
  IntColumn get importedAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get overview => text().withDefault(const Constant(''))();
}

@DataClassName('Topic')
class Topics extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get packId =>
      integer().references(Packs, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();
  TextColumn get summary => text().withDefault(const Constant(''))();
  TextColumn get keyPoints => text().withDefault(const Constant(''))();
  TextColumn get whyEssential => text().withDefault(const Constant(''))();
  BoolColumn get introSeen => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {packId, name},
  ];
}

@DataClassName('Question')
class Questions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get packId =>
      integer().references(Packs, #id, onDelete: KeyAction.cascade)();
  IntColumn get topicId =>
      integer().references(Topics, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionUid => text()();
  TextColumn get contentHash => text()();
  TextColumn get qtype => text()();
  TextColumn get stem => text()();
  TextColumn get optionsJson => text()();
  TextColumn get correctJson => text()();
  TextColumn get explanation => text().withDefault(const Constant(''))();
  TextColumn get reference => text().withDefault(const Constant(''))();
  TextColumn get subtopic => text().withDefault(const Constant(''))();
  IntColumn get difficulty => integer().withDefault(const Constant(3))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get mediaJson => text().withDefault(const Constant('[]'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get updatedAt => integer().nullable()();
  IntColumn get deletedAt => integer().nullable()();
}

@DataClassName('ReviewState')
class ReviewStates extends Table {
  IntColumn get questionId =>
      integer().references(Questions, #id, onDelete: KeyAction.cascade)();
  TextColumn get srsState => text()();
  IntColumn get learningStep => integer().withDefault(const Constant(0))();
  RealColumn get ease => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  IntColumn get dueAt => integer().nullable()();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get consecutiveCorrect =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isWeak => boolean().withDefault(const Constant(false))();
  IntColumn get weakSetAt => integer().nullable()();
  BoolColumn get isSuspended => boolean().withDefault(const Constant(false))();
  IntColumn get lastReviewedAt => integer().nullable()();
  IntColumn get firstLearnedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {questionId};
}

/// The values [Sessions.state] takes, stored by name.
enum SessionRowState { active, finished, abandoned }

@DataClassName('Session')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  TextColumn get mode => text()();
  IntColumn get packId => integer().nullable()();
  IntColumn get topicId => integer().nullable()();
  IntColumn get plannedCount => integer().withDefault(const Constant(0))();
  IntColumn get answeredCount => integer().withDefault(const Constant(0))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
  TextColumn get state => text()();
  TextColumn get queueJson => text()();

  /// Every question once, without repeats of the ones answered wrong.
  BoolColumn get singleRun => boolean().withDefault(const Constant(false))();
}

@DataClassName('ReviewLogEntry')
class ReviewLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId => integer()();
  IntColumn get sessionId => integer()();
  IntColumn get reviewedAt => integer()();
  BoolColumn get wasCorrect => boolean()();
  TextColumn get grade => text()();
  IntColumn get responseMs => integer()();
  TextColumn get stateBefore => text().nullable()();
  TextColumn get stateAfter => text().nullable()();
  IntColumn get intervalBefore => integer().nullable()();
  IntColumn get intervalAfter => integer().nullable()();
  RealColumn get easeBefore => real().nullable()();
  RealColumn get easeAfter => real().nullable()();
  BoolColumn get wasNew => boolean()();
  TextColumn get reviewKind => text()();
}

@DataClassName('DailyStat')
class DailyStats extends Table {
  TextColumn get dateKey => text()();
  IntColumn get reviewsDone => integer().withDefault(const Constant(0))();
  IntColumn get correctDone => integer().withDefault(const Constant(0))();
  IntColumn get newSeen => integer().withDefault(const Constant(0))();
  IntColumn get timeMs => integer().withDefault(const Constant(0))();
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
  BoolColumn get goalMet => boolean().withDefault(const Constant(false))();
  IntColumn get goalValue => integer().nullable()();
  IntColumn get streakAfter => integer().nullable()();
  BoolColumn get freezeConsumed =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {dateKey};
}

@DataClassName('Achievement')
class Achievements extends Table {
  TextColumn get code => text()();
  IntColumn get unlockedAt => integer().nullable()();
  IntColumn get progress => integer().withDefault(const Constant(0))();
  BoolColumn get seen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {code};
}

@DataClassName('AppMetaEntry')
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ImportBatch')
class ImportBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceType => text()();
  TextColumn get sourceName => text()();
  TextColumn get packUid => text()();
  TextColumn get state =>
      text()(); // staged|validated|previewed|committing|committed|failed|cancelled
  IntColumn get createdAt => integer()();
  IntColumn get committedChunks => integer().withDefault(const Constant(0))();
  TextColumn get totalsJson => text().nullable()();
  TextColumn get errorSummary => text().nullable()();
}

@DataClassName('StagedQuestion')
class StagedQuestions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get batchId =>
      integer().references(ImportBatches, #id, onDelete: KeyAction.cascade)();
  IntColumn get rowNo => integer()();
  TextColumn get canonicalJson => text()();
  TextColumn get contentHash => text()();
  TextColumn get validationJson => text()();
  TextColumn get action => text()(); // add|update|remove|unchanged|skip
}

/// Pictures and videos the learner added to a question. Those of the pack are
/// in [Questions.mediaJson].
@DataClassName('Attachment')
class Attachments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId =>
      integer().references(Questions, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()(); // image|video

  /// The file's name in the media folder.
  TextColumn get path => text()();
  TextColumn get hash => text()();
  IntColumn get bytes => integer()();
  TextColumn get place =>
      text().withDefault(const Constant('question'))(); // question|explanation
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
}

@DataClassName('QuestionRevision')
class QuestionRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get questionId =>
      integer().references(Questions, #id, onDelete: KeyAction.cascade)();
  IntColumn get rev => integer()();
  TextColumn get contentJson => text()();
  IntColumn get sourceBatchId => integer().nullable()();
  IntColumn get createdAt => integer()();
}

@DataClassName('QuestionNote')
class QuestionNotes extends Table {
  IntColumn get questionId =>
      integer().references(Questions, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {questionId};
}

@DataClassName('Collection')
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// The one behind the star button. Its name is translated on screen, and it
  /// can't be renamed or deleted.
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@DataClassName('CollectionItem')
class CollectionItems extends Table {
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get questionId =>
      integer().references(Questions, #id, onDelete: KeyAction.cascade)();
  IntColumn get addedAt => integer()();

  @override
  Set<Column> get primaryKey => {collectionId, questionId};
}

@DataClassName('Certification')
class Certifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get examDate => integer().nullable()();
  IntColumn get targetScore => integer().nullable()();
  TextColumn get status => text().withDefault(
    const Constant('planned'),
  )(); // planned|scheduled|passed|failed
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@DataClassName('CertificationPack')
class CertificationPacks extends Table {
  IntColumn get certId =>
      integer().references(Certifications, #id, onDelete: KeyAction.cascade)();
  IntColumn get packId =>
      integer().references(Packs, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {certId, packId};
}
