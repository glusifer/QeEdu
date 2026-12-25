// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sessions_dao.dart';

// ignore_for_file: type=lint
mixin _$SessionsDaoMixin on DatabaseAccessor<QeDatabase> {
  $SessionsTable get sessions => attachedDatabase.sessions;
  $ReviewLogTable get reviewLog => attachedDatabase.reviewLog;
  SessionsDaoManager get managers => SessionsDaoManager(this);
}

class SessionsDaoManager {
  final _$SessionsDaoMixin _db;
  SessionsDaoManager(this._db);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db.attachedDatabase, _db.sessions);
  $$ReviewLogTableTableManager get reviewLog =>
      $$ReviewLogTableTableManager(_db.attachedDatabase, _db.reviewLog);
}
