// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'learning_dao.dart';

// ignore_for_file: type=lint
mixin _$LearningDaoMixin on DatabaseAccessor<QeDatabase> {
  $PacksTable get packs => attachedDatabase.packs;
  $TopicsTable get topics => attachedDatabase.topics;
  $QuestionsTable get questions => attachedDatabase.questions;
  $ReviewStatesTable get reviewStates => attachedDatabase.reviewStates;
  $SessionsTable get sessions => attachedDatabase.sessions;
  $ReviewLogTable get reviewLog => attachedDatabase.reviewLog;
  $DailyStatsTable get dailyStats => attachedDatabase.dailyStats;
  LearningDaoManager get managers => LearningDaoManager(this);
}

class LearningDaoManager {
  final _$LearningDaoMixin _db;
  LearningDaoManager(this._db);
  $$PacksTableTableManager get packs =>
      $$PacksTableTableManager(_db.attachedDatabase, _db.packs);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db.attachedDatabase, _db.topics);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db.attachedDatabase, _db.questions);
  $$ReviewStatesTableTableManager get reviewStates =>
      $$ReviewStatesTableTableManager(_db.attachedDatabase, _db.reviewStates);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db.attachedDatabase, _db.sessions);
  $$ReviewLogTableTableManager get reviewLog =>
      $$ReviewLogTableTableManager(_db.attachedDatabase, _db.reviewLog);
  $$DailyStatsTableTableManager get dailyStats =>
      $$DailyStatsTableTableManager(_db.attachedDatabase, _db.dailyStats);
}
