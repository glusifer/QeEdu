// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'questions_dao.dart';

// ignore_for_file: type=lint
mixin _$QuestionsDaoMixin on DatabaseAccessor<QeDatabase> {
  $PacksTable get packs => attachedDatabase.packs;
  $TopicsTable get topics => attachedDatabase.topics;
  $QuestionsTable get questions => attachedDatabase.questions;
  $ReviewStatesTable get reviewStates => attachedDatabase.reviewStates;
  QuestionsDaoManager get managers => QuestionsDaoManager(this);
}

class QuestionsDaoManager {
  final _$QuestionsDaoMixin _db;
  QuestionsDaoManager(this._db);
  $$PacksTableTableManager get packs =>
      $$PacksTableTableManager(_db.attachedDatabase, _db.packs);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db.attachedDatabase, _db.topics);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db.attachedDatabase, _db.questions);
  $$ReviewStatesTableTableManager get reviewStates =>
      $$ReviewStatesTableTableManager(_db.attachedDatabase, _db.reviewStates);
}
