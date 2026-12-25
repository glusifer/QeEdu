// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'packs_dao.dart';

// ignore_for_file: type=lint
mixin _$PacksDaoMixin on DatabaseAccessor<QeDatabase> {
  $PacksTable get packs => attachedDatabase.packs;
  $TopicsTable get topics => attachedDatabase.topics;
  PacksDaoManager get managers => PacksDaoManager(this);
}

class PacksDaoManager {
  final _$PacksDaoMixin _db;
  PacksDaoManager(this._db);
  $$PacksTableTableManager get packs =>
      $$PacksTableTableManager(_db.attachedDatabase, _db.packs);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db.attachedDatabase, _db.topics);
}
