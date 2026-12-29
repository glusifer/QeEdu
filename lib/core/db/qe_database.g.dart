// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'qe_database.dart';

// ignore_for_file: type=lint
class $PacksTable extends Packs with TableInfo<$PacksTable, Pack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _packUidMeta = const VerificationMeta(
    'packUid',
  );
  @override
  late final GeneratedColumn<String> packUid = GeneratedColumn<String>(
    'pack_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _certificationMeta = const VerificationMeta(
    'certification',
  );
  @override
  late final GeneratedColumn<String> certification = GeneratedColumn<String>(
    'certification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceFileMeta = const VerificationMeta(
    'sourceFile',
  );
  @override
  late final GeneratedColumn<String> sourceFile = GeneratedColumn<String>(
    'source_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPausedMeta = const VerificationMeta(
    'isPaused',
  );
  @override
  late final GeneratedColumn<bool> isPaused = GeneratedColumn<bool>(
    'is_paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<int> importedAt = GeneratedColumn<int>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packUid,
    title,
    certification,
    version,
    schemaVersion,
    language,
    author,
    description,
    sourceFile,
    questionCount,
    isArchived,
    isPaused,
    importedAt,
    updatedAt,
    deletedAt,
    overview,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pack_uid')) {
      context.handle(
        _packUidMeta,
        packUid.isAcceptableOrUnknown(data['pack_uid']!, _packUidMeta),
      );
    } else if (isInserting) {
      context.missing(_packUidMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('certification')) {
      context.handle(
        _certificationMeta,
        certification.isAcceptableOrUnknown(
          data['certification']!,
          _certificationMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('source_file')) {
      context.handle(
        _sourceFileMeta,
        sourceFile.isAcceptableOrUnknown(data['source_file']!, _sourceFileMeta),
      );
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_paused')) {
      context.handle(
        _isPausedMeta,
        isPaused.isAcceptableOrUnknown(data['is_paused']!, _isPausedMeta),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pack(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_uid'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      certification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}certification'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      sourceFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_file'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isPaused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paused'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
    );
  }

  @override
  $PacksTable createAlias(String alias) {
    return $PacksTable(attachedDatabase, alias);
  }
}

class Pack extends DataClass implements Insertable<Pack> {
  final int id;
  final String packUid;
  final String title;
  final String certification;
  final int version;
  final int schemaVersion;
  final String language;
  final String author;
  final String description;
  final String sourceFile;
  final int questionCount;
  final bool isArchived;

  /// The learner left the pack out of daily study: no new cards, no due
  /// reviews. It stays in the library and keeps its schedule.
  final bool isPaused;
  final int importedAt;
  final int updatedAt;
  final int? deletedAt;
  final String overview;
  const Pack({
    required this.id,
    required this.packUid,
    required this.title,
    required this.certification,
    required this.version,
    required this.schemaVersion,
    required this.language,
    required this.author,
    required this.description,
    required this.sourceFile,
    required this.questionCount,
    required this.isArchived,
    required this.isPaused,
    required this.importedAt,
    required this.updatedAt,
    this.deletedAt,
    required this.overview,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pack_uid'] = Variable<String>(packUid);
    map['title'] = Variable<String>(title);
    map['certification'] = Variable<String>(certification);
    map['version'] = Variable<int>(version);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['language'] = Variable<String>(language);
    map['author'] = Variable<String>(author);
    map['description'] = Variable<String>(description);
    map['source_file'] = Variable<String>(sourceFile);
    map['question_count'] = Variable<int>(questionCount);
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_paused'] = Variable<bool>(isPaused);
    map['imported_at'] = Variable<int>(importedAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['overview'] = Variable<String>(overview);
    return map;
  }

  PacksCompanion toCompanion(bool nullToAbsent) {
    return PacksCompanion(
      id: Value(id),
      packUid: Value(packUid),
      title: Value(title),
      certification: Value(certification),
      version: Value(version),
      schemaVersion: Value(schemaVersion),
      language: Value(language),
      author: Value(author),
      description: Value(description),
      sourceFile: Value(sourceFile),
      questionCount: Value(questionCount),
      isArchived: Value(isArchived),
      isPaused: Value(isPaused),
      importedAt: Value(importedAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      overview: Value(overview),
    );
  }

  factory Pack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pack(
      id: serializer.fromJson<int>(json['id']),
      packUid: serializer.fromJson<String>(json['packUid']),
      title: serializer.fromJson<String>(json['title']),
      certification: serializer.fromJson<String>(json['certification']),
      version: serializer.fromJson<int>(json['version']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      language: serializer.fromJson<String>(json['language']),
      author: serializer.fromJson<String>(json['author']),
      description: serializer.fromJson<String>(json['description']),
      sourceFile: serializer.fromJson<String>(json['sourceFile']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isPaused: serializer.fromJson<bool>(json['isPaused']),
      importedAt: serializer.fromJson<int>(json['importedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      overview: serializer.fromJson<String>(json['overview']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packUid': serializer.toJson<String>(packUid),
      'title': serializer.toJson<String>(title),
      'certification': serializer.toJson<String>(certification),
      'version': serializer.toJson<int>(version),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'language': serializer.toJson<String>(language),
      'author': serializer.toJson<String>(author),
      'description': serializer.toJson<String>(description),
      'sourceFile': serializer.toJson<String>(sourceFile),
      'questionCount': serializer.toJson<int>(questionCount),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isPaused': serializer.toJson<bool>(isPaused),
      'importedAt': serializer.toJson<int>(importedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'overview': serializer.toJson<String>(overview),
    };
  }

  Pack copyWith({
    int? id,
    String? packUid,
    String? title,
    String? certification,
    int? version,
    int? schemaVersion,
    String? language,
    String? author,
    String? description,
    String? sourceFile,
    int? questionCount,
    bool? isArchived,
    bool? isPaused,
    int? importedAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? overview,
  }) => Pack(
    id: id ?? this.id,
    packUid: packUid ?? this.packUid,
    title: title ?? this.title,
    certification: certification ?? this.certification,
    version: version ?? this.version,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    language: language ?? this.language,
    author: author ?? this.author,
    description: description ?? this.description,
    sourceFile: sourceFile ?? this.sourceFile,
    questionCount: questionCount ?? this.questionCount,
    isArchived: isArchived ?? this.isArchived,
    isPaused: isPaused ?? this.isPaused,
    importedAt: importedAt ?? this.importedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    overview: overview ?? this.overview,
  );
  Pack copyWithCompanion(PacksCompanion data) {
    return Pack(
      id: data.id.present ? data.id.value : this.id,
      packUid: data.packUid.present ? data.packUid.value : this.packUid,
      title: data.title.present ? data.title.value : this.title,
      certification: data.certification.present
          ? data.certification.value
          : this.certification,
      version: data.version.present ? data.version.value : this.version,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      language: data.language.present ? data.language.value : this.language,
      author: data.author.present ? data.author.value : this.author,
      description: data.description.present
          ? data.description.value
          : this.description,
      sourceFile: data.sourceFile.present
          ? data.sourceFile.value
          : this.sourceFile,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isPaused: data.isPaused.present ? data.isPaused.value : this.isPaused,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      overview: data.overview.present ? data.overview.value : this.overview,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pack(')
          ..write('id: $id, ')
          ..write('packUid: $packUid, ')
          ..write('title: $title, ')
          ..write('certification: $certification, ')
          ..write('version: $version, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('language: $language, ')
          ..write('author: $author, ')
          ..write('description: $description, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('questionCount: $questionCount, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPaused: $isPaused, ')
          ..write('importedAt: $importedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('overview: $overview')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packUid,
    title,
    certification,
    version,
    schemaVersion,
    language,
    author,
    description,
    sourceFile,
    questionCount,
    isArchived,
    isPaused,
    importedAt,
    updatedAt,
    deletedAt,
    overview,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pack &&
          other.id == this.id &&
          other.packUid == this.packUid &&
          other.title == this.title &&
          other.certification == this.certification &&
          other.version == this.version &&
          other.schemaVersion == this.schemaVersion &&
          other.language == this.language &&
          other.author == this.author &&
          other.description == this.description &&
          other.sourceFile == this.sourceFile &&
          other.questionCount == this.questionCount &&
          other.isArchived == this.isArchived &&
          other.isPaused == this.isPaused &&
          other.importedAt == this.importedAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.overview == this.overview);
}

class PacksCompanion extends UpdateCompanion<Pack> {
  final Value<int> id;
  final Value<String> packUid;
  final Value<String> title;
  final Value<String> certification;
  final Value<int> version;
  final Value<int> schemaVersion;
  final Value<String> language;
  final Value<String> author;
  final Value<String> description;
  final Value<String> sourceFile;
  final Value<int> questionCount;
  final Value<bool> isArchived;
  final Value<bool> isPaused;
  final Value<int> importedAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> overview;
  const PacksCompanion({
    this.id = const Value.absent(),
    this.packUid = const Value.absent(),
    this.title = const Value.absent(),
    this.certification = const Value.absent(),
    this.version = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.language = const Value.absent(),
    this.author = const Value.absent(),
    this.description = const Value.absent(),
    this.sourceFile = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.overview = const Value.absent(),
  });
  PacksCompanion.insert({
    this.id = const Value.absent(),
    required String packUid,
    required String title,
    this.certification = const Value.absent(),
    this.version = const Value.absent(),
    required int schemaVersion,
    this.language = const Value.absent(),
    this.author = const Value.absent(),
    this.description = const Value.absent(),
    this.sourceFile = const Value.absent(),
    required int questionCount,
    this.isArchived = const Value.absent(),
    this.isPaused = const Value.absent(),
    required int importedAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.overview = const Value.absent(),
  }) : packUid = Value(packUid),
       title = Value(title),
       schemaVersion = Value(schemaVersion),
       questionCount = Value(questionCount),
       importedAt = Value(importedAt),
       updatedAt = Value(updatedAt);
  static Insertable<Pack> custom({
    Expression<int>? id,
    Expression<String>? packUid,
    Expression<String>? title,
    Expression<String>? certification,
    Expression<int>? version,
    Expression<int>? schemaVersion,
    Expression<String>? language,
    Expression<String>? author,
    Expression<String>? description,
    Expression<String>? sourceFile,
    Expression<int>? questionCount,
    Expression<bool>? isArchived,
    Expression<bool>? isPaused,
    Expression<int>? importedAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? overview,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packUid != null) 'pack_uid': packUid,
      if (title != null) 'title': title,
      if (certification != null) 'certification': certification,
      if (version != null) 'version': version,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (language != null) 'language': language,
      if (author != null) 'author': author,
      if (description != null) 'description': description,
      if (sourceFile != null) 'source_file': sourceFile,
      if (questionCount != null) 'question_count': questionCount,
      if (isArchived != null) 'is_archived': isArchived,
      if (isPaused != null) 'is_paused': isPaused,
      if (importedAt != null) 'imported_at': importedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (overview != null) 'overview': overview,
    });
  }

  PacksCompanion copyWith({
    Value<int>? id,
    Value<String>? packUid,
    Value<String>? title,
    Value<String>? certification,
    Value<int>? version,
    Value<int>? schemaVersion,
    Value<String>? language,
    Value<String>? author,
    Value<String>? description,
    Value<String>? sourceFile,
    Value<int>? questionCount,
    Value<bool>? isArchived,
    Value<bool>? isPaused,
    Value<int>? importedAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? overview,
  }) {
    return PacksCompanion(
      id: id ?? this.id,
      packUid: packUid ?? this.packUid,
      title: title ?? this.title,
      certification: certification ?? this.certification,
      version: version ?? this.version,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      language: language ?? this.language,
      author: author ?? this.author,
      description: description ?? this.description,
      sourceFile: sourceFile ?? this.sourceFile,
      questionCount: questionCount ?? this.questionCount,
      isArchived: isArchived ?? this.isArchived,
      isPaused: isPaused ?? this.isPaused,
      importedAt: importedAt ?? this.importedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      overview: overview ?? this.overview,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packUid.present) {
      map['pack_uid'] = Variable<String>(packUid.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (certification.present) {
      map['certification'] = Variable<String>(certification.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sourceFile.present) {
      map['source_file'] = Variable<String>(sourceFile.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isPaused.present) {
      map['is_paused'] = Variable<bool>(isPaused.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<int>(importedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PacksCompanion(')
          ..write('id: $id, ')
          ..write('packUid: $packUid, ')
          ..write('title: $title, ')
          ..write('certification: $certification, ')
          ..write('version: $version, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('language: $language, ')
          ..write('author: $author, ')
          ..write('description: $description, ')
          ..write('sourceFile: $sourceFile, ')
          ..write('questionCount: $questionCount, ')
          ..write('isArchived: $isArchived, ')
          ..write('isPaused: $isPaused, ')
          ..write('importedAt: $importedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('overview: $overview')
          ..write(')'))
        .toString();
  }
}

class $TopicsTable extends Topics with TableInfo<$TopicsTable, Topic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TopicsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<int> packId = GeneratedColumn<int>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES packs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _keyPointsMeta = const VerificationMeta(
    'keyPoints',
  );
  @override
  late final GeneratedColumn<String> keyPoints = GeneratedColumn<String>(
    'key_points',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _whyEssentialMeta = const VerificationMeta(
    'whyEssential',
  );
  @override
  late final GeneratedColumn<String> whyEssential = GeneratedColumn<String>(
    'why_essential',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _introSeenMeta = const VerificationMeta(
    'introSeen',
  );
  @override
  late final GeneratedColumn<bool> introSeen = GeneratedColumn<bool>(
    'intro_seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("intro_seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packId,
    name,
    sortOrder,
    summary,
    keyPoints,
    whyEssential,
    introSeen,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topics';
  @override
  VerificationContext validateIntegrity(
    Insertable<Topic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('key_points')) {
      context.handle(
        _keyPointsMeta,
        keyPoints.isAcceptableOrUnknown(data['key_points']!, _keyPointsMeta),
      );
    }
    if (data.containsKey('why_essential')) {
      context.handle(
        _whyEssentialMeta,
        whyEssential.isAcceptableOrUnknown(
          data['why_essential']!,
          _whyEssentialMeta,
        ),
      );
    }
    if (data.containsKey('intro_seen')) {
      context.handle(
        _introSeenMeta,
        introSeen.isAcceptableOrUnknown(data['intro_seen']!, _introSeenMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {packId, name},
  ];
  @override
  Topic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Topic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      keyPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_points'],
      )!,
      whyEssential: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why_essential'],
      )!,
      introSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}intro_seen'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TopicsTable createAlias(String alias) {
    return $TopicsTable(attachedDatabase, alias);
  }
}

class Topic extends DataClass implements Insertable<Topic> {
  final int id;
  final int packId;
  final String name;
  final int sortOrder;
  final String summary;
  final String keyPoints;
  final String whyEssential;
  final bool introSeen;
  final int? updatedAt;
  final int? deletedAt;
  const Topic({
    required this.id,
    required this.packId,
    required this.name,
    required this.sortOrder,
    required this.summary,
    required this.keyPoints,
    required this.whyEssential,
    required this.introSeen,
    this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pack_id'] = Variable<int>(packId);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['summary'] = Variable<String>(summary);
    map['key_points'] = Variable<String>(keyPoints);
    map['why_essential'] = Variable<String>(whyEssential);
    map['intro_seen'] = Variable<bool>(introSeen);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TopicsCompanion toCompanion(bool nullToAbsent) {
    return TopicsCompanion(
      id: Value(id),
      packId: Value(packId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      summary: Value(summary),
      keyPoints: Value(keyPoints),
      whyEssential: Value(whyEssential),
      introSeen: Value(introSeen),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Topic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Topic(
      id: serializer.fromJson<int>(json['id']),
      packId: serializer.fromJson<int>(json['packId']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      summary: serializer.fromJson<String>(json['summary']),
      keyPoints: serializer.fromJson<String>(json['keyPoints']),
      whyEssential: serializer.fromJson<String>(json['whyEssential']),
      introSeen: serializer.fromJson<bool>(json['introSeen']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packId': serializer.toJson<int>(packId),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'summary': serializer.toJson<String>(summary),
      'keyPoints': serializer.toJson<String>(keyPoints),
      'whyEssential': serializer.toJson<String>(whyEssential),
      'introSeen': serializer.toJson<bool>(introSeen),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Topic copyWith({
    int? id,
    int? packId,
    String? name,
    int? sortOrder,
    String? summary,
    String? keyPoints,
    String? whyEssential,
    bool? introSeen,
    Value<int?> updatedAt = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => Topic(
    id: id ?? this.id,
    packId: packId ?? this.packId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    summary: summary ?? this.summary,
    keyPoints: keyPoints ?? this.keyPoints,
    whyEssential: whyEssential ?? this.whyEssential,
    introSeen: introSeen ?? this.introSeen,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Topic copyWithCompanion(TopicsCompanion data) {
    return Topic(
      id: data.id.present ? data.id.value : this.id,
      packId: data.packId.present ? data.packId.value : this.packId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      summary: data.summary.present ? data.summary.value : this.summary,
      keyPoints: data.keyPoints.present ? data.keyPoints.value : this.keyPoints,
      whyEssential: data.whyEssential.present
          ? data.whyEssential.value
          : this.whyEssential,
      introSeen: data.introSeen.present ? data.introSeen.value : this.introSeen,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Topic(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('summary: $summary, ')
          ..write('keyPoints: $keyPoints, ')
          ..write('whyEssential: $whyEssential, ')
          ..write('introSeen: $introSeen, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packId,
    name,
    sortOrder,
    summary,
    keyPoints,
    whyEssential,
    introSeen,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Topic &&
          other.id == this.id &&
          other.packId == this.packId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.summary == this.summary &&
          other.keyPoints == this.keyPoints &&
          other.whyEssential == this.whyEssential &&
          other.introSeen == this.introSeen &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TopicsCompanion extends UpdateCompanion<Topic> {
  final Value<int> id;
  final Value<int> packId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<String> summary;
  final Value<String> keyPoints;
  final Value<String> whyEssential;
  final Value<bool> introSeen;
  final Value<int?> updatedAt;
  final Value<int?> deletedAt;
  const TopicsCompanion({
    this.id = const Value.absent(),
    this.packId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.summary = const Value.absent(),
    this.keyPoints = const Value.absent(),
    this.whyEssential = const Value.absent(),
    this.introSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  TopicsCompanion.insert({
    this.id = const Value.absent(),
    required int packId,
    required String name,
    required int sortOrder,
    this.summary = const Value.absent(),
    this.keyPoints = const Value.absent(),
    this.whyEssential = const Value.absent(),
    this.introSeen = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  }) : packId = Value(packId),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<Topic> custom({
    Expression<int>? id,
    Expression<int>? packId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<String>? summary,
    Expression<String>? keyPoints,
    Expression<String>? whyEssential,
    Expression<bool>? introSeen,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packId != null) 'pack_id': packId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (summary != null) 'summary': summary,
      if (keyPoints != null) 'key_points': keyPoints,
      if (whyEssential != null) 'why_essential': whyEssential,
      if (introSeen != null) 'intro_seen': introSeen,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  TopicsCompanion copyWith({
    Value<int>? id,
    Value<int>? packId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<String>? summary,
    Value<String>? keyPoints,
    Value<String>? whyEssential,
    Value<bool>? introSeen,
    Value<int?>? updatedAt,
    Value<int?>? deletedAt,
  }) {
    return TopicsCompanion(
      id: id ?? this.id,
      packId: packId ?? this.packId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      whyEssential: whyEssential ?? this.whyEssential,
      introSeen: introSeen ?? this.introSeen,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<int>(packId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (keyPoints.present) {
      map['key_points'] = Variable<String>(keyPoints.value);
    }
    if (whyEssential.present) {
      map['why_essential'] = Variable<String>(whyEssential.value);
    }
    if (introSeen.present) {
      map['intro_seen'] = Variable<bool>(introSeen.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicsCompanion(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('summary: $summary, ')
          ..write('keyPoints: $keyPoints, ')
          ..write('whyEssential: $whyEssential, ')
          ..write('introSeen: $introSeen, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $QuestionsTable extends Questions
    with TableInfo<$QuestionsTable, Question> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<int> packId = GeneratedColumn<int>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES packs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<int> topicId = GeneratedColumn<int>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES topics (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionUidMeta = const VerificationMeta(
    'questionUid',
  );
  @override
  late final GeneratedColumn<String> questionUid = GeneratedColumn<String>(
    'question_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtypeMeta = const VerificationMeta('qtype');
  @override
  late final GeneratedColumn<String> qtype = GeneratedColumn<String>(
    'qtype',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctJsonMeta = const VerificationMeta(
    'correctJson',
  );
  @override
  late final GeneratedColumn<String> correctJson = GeneratedColumn<String>(
    'correct_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _subtopicMeta = const VerificationMeta(
    'subtopic',
  );
  @override
  late final GeneratedColumn<String> subtopic = GeneratedColumn<String>(
    'subtopic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packId,
    topicId,
    questionUid,
    contentHash,
    qtype,
    stem,
    optionsJson,
    correctJson,
    explanation,
    reference,
    subtopic,
    difficulty,
    tags,
    mediaJson,
    isActive,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Question> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('question_uid')) {
      context.handle(
        _questionUidMeta,
        questionUid.isAcceptableOrUnknown(
          data['question_uid']!,
          _questionUidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionUidMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('qtype')) {
      context.handle(
        _qtypeMeta,
        qtype.isAcceptableOrUnknown(data['qtype']!, _qtypeMeta),
      );
    } else if (isInserting) {
      context.missing(_qtypeMeta);
    }
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('correct_json')) {
      context.handle(
        _correctJsonMeta,
        correctJson.isAcceptableOrUnknown(
          data['correct_json']!,
          _correctJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctJsonMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('subtopic')) {
      context.handle(
        _subtopicMeta,
        subtopic.isAcceptableOrUnknown(data['subtopic']!, _subtopicMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}topic_id'],
      )!,
      questionUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_uid'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      qtype: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qtype'],
      )!,
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      correctJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_json'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
      subtopic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtopic'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }
}

class Question extends DataClass implements Insertable<Question> {
  final int id;
  final int packId;
  final int topicId;
  final String questionUid;
  final String contentHash;
  final String qtype;
  final String stem;
  final String optionsJson;
  final String correctJson;
  final String explanation;
  final String reference;
  final String subtopic;
  final int difficulty;
  final String tags;
  final String mediaJson;
  final bool isActive;
  final int? updatedAt;
  final int? deletedAt;
  const Question({
    required this.id,
    required this.packId,
    required this.topicId,
    required this.questionUid,
    required this.contentHash,
    required this.qtype,
    required this.stem,
    required this.optionsJson,
    required this.correctJson,
    required this.explanation,
    required this.reference,
    required this.subtopic,
    required this.difficulty,
    required this.tags,
    required this.mediaJson,
    required this.isActive,
    this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pack_id'] = Variable<int>(packId);
    map['topic_id'] = Variable<int>(topicId);
    map['question_uid'] = Variable<String>(questionUid);
    map['content_hash'] = Variable<String>(contentHash);
    map['qtype'] = Variable<String>(qtype);
    map['stem'] = Variable<String>(stem);
    map['options_json'] = Variable<String>(optionsJson);
    map['correct_json'] = Variable<String>(correctJson);
    map['explanation'] = Variable<String>(explanation);
    map['reference'] = Variable<String>(reference);
    map['subtopic'] = Variable<String>(subtopic);
    map['difficulty'] = Variable<int>(difficulty);
    map['tags'] = Variable<String>(tags);
    map['media_json'] = Variable<String>(mediaJson);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      packId: Value(packId),
      topicId: Value(topicId),
      questionUid: Value(questionUid),
      contentHash: Value(contentHash),
      qtype: Value(qtype),
      stem: Value(stem),
      optionsJson: Value(optionsJson),
      correctJson: Value(correctJson),
      explanation: Value(explanation),
      reference: Value(reference),
      subtopic: Value(subtopic),
      difficulty: Value(difficulty),
      tags: Value(tags),
      mediaJson: Value(mediaJson),
      isActive: Value(isActive),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Question.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Question(
      id: serializer.fromJson<int>(json['id']),
      packId: serializer.fromJson<int>(json['packId']),
      topicId: serializer.fromJson<int>(json['topicId']),
      questionUid: serializer.fromJson<String>(json['questionUid']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      qtype: serializer.fromJson<String>(json['qtype']),
      stem: serializer.fromJson<String>(json['stem']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      correctJson: serializer.fromJson<String>(json['correctJson']),
      explanation: serializer.fromJson<String>(json['explanation']),
      reference: serializer.fromJson<String>(json['reference']),
      subtopic: serializer.fromJson<String>(json['subtopic']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      tags: serializer.fromJson<String>(json['tags']),
      mediaJson: serializer.fromJson<String>(json['mediaJson']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packId': serializer.toJson<int>(packId),
      'topicId': serializer.toJson<int>(topicId),
      'questionUid': serializer.toJson<String>(questionUid),
      'contentHash': serializer.toJson<String>(contentHash),
      'qtype': serializer.toJson<String>(qtype),
      'stem': serializer.toJson<String>(stem),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'correctJson': serializer.toJson<String>(correctJson),
      'explanation': serializer.toJson<String>(explanation),
      'reference': serializer.toJson<String>(reference),
      'subtopic': serializer.toJson<String>(subtopic),
      'difficulty': serializer.toJson<int>(difficulty),
      'tags': serializer.toJson<String>(tags),
      'mediaJson': serializer.toJson<String>(mediaJson),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<int?>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Question copyWith({
    int? id,
    int? packId,
    int? topicId,
    String? questionUid,
    String? contentHash,
    String? qtype,
    String? stem,
    String? optionsJson,
    String? correctJson,
    String? explanation,
    String? reference,
    String? subtopic,
    int? difficulty,
    String? tags,
    String? mediaJson,
    bool? isActive,
    Value<int?> updatedAt = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
  }) => Question(
    id: id ?? this.id,
    packId: packId ?? this.packId,
    topicId: topicId ?? this.topicId,
    questionUid: questionUid ?? this.questionUid,
    contentHash: contentHash ?? this.contentHash,
    qtype: qtype ?? this.qtype,
    stem: stem ?? this.stem,
    optionsJson: optionsJson ?? this.optionsJson,
    correctJson: correctJson ?? this.correctJson,
    explanation: explanation ?? this.explanation,
    reference: reference ?? this.reference,
    subtopic: subtopic ?? this.subtopic,
    difficulty: difficulty ?? this.difficulty,
    tags: tags ?? this.tags,
    mediaJson: mediaJson ?? this.mediaJson,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Question copyWithCompanion(QuestionsCompanion data) {
    return Question(
      id: data.id.present ? data.id.value : this.id,
      packId: data.packId.present ? data.packId.value : this.packId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      questionUid: data.questionUid.present
          ? data.questionUid.value
          : this.questionUid,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      qtype: data.qtype.present ? data.qtype.value : this.qtype,
      stem: data.stem.present ? data.stem.value : this.stem,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      correctJson: data.correctJson.present
          ? data.correctJson.value
          : this.correctJson,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      reference: data.reference.present ? data.reference.value : this.reference,
      subtopic: data.subtopic.present ? data.subtopic.value : this.subtopic,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      tags: data.tags.present ? data.tags.value : this.tags,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Question(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('topicId: $topicId, ')
          ..write('questionUid: $questionUid, ')
          ..write('contentHash: $contentHash, ')
          ..write('qtype: $qtype, ')
          ..write('stem: $stem, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctJson: $correctJson, ')
          ..write('explanation: $explanation, ')
          ..write('reference: $reference, ')
          ..write('subtopic: $subtopic, ')
          ..write('difficulty: $difficulty, ')
          ..write('tags: $tags, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packId,
    topicId,
    questionUid,
    contentHash,
    qtype,
    stem,
    optionsJson,
    correctJson,
    explanation,
    reference,
    subtopic,
    difficulty,
    tags,
    mediaJson,
    isActive,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Question &&
          other.id == this.id &&
          other.packId == this.packId &&
          other.topicId == this.topicId &&
          other.questionUid == this.questionUid &&
          other.contentHash == this.contentHash &&
          other.qtype == this.qtype &&
          other.stem == this.stem &&
          other.optionsJson == this.optionsJson &&
          other.correctJson == this.correctJson &&
          other.explanation == this.explanation &&
          other.reference == this.reference &&
          other.subtopic == this.subtopic &&
          other.difficulty == this.difficulty &&
          other.tags == this.tags &&
          other.mediaJson == this.mediaJson &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<int> id;
  final Value<int> packId;
  final Value<int> topicId;
  final Value<String> questionUid;
  final Value<String> contentHash;
  final Value<String> qtype;
  final Value<String> stem;
  final Value<String> optionsJson;
  final Value<String> correctJson;
  final Value<String> explanation;
  final Value<String> reference;
  final Value<String> subtopic;
  final Value<int> difficulty;
  final Value<String> tags;
  final Value<String> mediaJson;
  final Value<bool> isActive;
  final Value<int?> updatedAt;
  final Value<int?> deletedAt;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.packId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.questionUid = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.qtype = const Value.absent(),
    this.stem = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.correctJson = const Value.absent(),
    this.explanation = const Value.absent(),
    this.reference = const Value.absent(),
    this.subtopic = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.tags = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  QuestionsCompanion.insert({
    this.id = const Value.absent(),
    required int packId,
    required int topicId,
    required String questionUid,
    required String contentHash,
    required String qtype,
    required String stem,
    required String optionsJson,
    required String correctJson,
    this.explanation = const Value.absent(),
    this.reference = const Value.absent(),
    this.subtopic = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.tags = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  }) : packId = Value(packId),
       topicId = Value(topicId),
       questionUid = Value(questionUid),
       contentHash = Value(contentHash),
       qtype = Value(qtype),
       stem = Value(stem),
       optionsJson = Value(optionsJson),
       correctJson = Value(correctJson);
  static Insertable<Question> custom({
    Expression<int>? id,
    Expression<int>? packId,
    Expression<int>? topicId,
    Expression<String>? questionUid,
    Expression<String>? contentHash,
    Expression<String>? qtype,
    Expression<String>? stem,
    Expression<String>? optionsJson,
    Expression<String>? correctJson,
    Expression<String>? explanation,
    Expression<String>? reference,
    Expression<String>? subtopic,
    Expression<int>? difficulty,
    Expression<String>? tags,
    Expression<String>? mediaJson,
    Expression<bool>? isActive,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packId != null) 'pack_id': packId,
      if (topicId != null) 'topic_id': topicId,
      if (questionUid != null) 'question_uid': questionUid,
      if (contentHash != null) 'content_hash': contentHash,
      if (qtype != null) 'qtype': qtype,
      if (stem != null) 'stem': stem,
      if (optionsJson != null) 'options_json': optionsJson,
      if (correctJson != null) 'correct_json': correctJson,
      if (explanation != null) 'explanation': explanation,
      if (reference != null) 'reference': reference,
      if (subtopic != null) 'subtopic': subtopic,
      if (difficulty != null) 'difficulty': difficulty,
      if (tags != null) 'tags': tags,
      if (mediaJson != null) 'media_json': mediaJson,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  QuestionsCompanion copyWith({
    Value<int>? id,
    Value<int>? packId,
    Value<int>? topicId,
    Value<String>? questionUid,
    Value<String>? contentHash,
    Value<String>? qtype,
    Value<String>? stem,
    Value<String>? optionsJson,
    Value<String>? correctJson,
    Value<String>? explanation,
    Value<String>? reference,
    Value<String>? subtopic,
    Value<int>? difficulty,
    Value<String>? tags,
    Value<String>? mediaJson,
    Value<bool>? isActive,
    Value<int?>? updatedAt,
    Value<int?>? deletedAt,
  }) {
    return QuestionsCompanion(
      id: id ?? this.id,
      packId: packId ?? this.packId,
      topicId: topicId ?? this.topicId,
      questionUid: questionUid ?? this.questionUid,
      contentHash: contentHash ?? this.contentHash,
      qtype: qtype ?? this.qtype,
      stem: stem ?? this.stem,
      optionsJson: optionsJson ?? this.optionsJson,
      correctJson: correctJson ?? this.correctJson,
      explanation: explanation ?? this.explanation,
      reference: reference ?? this.reference,
      subtopic: subtopic ?? this.subtopic,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? this.tags,
      mediaJson: mediaJson ?? this.mediaJson,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<int>(packId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<int>(topicId.value);
    }
    if (questionUid.present) {
      map['question_uid'] = Variable<String>(questionUid.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (qtype.present) {
      map['qtype'] = Variable<String>(qtype.value);
    }
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (correctJson.present) {
      map['correct_json'] = Variable<String>(correctJson.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (subtopic.present) {
      map['subtopic'] = Variable<String>(subtopic.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('packId: $packId, ')
          ..write('topicId: $topicId, ')
          ..write('questionUid: $questionUid, ')
          ..write('contentHash: $contentHash, ')
          ..write('qtype: $qtype, ')
          ..write('stem: $stem, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctJson: $correctJson, ')
          ..write('explanation: $explanation, ')
          ..write('reference: $reference, ')
          ..write('subtopic: $subtopic, ')
          ..write('difficulty: $difficulty, ')
          ..write('tags: $tags, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $ReviewStatesTable extends ReviewStates
    with TableInfo<$ReviewStatesTable, ReviewState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _srsStateMeta = const VerificationMeta(
    'srsState',
  );
  @override
  late final GeneratedColumn<String> srsState = GeneratedColumn<String>(
    'srs_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _learningStepMeta = const VerificationMeta(
    'learningStep',
  );
  @override
  late final GeneratedColumn<int> learningStep = GeneratedColumn<int>(
    'learning_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeMeta = const VerificationMeta('ease');
  @override
  late final GeneratedColumn<double> ease = GeneratedColumn<double>(
    'ease',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _consecutiveCorrectMeta =
      const VerificationMeta('consecutiveCorrect');
  @override
  late final GeneratedColumn<int> consecutiveCorrect = GeneratedColumn<int>(
    'consecutive_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isWeakMeta = const VerificationMeta('isWeak');
  @override
  late final GeneratedColumn<bool> isWeak = GeneratedColumn<bool>(
    'is_weak',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_weak" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weakSetAtMeta = const VerificationMeta(
    'weakSetAt',
  );
  @override
  late final GeneratedColumn<int> weakSetAt = GeneratedColumn<int>(
    'weak_set_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSuspendedMeta = const VerificationMeta(
    'isSuspended',
  );
  @override
  late final GeneratedColumn<bool> isSuspended = GeneratedColumn<bool>(
    'is_suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<int> lastReviewedAt = GeneratedColumn<int>(
    'last_reviewed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstLearnedAtMeta = const VerificationMeta(
    'firstLearnedAt',
  );
  @override
  late final GeneratedColumn<int> firstLearnedAt = GeneratedColumn<int>(
    'first_learned_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    srsState,
    learningStep,
    ease,
    intervalDays,
    dueAt,
    repetitions,
    lapses,
    consecutiveCorrect,
    isWeak,
    weakSetAt,
    isSuspended,
    lastReviewedAt,
    firstLearnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    }
    if (data.containsKey('srs_state')) {
      context.handle(
        _srsStateMeta,
        srsState.isAcceptableOrUnknown(data['srs_state']!, _srsStateMeta),
      );
    } else if (isInserting) {
      context.missing(_srsStateMeta);
    }
    if (data.containsKey('learning_step')) {
      context.handle(
        _learningStepMeta,
        learningStep.isAcceptableOrUnknown(
          data['learning_step']!,
          _learningStepMeta,
        ),
      );
    }
    if (data.containsKey('ease')) {
      context.handle(
        _easeMeta,
        ease.isAcceptableOrUnknown(data['ease']!, _easeMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('consecutive_correct')) {
      context.handle(
        _consecutiveCorrectMeta,
        consecutiveCorrect.isAcceptableOrUnknown(
          data['consecutive_correct']!,
          _consecutiveCorrectMeta,
        ),
      );
    }
    if (data.containsKey('is_weak')) {
      context.handle(
        _isWeakMeta,
        isWeak.isAcceptableOrUnknown(data['is_weak']!, _isWeakMeta),
      );
    }
    if (data.containsKey('weak_set_at')) {
      context.handle(
        _weakSetAtMeta,
        weakSetAt.isAcceptableOrUnknown(data['weak_set_at']!, _weakSetAtMeta),
      );
    }
    if (data.containsKey('is_suspended')) {
      context.handle(
        _isSuspendedMeta,
        isSuspended.isAcceptableOrUnknown(
          data['is_suspended']!,
          _isSuspendedMeta,
        ),
      );
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('first_learned_at')) {
      context.handle(
        _firstLearnedAtMeta,
        firstLearnedAt.isAcceptableOrUnknown(
          data['first_learned_at']!,
          _firstLearnedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  ReviewState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewState(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      srsState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}srs_state'],
      )!,
      learningStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learning_step'],
      )!,
      ease: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      ),
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      consecutiveCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_correct'],
      )!,
      isWeak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_weak'],
      )!,
      weakSetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weak_set_at'],
      ),
      isSuspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_suspended'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      firstLearnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_learned_at'],
      ),
    );
  }

  @override
  $ReviewStatesTable createAlias(String alias) {
    return $ReviewStatesTable(attachedDatabase, alias);
  }
}

class ReviewState extends DataClass implements Insertable<ReviewState> {
  final int questionId;
  final String srsState;
  final int learningStep;
  final double ease;
  final int intervalDays;
  final int? dueAt;
  final int repetitions;
  final int lapses;
  final int consecutiveCorrect;
  final bool isWeak;
  final int? weakSetAt;
  final bool isSuspended;
  final int? lastReviewedAt;
  final int? firstLearnedAt;
  const ReviewState({
    required this.questionId,
    required this.srsState,
    required this.learningStep,
    required this.ease,
    required this.intervalDays,
    this.dueAt,
    required this.repetitions,
    required this.lapses,
    required this.consecutiveCorrect,
    required this.isWeak,
    this.weakSetAt,
    required this.isSuspended,
    this.lastReviewedAt,
    this.firstLearnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<int>(questionId);
    map['srs_state'] = Variable<String>(srsState);
    map['learning_step'] = Variable<int>(learningStep);
    map['ease'] = Variable<double>(ease);
    map['interval_days'] = Variable<int>(intervalDays);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>(dueAt);
    }
    map['repetitions'] = Variable<int>(repetitions);
    map['lapses'] = Variable<int>(lapses);
    map['consecutive_correct'] = Variable<int>(consecutiveCorrect);
    map['is_weak'] = Variable<bool>(isWeak);
    if (!nullToAbsent || weakSetAt != null) {
      map['weak_set_at'] = Variable<int>(weakSetAt);
    }
    map['is_suspended'] = Variable<bool>(isSuspended);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt);
    }
    if (!nullToAbsent || firstLearnedAt != null) {
      map['first_learned_at'] = Variable<int>(firstLearnedAt);
    }
    return map;
  }

  ReviewStatesCompanion toCompanion(bool nullToAbsent) {
    return ReviewStatesCompanion(
      questionId: Value(questionId),
      srsState: Value(srsState),
      learningStep: Value(learningStep),
      ease: Value(ease),
      intervalDays: Value(intervalDays),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      repetitions: Value(repetitions),
      lapses: Value(lapses),
      consecutiveCorrect: Value(consecutiveCorrect),
      isWeak: Value(isWeak),
      weakSetAt: weakSetAt == null && nullToAbsent
          ? const Value.absent()
          : Value(weakSetAt),
      isSuspended: Value(isSuspended),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      firstLearnedAt: firstLearnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstLearnedAt),
    );
  }

  factory ReviewState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewState(
      questionId: serializer.fromJson<int>(json['questionId']),
      srsState: serializer.fromJson<String>(json['srsState']),
      learningStep: serializer.fromJson<int>(json['learningStep']),
      ease: serializer.fromJson<double>(json['ease']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      dueAt: serializer.fromJson<int?>(json['dueAt']),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      lapses: serializer.fromJson<int>(json['lapses']),
      consecutiveCorrect: serializer.fromJson<int>(json['consecutiveCorrect']),
      isWeak: serializer.fromJson<bool>(json['isWeak']),
      weakSetAt: serializer.fromJson<int?>(json['weakSetAt']),
      isSuspended: serializer.fromJson<bool>(json['isSuspended']),
      lastReviewedAt: serializer.fromJson<int?>(json['lastReviewedAt']),
      firstLearnedAt: serializer.fromJson<int?>(json['firstLearnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<int>(questionId),
      'srsState': serializer.toJson<String>(srsState),
      'learningStep': serializer.toJson<int>(learningStep),
      'ease': serializer.toJson<double>(ease),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'dueAt': serializer.toJson<int?>(dueAt),
      'repetitions': serializer.toJson<int>(repetitions),
      'lapses': serializer.toJson<int>(lapses),
      'consecutiveCorrect': serializer.toJson<int>(consecutiveCorrect),
      'isWeak': serializer.toJson<bool>(isWeak),
      'weakSetAt': serializer.toJson<int?>(weakSetAt),
      'isSuspended': serializer.toJson<bool>(isSuspended),
      'lastReviewedAt': serializer.toJson<int?>(lastReviewedAt),
      'firstLearnedAt': serializer.toJson<int?>(firstLearnedAt),
    };
  }

  ReviewState copyWith({
    int? questionId,
    String? srsState,
    int? learningStep,
    double? ease,
    int? intervalDays,
    Value<int?> dueAt = const Value.absent(),
    int? repetitions,
    int? lapses,
    int? consecutiveCorrect,
    bool? isWeak,
    Value<int?> weakSetAt = const Value.absent(),
    bool? isSuspended,
    Value<int?> lastReviewedAt = const Value.absent(),
    Value<int?> firstLearnedAt = const Value.absent(),
  }) => ReviewState(
    questionId: questionId ?? this.questionId,
    srsState: srsState ?? this.srsState,
    learningStep: learningStep ?? this.learningStep,
    ease: ease ?? this.ease,
    intervalDays: intervalDays ?? this.intervalDays,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    repetitions: repetitions ?? this.repetitions,
    lapses: lapses ?? this.lapses,
    consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
    isWeak: isWeak ?? this.isWeak,
    weakSetAt: weakSetAt.present ? weakSetAt.value : this.weakSetAt,
    isSuspended: isSuspended ?? this.isSuspended,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    firstLearnedAt: firstLearnedAt.present
        ? firstLearnedAt.value
        : this.firstLearnedAt,
  );
  ReviewState copyWithCompanion(ReviewStatesCompanion data) {
    return ReviewState(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      srsState: data.srsState.present ? data.srsState.value : this.srsState,
      learningStep: data.learningStep.present
          ? data.learningStep.value
          : this.learningStep,
      ease: data.ease.present ? data.ease.value : this.ease,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      consecutiveCorrect: data.consecutiveCorrect.present
          ? data.consecutiveCorrect.value
          : this.consecutiveCorrect,
      isWeak: data.isWeak.present ? data.isWeak.value : this.isWeak,
      weakSetAt: data.weakSetAt.present ? data.weakSetAt.value : this.weakSetAt,
      isSuspended: data.isSuspended.present
          ? data.isSuspended.value
          : this.isSuspended,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      firstLearnedAt: data.firstLearnedAt.present
          ? data.firstLearnedAt.value
          : this.firstLearnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewState(')
          ..write('questionId: $questionId, ')
          ..write('srsState: $srsState, ')
          ..write('learningStep: $learningStep, ')
          ..write('ease: $ease, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('dueAt: $dueAt, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('isWeak: $isWeak, ')
          ..write('weakSetAt: $weakSetAt, ')
          ..write('isSuspended: $isSuspended, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('firstLearnedAt: $firstLearnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    questionId,
    srsState,
    learningStep,
    ease,
    intervalDays,
    dueAt,
    repetitions,
    lapses,
    consecutiveCorrect,
    isWeak,
    weakSetAt,
    isSuspended,
    lastReviewedAt,
    firstLearnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewState &&
          other.questionId == this.questionId &&
          other.srsState == this.srsState &&
          other.learningStep == this.learningStep &&
          other.ease == this.ease &&
          other.intervalDays == this.intervalDays &&
          other.dueAt == this.dueAt &&
          other.repetitions == this.repetitions &&
          other.lapses == this.lapses &&
          other.consecutiveCorrect == this.consecutiveCorrect &&
          other.isWeak == this.isWeak &&
          other.weakSetAt == this.weakSetAt &&
          other.isSuspended == this.isSuspended &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.firstLearnedAt == this.firstLearnedAt);
}

class ReviewStatesCompanion extends UpdateCompanion<ReviewState> {
  final Value<int> questionId;
  final Value<String> srsState;
  final Value<int> learningStep;
  final Value<double> ease;
  final Value<int> intervalDays;
  final Value<int?> dueAt;
  final Value<int> repetitions;
  final Value<int> lapses;
  final Value<int> consecutiveCorrect;
  final Value<bool> isWeak;
  final Value<int?> weakSetAt;
  final Value<bool> isSuspended;
  final Value<int?> lastReviewedAt;
  final Value<int?> firstLearnedAt;
  const ReviewStatesCompanion({
    this.questionId = const Value.absent(),
    this.srsState = const Value.absent(),
    this.learningStep = const Value.absent(),
    this.ease = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.lapses = const Value.absent(),
    this.consecutiveCorrect = const Value.absent(),
    this.isWeak = const Value.absent(),
    this.weakSetAt = const Value.absent(),
    this.isSuspended = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.firstLearnedAt = const Value.absent(),
  });
  ReviewStatesCompanion.insert({
    this.questionId = const Value.absent(),
    required String srsState,
    this.learningStep = const Value.absent(),
    this.ease = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.lapses = const Value.absent(),
    this.consecutiveCorrect = const Value.absent(),
    this.isWeak = const Value.absent(),
    this.weakSetAt = const Value.absent(),
    this.isSuspended = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.firstLearnedAt = const Value.absent(),
  }) : srsState = Value(srsState);
  static Insertable<ReviewState> custom({
    Expression<int>? questionId,
    Expression<String>? srsState,
    Expression<int>? learningStep,
    Expression<double>? ease,
    Expression<int>? intervalDays,
    Expression<int>? dueAt,
    Expression<int>? repetitions,
    Expression<int>? lapses,
    Expression<int>? consecutiveCorrect,
    Expression<bool>? isWeak,
    Expression<int>? weakSetAt,
    Expression<bool>? isSuspended,
    Expression<int>? lastReviewedAt,
    Expression<int>? firstLearnedAt,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (srsState != null) 'srs_state': srsState,
      if (learningStep != null) 'learning_step': learningStep,
      if (ease != null) 'ease': ease,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (dueAt != null) 'due_at': dueAt,
      if (repetitions != null) 'repetitions': repetitions,
      if (lapses != null) 'lapses': lapses,
      if (consecutiveCorrect != null) 'consecutive_correct': consecutiveCorrect,
      if (isWeak != null) 'is_weak': isWeak,
      if (weakSetAt != null) 'weak_set_at': weakSetAt,
      if (isSuspended != null) 'is_suspended': isSuspended,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (firstLearnedAt != null) 'first_learned_at': firstLearnedAt,
    });
  }

  ReviewStatesCompanion copyWith({
    Value<int>? questionId,
    Value<String>? srsState,
    Value<int>? learningStep,
    Value<double>? ease,
    Value<int>? intervalDays,
    Value<int?>? dueAt,
    Value<int>? repetitions,
    Value<int>? lapses,
    Value<int>? consecutiveCorrect,
    Value<bool>? isWeak,
    Value<int?>? weakSetAt,
    Value<bool>? isSuspended,
    Value<int?>? lastReviewedAt,
    Value<int?>? firstLearnedAt,
  }) {
    return ReviewStatesCompanion(
      questionId: questionId ?? this.questionId,
      srsState: srsState ?? this.srsState,
      learningStep: learningStep ?? this.learningStep,
      ease: ease ?? this.ease,
      intervalDays: intervalDays ?? this.intervalDays,
      dueAt: dueAt ?? this.dueAt,
      repetitions: repetitions ?? this.repetitions,
      lapses: lapses ?? this.lapses,
      consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
      isWeak: isWeak ?? this.isWeak,
      weakSetAt: weakSetAt ?? this.weakSetAt,
      isSuspended: isSuspended ?? this.isSuspended,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      firstLearnedAt: firstLearnedAt ?? this.firstLearnedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (srsState.present) {
      map['srs_state'] = Variable<String>(srsState.value);
    }
    if (learningStep.present) {
      map['learning_step'] = Variable<int>(learningStep.value);
    }
    if (ease.present) {
      map['ease'] = Variable<double>(ease.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (consecutiveCorrect.present) {
      map['consecutive_correct'] = Variable<int>(consecutiveCorrect.value);
    }
    if (isWeak.present) {
      map['is_weak'] = Variable<bool>(isWeak.value);
    }
    if (weakSetAt.present) {
      map['weak_set_at'] = Variable<int>(weakSetAt.value);
    }
    if (isSuspended.present) {
      map['is_suspended'] = Variable<bool>(isSuspended.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(lastReviewedAt.value);
    }
    if (firstLearnedAt.present) {
      map['first_learned_at'] = Variable<int>(firstLearnedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewStatesCompanion(')
          ..write('questionId: $questionId, ')
          ..write('srsState: $srsState, ')
          ..write('learningStep: $learningStep, ')
          ..write('ease: $ease, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('dueAt: $dueAt, ')
          ..write('repetitions: $repetitions, ')
          ..write('lapses: $lapses, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('isWeak: $isWeak, ')
          ..write('weakSetAt: $weakSetAt, ')
          ..write('isSuspended: $isSuspended, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('firstLearnedAt: $firstLearnedAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<int> packId = GeneratedColumn<int>(
    'pack_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<int> topicId = GeneratedColumn<int>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedCountMeta = const VerificationMeta(
    'plannedCount',
  );
  @override
  late final GeneratedColumn<int> plannedCount = GeneratedColumn<int>(
    'planned_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _answeredCountMeta = const VerificationMeta(
    'answeredCount',
  );
  @override
  late final GeneratedColumn<int> answeredCount = GeneratedColumn<int>(
    'answered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _xpEarnedMeta = const VerificationMeta(
    'xpEarned',
  );
  @override
  late final GeneratedColumn<int> xpEarned = GeneratedColumn<int>(
    'xp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queueJsonMeta = const VerificationMeta(
    'queueJson',
  );
  @override
  late final GeneratedColumn<String> queueJson = GeneratedColumn<String>(
    'queue_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _singleRunMeta = const VerificationMeta(
    'singleRun',
  );
  @override
  late final GeneratedColumn<bool> singleRun = GeneratedColumn<bool>(
    'single_run',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("single_run" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    mode,
    packId,
    topicId,
    plannedCount,
    answeredCount,
    correctCount,
    xpEarned,
    state,
    queueJson,
    singleRun,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('planned_count')) {
      context.handle(
        _plannedCountMeta,
        plannedCount.isAcceptableOrUnknown(
          data['planned_count']!,
          _plannedCountMeta,
        ),
      );
    }
    if (data.containsKey('answered_count')) {
      context.handle(
        _answeredCountMeta,
        answeredCount.isAcceptableOrUnknown(
          data['answered_count']!,
          _answeredCountMeta,
        ),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('xp_earned')) {
      context.handle(
        _xpEarnedMeta,
        xpEarned.isAcceptableOrUnknown(data['xp_earned']!, _xpEarnedMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('queue_json')) {
      context.handle(
        _queueJsonMeta,
        queueJson.isAcceptableOrUnknown(data['queue_json']!, _queueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_queueJsonMeta);
    }
    if (data.containsKey('single_run')) {
      context.handle(
        _singleRunMeta,
        singleRun.isAcceptableOrUnknown(data['single_run']!, _singleRunMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_id'],
      ),
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}topic_id'],
      ),
      plannedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_count'],
      )!,
      answeredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answered_count'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      xpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_earned'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      queueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue_json'],
      )!,
      singleRun: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}single_run'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final int startedAt;
  final int? endedAt;
  final String mode;
  final int? packId;
  final int? topicId;
  final int plannedCount;
  final int answeredCount;
  final int correctCount;
  final int xpEarned;
  final String state;
  final String queueJson;

  /// Every question once, without repeats of the ones answered wrong.
  final bool singleRun;
  const Session({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.mode,
    this.packId,
    this.topicId,
    required this.plannedCount,
    required this.answeredCount,
    required this.correctCount,
    required this.xpEarned,
    required this.state,
    required this.queueJson,
    required this.singleRun,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || packId != null) {
      map['pack_id'] = Variable<int>(packId);
    }
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<int>(topicId);
    }
    map['planned_count'] = Variable<int>(plannedCount);
    map['answered_count'] = Variable<int>(answeredCount);
    map['correct_count'] = Variable<int>(correctCount);
    map['xp_earned'] = Variable<int>(xpEarned);
    map['state'] = Variable<String>(state);
    map['queue_json'] = Variable<String>(queueJson);
    map['single_run'] = Variable<bool>(singleRun);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      mode: Value(mode),
      packId: packId == null && nullToAbsent
          ? const Value.absent()
          : Value(packId),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      plannedCount: Value(plannedCount),
      answeredCount: Value(answeredCount),
      correctCount: Value(correctCount),
      xpEarned: Value(xpEarned),
      state: Value(state),
      queueJson: Value(queueJson),
      singleRun: Value(singleRun),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      mode: serializer.fromJson<String>(json['mode']),
      packId: serializer.fromJson<int?>(json['packId']),
      topicId: serializer.fromJson<int?>(json['topicId']),
      plannedCount: serializer.fromJson<int>(json['plannedCount']),
      answeredCount: serializer.fromJson<int>(json['answeredCount']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      xpEarned: serializer.fromJson<int>(json['xpEarned']),
      state: serializer.fromJson<String>(json['state']),
      queueJson: serializer.fromJson<String>(json['queueJson']),
      singleRun: serializer.fromJson<bool>(json['singleRun']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'mode': serializer.toJson<String>(mode),
      'packId': serializer.toJson<int?>(packId),
      'topicId': serializer.toJson<int?>(topicId),
      'plannedCount': serializer.toJson<int>(plannedCount),
      'answeredCount': serializer.toJson<int>(answeredCount),
      'correctCount': serializer.toJson<int>(correctCount),
      'xpEarned': serializer.toJson<int>(xpEarned),
      'state': serializer.toJson<String>(state),
      'queueJson': serializer.toJson<String>(queueJson),
      'singleRun': serializer.toJson<bool>(singleRun),
    };
  }

  Session copyWith({
    int? id,
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    String? mode,
    Value<int?> packId = const Value.absent(),
    Value<int?> topicId = const Value.absent(),
    int? plannedCount,
    int? answeredCount,
    int? correctCount,
    int? xpEarned,
    String? state,
    String? queueJson,
    bool? singleRun,
  }) => Session(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    mode: mode ?? this.mode,
    packId: packId.present ? packId.value : this.packId,
    topicId: topicId.present ? topicId.value : this.topicId,
    plannedCount: plannedCount ?? this.plannedCount,
    answeredCount: answeredCount ?? this.answeredCount,
    correctCount: correctCount ?? this.correctCount,
    xpEarned: xpEarned ?? this.xpEarned,
    state: state ?? this.state,
    queueJson: queueJson ?? this.queueJson,
    singleRun: singleRun ?? this.singleRun,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      packId: data.packId.present ? data.packId.value : this.packId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      plannedCount: data.plannedCount.present
          ? data.plannedCount.value
          : this.plannedCount,
      answeredCount: data.answeredCount.present
          ? data.answeredCount.value
          : this.answeredCount,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      xpEarned: data.xpEarned.present ? data.xpEarned.value : this.xpEarned,
      state: data.state.present ? data.state.value : this.state,
      queueJson: data.queueJson.present ? data.queueJson.value : this.queueJson,
      singleRun: data.singleRun.present ? data.singleRun.value : this.singleRun,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('packId: $packId, ')
          ..write('topicId: $topicId, ')
          ..write('plannedCount: $plannedCount, ')
          ..write('answeredCount: $answeredCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('xpEarned: $xpEarned, ')
          ..write('state: $state, ')
          ..write('queueJson: $queueJson, ')
          ..write('singleRun: $singleRun')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    endedAt,
    mode,
    packId,
    topicId,
    plannedCount,
    answeredCount,
    correctCount,
    xpEarned,
    state,
    queueJson,
    singleRun,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.mode == this.mode &&
          other.packId == this.packId &&
          other.topicId == this.topicId &&
          other.plannedCount == this.plannedCount &&
          other.answeredCount == this.answeredCount &&
          other.correctCount == this.correctCount &&
          other.xpEarned == this.xpEarned &&
          other.state == this.state &&
          other.queueJson == this.queueJson &&
          other.singleRun == this.singleRun);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<String> mode;
  final Value<int?> packId;
  final Value<int?> topicId;
  final Value<int> plannedCount;
  final Value<int> answeredCount;
  final Value<int> correctCount;
  final Value<int> xpEarned;
  final Value<String> state;
  final Value<String> queueJson;
  final Value<bool> singleRun;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.packId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.plannedCount = const Value.absent(),
    this.answeredCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.xpEarned = const Value.absent(),
    this.state = const Value.absent(),
    this.queueJson = const Value.absent(),
    this.singleRun = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required int startedAt,
    this.endedAt = const Value.absent(),
    required String mode,
    this.packId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.plannedCount = const Value.absent(),
    this.answeredCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.xpEarned = const Value.absent(),
    required String state,
    required String queueJson,
    this.singleRun = const Value.absent(),
  }) : startedAt = Value(startedAt),
       mode = Value(mode),
       state = Value(state),
       queueJson = Value(queueJson);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<String>? mode,
    Expression<int>? packId,
    Expression<int>? topicId,
    Expression<int>? plannedCount,
    Expression<int>? answeredCount,
    Expression<int>? correctCount,
    Expression<int>? xpEarned,
    Expression<String>? state,
    Expression<String>? queueJson,
    Expression<bool>? singleRun,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (mode != null) 'mode': mode,
      if (packId != null) 'pack_id': packId,
      if (topicId != null) 'topic_id': topicId,
      if (plannedCount != null) 'planned_count': plannedCount,
      if (answeredCount != null) 'answered_count': answeredCount,
      if (correctCount != null) 'correct_count': correctCount,
      if (xpEarned != null) 'xp_earned': xpEarned,
      if (state != null) 'state': state,
      if (queueJson != null) 'queue_json': queueJson,
      if (singleRun != null) 'single_run': singleRun,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<String>? mode,
    Value<int?>? packId,
    Value<int?>? topicId,
    Value<int>? plannedCount,
    Value<int>? answeredCount,
    Value<int>? correctCount,
    Value<int>? xpEarned,
    Value<String>? state,
    Value<String>? queueJson,
    Value<bool>? singleRun,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      mode: mode ?? this.mode,
      packId: packId ?? this.packId,
      topicId: topicId ?? this.topicId,
      plannedCount: plannedCount ?? this.plannedCount,
      answeredCount: answeredCount ?? this.answeredCount,
      correctCount: correctCount ?? this.correctCount,
      xpEarned: xpEarned ?? this.xpEarned,
      state: state ?? this.state,
      queueJson: queueJson ?? this.queueJson,
      singleRun: singleRun ?? this.singleRun,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<int>(packId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<int>(topicId.value);
    }
    if (plannedCount.present) {
      map['planned_count'] = Variable<int>(plannedCount.value);
    }
    if (answeredCount.present) {
      map['answered_count'] = Variable<int>(answeredCount.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (xpEarned.present) {
      map['xp_earned'] = Variable<int>(xpEarned.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (queueJson.present) {
      map['queue_json'] = Variable<String>(queueJson.value);
    }
    if (singleRun.present) {
      map['single_run'] = Variable<bool>(singleRun.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('mode: $mode, ')
          ..write('packId: $packId, ')
          ..write('topicId: $topicId, ')
          ..write('plannedCount: $plannedCount, ')
          ..write('answeredCount: $answeredCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('xpEarned: $xpEarned, ')
          ..write('state: $state, ')
          ..write('queueJson: $queueJson, ')
          ..write('singleRun: $singleRun')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogTable extends ReviewLog
    with TableInfo<$ReviewLogTable, ReviewLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wasCorrectMeta = const VerificationMeta(
    'wasCorrect',
  );
  @override
  late final GeneratedColumn<bool> wasCorrect = GeneratedColumn<bool>(
    'was_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMsMeta = const VerificationMeta(
    'responseMs',
  );
  @override
  late final GeneratedColumn<int> responseMs = GeneratedColumn<int>(
    'response_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateBeforeMeta = const VerificationMeta(
    'stateBefore',
  );
  @override
  late final GeneratedColumn<String> stateBefore = GeneratedColumn<String>(
    'state_before',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateAfterMeta = const VerificationMeta(
    'stateAfter',
  );
  @override
  late final GeneratedColumn<String> stateAfter = GeneratedColumn<String>(
    'state_after',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalBeforeMeta = const VerificationMeta(
    'intervalBefore',
  );
  @override
  late final GeneratedColumn<int> intervalBefore = GeneratedColumn<int>(
    'interval_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalAfterMeta = const VerificationMeta(
    'intervalAfter',
  );
  @override
  late final GeneratedColumn<int> intervalAfter = GeneratedColumn<int>(
    'interval_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easeBeforeMeta = const VerificationMeta(
    'easeBefore',
  );
  @override
  late final GeneratedColumn<double> easeBefore = GeneratedColumn<double>(
    'ease_before',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easeAfterMeta = const VerificationMeta(
    'easeAfter',
  );
  @override
  late final GeneratedColumn<double> easeAfter = GeneratedColumn<double>(
    'ease_after',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasNewMeta = const VerificationMeta('wasNew');
  @override
  late final GeneratedColumn<bool> wasNew = GeneratedColumn<bool>(
    'was_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_new" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reviewKindMeta = const VerificationMeta(
    'reviewKind',
  );
  @override
  late final GeneratedColumn<String> reviewKind = GeneratedColumn<String>(
    'review_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    sessionId,
    reviewedAt,
    wasCorrect,
    grade,
    responseMs,
    stateBefore,
    stateAfter,
    intervalBefore,
    intervalAfter,
    easeBefore,
    easeAfter,
    wasNew,
    reviewKind,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    if (data.containsKey('was_correct')) {
      context.handle(
        _wasCorrectMeta,
        wasCorrect.isAcceptableOrUnknown(data['was_correct']!, _wasCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_wasCorrectMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('response_ms')) {
      context.handle(
        _responseMsMeta,
        responseMs.isAcceptableOrUnknown(data['response_ms']!, _responseMsMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMsMeta);
    }
    if (data.containsKey('state_before')) {
      context.handle(
        _stateBeforeMeta,
        stateBefore.isAcceptableOrUnknown(
          data['state_before']!,
          _stateBeforeMeta,
        ),
      );
    }
    if (data.containsKey('state_after')) {
      context.handle(
        _stateAfterMeta,
        stateAfter.isAcceptableOrUnknown(data['state_after']!, _stateAfterMeta),
      );
    }
    if (data.containsKey('interval_before')) {
      context.handle(
        _intervalBeforeMeta,
        intervalBefore.isAcceptableOrUnknown(
          data['interval_before']!,
          _intervalBeforeMeta,
        ),
      );
    }
    if (data.containsKey('interval_after')) {
      context.handle(
        _intervalAfterMeta,
        intervalAfter.isAcceptableOrUnknown(
          data['interval_after']!,
          _intervalAfterMeta,
        ),
      );
    }
    if (data.containsKey('ease_before')) {
      context.handle(
        _easeBeforeMeta,
        easeBefore.isAcceptableOrUnknown(data['ease_before']!, _easeBeforeMeta),
      );
    }
    if (data.containsKey('ease_after')) {
      context.handle(
        _easeAfterMeta,
        easeAfter.isAcceptableOrUnknown(data['ease_after']!, _easeAfterMeta),
      );
    }
    if (data.containsKey('was_new')) {
      context.handle(
        _wasNewMeta,
        wasNew.isAcceptableOrUnknown(data['was_new']!, _wasNewMeta),
      );
    } else if (isInserting) {
      context.missing(_wasNewMeta);
    }
    if (data.containsKey('review_kind')) {
      context.handle(
        _reviewKindMeta,
        reviewKind.isAcceptableOrUnknown(data['review_kind']!, _reviewKindMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewKindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at'],
      )!,
      wasCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_correct'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      )!,
      responseMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_ms'],
      )!,
      stateBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_before'],
      ),
      stateAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_after'],
      ),
      intervalBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_before'],
      ),
      intervalAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_after'],
      ),
      easeBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_before'],
      ),
      easeAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_after'],
      ),
      wasNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_new'],
      )!,
      reviewKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_kind'],
      )!,
    );
  }

  @override
  $ReviewLogTable createAlias(String alias) {
    return $ReviewLogTable(attachedDatabase, alias);
  }
}

class ReviewLogEntry extends DataClass implements Insertable<ReviewLogEntry> {
  final int id;
  final int questionId;
  final int sessionId;
  final int reviewedAt;
  final bool wasCorrect;
  final String grade;
  final int responseMs;
  final String? stateBefore;
  final String? stateAfter;
  final int? intervalBefore;
  final int? intervalAfter;
  final double? easeBefore;
  final double? easeAfter;
  final bool wasNew;
  final String reviewKind;
  const ReviewLogEntry({
    required this.id,
    required this.questionId,
    required this.sessionId,
    required this.reviewedAt,
    required this.wasCorrect,
    required this.grade,
    required this.responseMs,
    this.stateBefore,
    this.stateAfter,
    this.intervalBefore,
    this.intervalAfter,
    this.easeBefore,
    this.easeAfter,
    required this.wasNew,
    required this.reviewKind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    map['session_id'] = Variable<int>(sessionId);
    map['reviewed_at'] = Variable<int>(reviewedAt);
    map['was_correct'] = Variable<bool>(wasCorrect);
    map['grade'] = Variable<String>(grade);
    map['response_ms'] = Variable<int>(responseMs);
    if (!nullToAbsent || stateBefore != null) {
      map['state_before'] = Variable<String>(stateBefore);
    }
    if (!nullToAbsent || stateAfter != null) {
      map['state_after'] = Variable<String>(stateAfter);
    }
    if (!nullToAbsent || intervalBefore != null) {
      map['interval_before'] = Variable<int>(intervalBefore);
    }
    if (!nullToAbsent || intervalAfter != null) {
      map['interval_after'] = Variable<int>(intervalAfter);
    }
    if (!nullToAbsent || easeBefore != null) {
      map['ease_before'] = Variable<double>(easeBefore);
    }
    if (!nullToAbsent || easeAfter != null) {
      map['ease_after'] = Variable<double>(easeAfter);
    }
    map['was_new'] = Variable<bool>(wasNew);
    map['review_kind'] = Variable<String>(reviewKind);
    return map;
  }

  ReviewLogCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogCompanion(
      id: Value(id),
      questionId: Value(questionId),
      sessionId: Value(sessionId),
      reviewedAt: Value(reviewedAt),
      wasCorrect: Value(wasCorrect),
      grade: Value(grade),
      responseMs: Value(responseMs),
      stateBefore: stateBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(stateBefore),
      stateAfter: stateAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(stateAfter),
      intervalBefore: intervalBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalBefore),
      intervalAfter: intervalAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalAfter),
      easeBefore: easeBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(easeBefore),
      easeAfter: easeAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(easeAfter),
      wasNew: Value(wasNew),
      reviewKind: Value(reviewKind),
    );
  }

  factory ReviewLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogEntry(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
      wasCorrect: serializer.fromJson<bool>(json['wasCorrect']),
      grade: serializer.fromJson<String>(json['grade']),
      responseMs: serializer.fromJson<int>(json['responseMs']),
      stateBefore: serializer.fromJson<String?>(json['stateBefore']),
      stateAfter: serializer.fromJson<String?>(json['stateAfter']),
      intervalBefore: serializer.fromJson<int?>(json['intervalBefore']),
      intervalAfter: serializer.fromJson<int?>(json['intervalAfter']),
      easeBefore: serializer.fromJson<double?>(json['easeBefore']),
      easeAfter: serializer.fromJson<double?>(json['easeAfter']),
      wasNew: serializer.fromJson<bool>(json['wasNew']),
      reviewKind: serializer.fromJson<String>(json['reviewKind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'sessionId': serializer.toJson<int>(sessionId),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
      'wasCorrect': serializer.toJson<bool>(wasCorrect),
      'grade': serializer.toJson<String>(grade),
      'responseMs': serializer.toJson<int>(responseMs),
      'stateBefore': serializer.toJson<String?>(stateBefore),
      'stateAfter': serializer.toJson<String?>(stateAfter),
      'intervalBefore': serializer.toJson<int?>(intervalBefore),
      'intervalAfter': serializer.toJson<int?>(intervalAfter),
      'easeBefore': serializer.toJson<double?>(easeBefore),
      'easeAfter': serializer.toJson<double?>(easeAfter),
      'wasNew': serializer.toJson<bool>(wasNew),
      'reviewKind': serializer.toJson<String>(reviewKind),
    };
  }

  ReviewLogEntry copyWith({
    int? id,
    int? questionId,
    int? sessionId,
    int? reviewedAt,
    bool? wasCorrect,
    String? grade,
    int? responseMs,
    Value<String?> stateBefore = const Value.absent(),
    Value<String?> stateAfter = const Value.absent(),
    Value<int?> intervalBefore = const Value.absent(),
    Value<int?> intervalAfter = const Value.absent(),
    Value<double?> easeBefore = const Value.absent(),
    Value<double?> easeAfter = const Value.absent(),
    bool? wasNew,
    String? reviewKind,
  }) => ReviewLogEntry(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    sessionId: sessionId ?? this.sessionId,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    wasCorrect: wasCorrect ?? this.wasCorrect,
    grade: grade ?? this.grade,
    responseMs: responseMs ?? this.responseMs,
    stateBefore: stateBefore.present ? stateBefore.value : this.stateBefore,
    stateAfter: stateAfter.present ? stateAfter.value : this.stateAfter,
    intervalBefore: intervalBefore.present
        ? intervalBefore.value
        : this.intervalBefore,
    intervalAfter: intervalAfter.present
        ? intervalAfter.value
        : this.intervalAfter,
    easeBefore: easeBefore.present ? easeBefore.value : this.easeBefore,
    easeAfter: easeAfter.present ? easeAfter.value : this.easeAfter,
    wasNew: wasNew ?? this.wasNew,
    reviewKind: reviewKind ?? this.reviewKind,
  );
  ReviewLogEntry copyWithCompanion(ReviewLogCompanion data) {
    return ReviewLogEntry(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      wasCorrect: data.wasCorrect.present
          ? data.wasCorrect.value
          : this.wasCorrect,
      grade: data.grade.present ? data.grade.value : this.grade,
      responseMs: data.responseMs.present
          ? data.responseMs.value
          : this.responseMs,
      stateBefore: data.stateBefore.present
          ? data.stateBefore.value
          : this.stateBefore,
      stateAfter: data.stateAfter.present
          ? data.stateAfter.value
          : this.stateAfter,
      intervalBefore: data.intervalBefore.present
          ? data.intervalBefore.value
          : this.intervalBefore,
      intervalAfter: data.intervalAfter.present
          ? data.intervalAfter.value
          : this.intervalAfter,
      easeBefore: data.easeBefore.present
          ? data.easeBefore.value
          : this.easeBefore,
      easeAfter: data.easeAfter.present ? data.easeAfter.value : this.easeAfter,
      wasNew: data.wasNew.present ? data.wasNew.value : this.wasNew,
      reviewKind: data.reviewKind.present
          ? data.reviewKind.value
          : this.reviewKind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogEntry(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('sessionId: $sessionId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('wasCorrect: $wasCorrect, ')
          ..write('grade: $grade, ')
          ..write('responseMs: $responseMs, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('stateAfter: $stateAfter, ')
          ..write('intervalBefore: $intervalBefore, ')
          ..write('intervalAfter: $intervalAfter, ')
          ..write('easeBefore: $easeBefore, ')
          ..write('easeAfter: $easeAfter, ')
          ..write('wasNew: $wasNew, ')
          ..write('reviewKind: $reviewKind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    questionId,
    sessionId,
    reviewedAt,
    wasCorrect,
    grade,
    responseMs,
    stateBefore,
    stateAfter,
    intervalBefore,
    intervalAfter,
    easeBefore,
    easeAfter,
    wasNew,
    reviewKind,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogEntry &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.sessionId == this.sessionId &&
          other.reviewedAt == this.reviewedAt &&
          other.wasCorrect == this.wasCorrect &&
          other.grade == this.grade &&
          other.responseMs == this.responseMs &&
          other.stateBefore == this.stateBefore &&
          other.stateAfter == this.stateAfter &&
          other.intervalBefore == this.intervalBefore &&
          other.intervalAfter == this.intervalAfter &&
          other.easeBefore == this.easeBefore &&
          other.easeAfter == this.easeAfter &&
          other.wasNew == this.wasNew &&
          other.reviewKind == this.reviewKind);
}

class ReviewLogCompanion extends UpdateCompanion<ReviewLogEntry> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<int> sessionId;
  final Value<int> reviewedAt;
  final Value<bool> wasCorrect;
  final Value<String> grade;
  final Value<int> responseMs;
  final Value<String?> stateBefore;
  final Value<String?> stateAfter;
  final Value<int?> intervalBefore;
  final Value<int?> intervalAfter;
  final Value<double?> easeBefore;
  final Value<double?> easeAfter;
  final Value<bool> wasNew;
  final Value<String> reviewKind;
  const ReviewLogCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.wasCorrect = const Value.absent(),
    this.grade = const Value.absent(),
    this.responseMs = const Value.absent(),
    this.stateBefore = const Value.absent(),
    this.stateAfter = const Value.absent(),
    this.intervalBefore = const Value.absent(),
    this.intervalAfter = const Value.absent(),
    this.easeBefore = const Value.absent(),
    this.easeAfter = const Value.absent(),
    this.wasNew = const Value.absent(),
    this.reviewKind = const Value.absent(),
  });
  ReviewLogCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    required int sessionId,
    required int reviewedAt,
    required bool wasCorrect,
    required String grade,
    required int responseMs,
    this.stateBefore = const Value.absent(),
    this.stateAfter = const Value.absent(),
    this.intervalBefore = const Value.absent(),
    this.intervalAfter = const Value.absent(),
    this.easeBefore = const Value.absent(),
    this.easeAfter = const Value.absent(),
    required bool wasNew,
    required String reviewKind,
  }) : questionId = Value(questionId),
       sessionId = Value(sessionId),
       reviewedAt = Value(reviewedAt),
       wasCorrect = Value(wasCorrect),
       grade = Value(grade),
       responseMs = Value(responseMs),
       wasNew = Value(wasNew),
       reviewKind = Value(reviewKind);
  static Insertable<ReviewLogEntry> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<int>? sessionId,
    Expression<int>? reviewedAt,
    Expression<bool>? wasCorrect,
    Expression<String>? grade,
    Expression<int>? responseMs,
    Expression<String>? stateBefore,
    Expression<String>? stateAfter,
    Expression<int>? intervalBefore,
    Expression<int>? intervalAfter,
    Expression<double>? easeBefore,
    Expression<double>? easeAfter,
    Expression<bool>? wasNew,
    Expression<String>? reviewKind,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (sessionId != null) 'session_id': sessionId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (wasCorrect != null) 'was_correct': wasCorrect,
      if (grade != null) 'grade': grade,
      if (responseMs != null) 'response_ms': responseMs,
      if (stateBefore != null) 'state_before': stateBefore,
      if (stateAfter != null) 'state_after': stateAfter,
      if (intervalBefore != null) 'interval_before': intervalBefore,
      if (intervalAfter != null) 'interval_after': intervalAfter,
      if (easeBefore != null) 'ease_before': easeBefore,
      if (easeAfter != null) 'ease_after': easeAfter,
      if (wasNew != null) 'was_new': wasNew,
      if (reviewKind != null) 'review_kind': reviewKind,
    });
  }

  ReviewLogCompanion copyWith({
    Value<int>? id,
    Value<int>? questionId,
    Value<int>? sessionId,
    Value<int>? reviewedAt,
    Value<bool>? wasCorrect,
    Value<String>? grade,
    Value<int>? responseMs,
    Value<String?>? stateBefore,
    Value<String?>? stateAfter,
    Value<int?>? intervalBefore,
    Value<int?>? intervalAfter,
    Value<double?>? easeBefore,
    Value<double?>? easeAfter,
    Value<bool>? wasNew,
    Value<String>? reviewKind,
  }) {
    return ReviewLogCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      sessionId: sessionId ?? this.sessionId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      wasCorrect: wasCorrect ?? this.wasCorrect,
      grade: grade ?? this.grade,
      responseMs: responseMs ?? this.responseMs,
      stateBefore: stateBefore ?? this.stateBefore,
      stateAfter: stateAfter ?? this.stateAfter,
      intervalBefore: intervalBefore ?? this.intervalBefore,
      intervalAfter: intervalAfter ?? this.intervalAfter,
      easeBefore: easeBefore ?? this.easeBefore,
      easeAfter: easeAfter ?? this.easeAfter,
      wasNew: wasNew ?? this.wasNew,
      reviewKind: reviewKind ?? this.reviewKind,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (wasCorrect.present) {
      map['was_correct'] = Variable<bool>(wasCorrect.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (responseMs.present) {
      map['response_ms'] = Variable<int>(responseMs.value);
    }
    if (stateBefore.present) {
      map['state_before'] = Variable<String>(stateBefore.value);
    }
    if (stateAfter.present) {
      map['state_after'] = Variable<String>(stateAfter.value);
    }
    if (intervalBefore.present) {
      map['interval_before'] = Variable<int>(intervalBefore.value);
    }
    if (intervalAfter.present) {
      map['interval_after'] = Variable<int>(intervalAfter.value);
    }
    if (easeBefore.present) {
      map['ease_before'] = Variable<double>(easeBefore.value);
    }
    if (easeAfter.present) {
      map['ease_after'] = Variable<double>(easeAfter.value);
    }
    if (wasNew.present) {
      map['was_new'] = Variable<bool>(wasNew.value);
    }
    if (reviewKind.present) {
      map['review_kind'] = Variable<String>(reviewKind.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('sessionId: $sessionId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('wasCorrect: $wasCorrect, ')
          ..write('grade: $grade, ')
          ..write('responseMs: $responseMs, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('stateAfter: $stateAfter, ')
          ..write('intervalBefore: $intervalBefore, ')
          ..write('intervalAfter: $intervalAfter, ')
          ..write('easeBefore: $easeBefore, ')
          ..write('easeAfter: $easeAfter, ')
          ..write('wasNew: $wasNew, ')
          ..write('reviewKind: $reviewKind')
          ..write(')'))
        .toString();
  }
}

class $DailyStatsTable extends DailyStats
    with TableInfo<$DailyStatsTable, DailyStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewsDoneMeta = const VerificationMeta(
    'reviewsDone',
  );
  @override
  late final GeneratedColumn<int> reviewsDone = GeneratedColumn<int>(
    'reviews_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _correctDoneMeta = const VerificationMeta(
    'correctDone',
  );
  @override
  late final GeneratedColumn<int> correctDone = GeneratedColumn<int>(
    'correct_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _newSeenMeta = const VerificationMeta(
    'newSeen',
  );
  @override
  late final GeneratedColumn<int> newSeen = GeneratedColumn<int>(
    'new_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _timeMsMeta = const VerificationMeta('timeMs');
  @override
  late final GeneratedColumn<int> timeMs = GeneratedColumn<int>(
    'time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _xpEarnedMeta = const VerificationMeta(
    'xpEarned',
  );
  @override
  late final GeneratedColumn<int> xpEarned = GeneratedColumn<int>(
    'xp_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _goalMetMeta = const VerificationMeta(
    'goalMet',
  );
  @override
  late final GeneratedColumn<bool> goalMet = GeneratedColumn<bool>(
    'goal_met',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("goal_met" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _goalValueMeta = const VerificationMeta(
    'goalValue',
  );
  @override
  late final GeneratedColumn<int> goalValue = GeneratedColumn<int>(
    'goal_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streakAfterMeta = const VerificationMeta(
    'streakAfter',
  );
  @override
  late final GeneratedColumn<int> streakAfter = GeneratedColumn<int>(
    'streak_after',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _freezeConsumedMeta = const VerificationMeta(
    'freezeConsumed',
  );
  @override
  late final GeneratedColumn<bool> freezeConsumed = GeneratedColumn<bool>(
    'freeze_consumed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("freeze_consumed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    reviewsDone,
    correctDone,
    newSeen,
    timeMs,
    xpEarned,
    goalMet,
    goalValue,
    streakAfter,
    freezeConsumed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('reviews_done')) {
      context.handle(
        _reviewsDoneMeta,
        reviewsDone.isAcceptableOrUnknown(
          data['reviews_done']!,
          _reviewsDoneMeta,
        ),
      );
    }
    if (data.containsKey('correct_done')) {
      context.handle(
        _correctDoneMeta,
        correctDone.isAcceptableOrUnknown(
          data['correct_done']!,
          _correctDoneMeta,
        ),
      );
    }
    if (data.containsKey('new_seen')) {
      context.handle(
        _newSeenMeta,
        newSeen.isAcceptableOrUnknown(data['new_seen']!, _newSeenMeta),
      );
    }
    if (data.containsKey('time_ms')) {
      context.handle(
        _timeMsMeta,
        timeMs.isAcceptableOrUnknown(data['time_ms']!, _timeMsMeta),
      );
    }
    if (data.containsKey('xp_earned')) {
      context.handle(
        _xpEarnedMeta,
        xpEarned.isAcceptableOrUnknown(data['xp_earned']!, _xpEarnedMeta),
      );
    }
    if (data.containsKey('goal_met')) {
      context.handle(
        _goalMetMeta,
        goalMet.isAcceptableOrUnknown(data['goal_met']!, _goalMetMeta),
      );
    }
    if (data.containsKey('goal_value')) {
      context.handle(
        _goalValueMeta,
        goalValue.isAcceptableOrUnknown(data['goal_value']!, _goalValueMeta),
      );
    }
    if (data.containsKey('streak_after')) {
      context.handle(
        _streakAfterMeta,
        streakAfter.isAcceptableOrUnknown(
          data['streak_after']!,
          _streakAfterMeta,
        ),
      );
    }
    if (data.containsKey('freeze_consumed')) {
      context.handle(
        _freezeConsumedMeta,
        freezeConsumed.isAcceptableOrUnknown(
          data['freeze_consumed']!,
          _freezeConsumedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey};
  @override
  DailyStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStat(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      reviewsDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews_done'],
      )!,
      correctDone: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_done'],
      )!,
      newSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_seen'],
      )!,
      timeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_ms'],
      )!,
      xpEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_earned'],
      )!,
      goalMet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}goal_met'],
      )!,
      goalValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_value'],
      ),
      streakAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_after'],
      ),
      freezeConsumed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}freeze_consumed'],
      )!,
    );
  }

  @override
  $DailyStatsTable createAlias(String alias) {
    return $DailyStatsTable(attachedDatabase, alias);
  }
}

class DailyStat extends DataClass implements Insertable<DailyStat> {
  final String dateKey;
  final int reviewsDone;
  final int correctDone;
  final int newSeen;
  final int timeMs;
  final int xpEarned;
  final bool goalMet;
  final int? goalValue;
  final int? streakAfter;
  final bool freezeConsumed;
  const DailyStat({
    required this.dateKey,
    required this.reviewsDone,
    required this.correctDone,
    required this.newSeen,
    required this.timeMs,
    required this.xpEarned,
    required this.goalMet,
    this.goalValue,
    this.streakAfter,
    required this.freezeConsumed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['reviews_done'] = Variable<int>(reviewsDone);
    map['correct_done'] = Variable<int>(correctDone);
    map['new_seen'] = Variable<int>(newSeen);
    map['time_ms'] = Variable<int>(timeMs);
    map['xp_earned'] = Variable<int>(xpEarned);
    map['goal_met'] = Variable<bool>(goalMet);
    if (!nullToAbsent || goalValue != null) {
      map['goal_value'] = Variable<int>(goalValue);
    }
    if (!nullToAbsent || streakAfter != null) {
      map['streak_after'] = Variable<int>(streakAfter);
    }
    map['freeze_consumed'] = Variable<bool>(freezeConsumed);
    return map;
  }

  DailyStatsCompanion toCompanion(bool nullToAbsent) {
    return DailyStatsCompanion(
      dateKey: Value(dateKey),
      reviewsDone: Value(reviewsDone),
      correctDone: Value(correctDone),
      newSeen: Value(newSeen),
      timeMs: Value(timeMs),
      xpEarned: Value(xpEarned),
      goalMet: Value(goalMet),
      goalValue: goalValue == null && nullToAbsent
          ? const Value.absent()
          : Value(goalValue),
      streakAfter: streakAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(streakAfter),
      freezeConsumed: Value(freezeConsumed),
    );
  }

  factory DailyStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStat(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      reviewsDone: serializer.fromJson<int>(json['reviewsDone']),
      correctDone: serializer.fromJson<int>(json['correctDone']),
      newSeen: serializer.fromJson<int>(json['newSeen']),
      timeMs: serializer.fromJson<int>(json['timeMs']),
      xpEarned: serializer.fromJson<int>(json['xpEarned']),
      goalMet: serializer.fromJson<bool>(json['goalMet']),
      goalValue: serializer.fromJson<int?>(json['goalValue']),
      streakAfter: serializer.fromJson<int?>(json['streakAfter']),
      freezeConsumed: serializer.fromJson<bool>(json['freezeConsumed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'reviewsDone': serializer.toJson<int>(reviewsDone),
      'correctDone': serializer.toJson<int>(correctDone),
      'newSeen': serializer.toJson<int>(newSeen),
      'timeMs': serializer.toJson<int>(timeMs),
      'xpEarned': serializer.toJson<int>(xpEarned),
      'goalMet': serializer.toJson<bool>(goalMet),
      'goalValue': serializer.toJson<int?>(goalValue),
      'streakAfter': serializer.toJson<int?>(streakAfter),
      'freezeConsumed': serializer.toJson<bool>(freezeConsumed),
    };
  }

  DailyStat copyWith({
    String? dateKey,
    int? reviewsDone,
    int? correctDone,
    int? newSeen,
    int? timeMs,
    int? xpEarned,
    bool? goalMet,
    Value<int?> goalValue = const Value.absent(),
    Value<int?> streakAfter = const Value.absent(),
    bool? freezeConsumed,
  }) => DailyStat(
    dateKey: dateKey ?? this.dateKey,
    reviewsDone: reviewsDone ?? this.reviewsDone,
    correctDone: correctDone ?? this.correctDone,
    newSeen: newSeen ?? this.newSeen,
    timeMs: timeMs ?? this.timeMs,
    xpEarned: xpEarned ?? this.xpEarned,
    goalMet: goalMet ?? this.goalMet,
    goalValue: goalValue.present ? goalValue.value : this.goalValue,
    streakAfter: streakAfter.present ? streakAfter.value : this.streakAfter,
    freezeConsumed: freezeConsumed ?? this.freezeConsumed,
  );
  DailyStat copyWithCompanion(DailyStatsCompanion data) {
    return DailyStat(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      reviewsDone: data.reviewsDone.present
          ? data.reviewsDone.value
          : this.reviewsDone,
      correctDone: data.correctDone.present
          ? data.correctDone.value
          : this.correctDone,
      newSeen: data.newSeen.present ? data.newSeen.value : this.newSeen,
      timeMs: data.timeMs.present ? data.timeMs.value : this.timeMs,
      xpEarned: data.xpEarned.present ? data.xpEarned.value : this.xpEarned,
      goalMet: data.goalMet.present ? data.goalMet.value : this.goalMet,
      goalValue: data.goalValue.present ? data.goalValue.value : this.goalValue,
      streakAfter: data.streakAfter.present
          ? data.streakAfter.value
          : this.streakAfter,
      freezeConsumed: data.freezeConsumed.present
          ? data.freezeConsumed.value
          : this.freezeConsumed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStat(')
          ..write('dateKey: $dateKey, ')
          ..write('reviewsDone: $reviewsDone, ')
          ..write('correctDone: $correctDone, ')
          ..write('newSeen: $newSeen, ')
          ..write('timeMs: $timeMs, ')
          ..write('xpEarned: $xpEarned, ')
          ..write('goalMet: $goalMet, ')
          ..write('goalValue: $goalValue, ')
          ..write('streakAfter: $streakAfter, ')
          ..write('freezeConsumed: $freezeConsumed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    dateKey,
    reviewsDone,
    correctDone,
    newSeen,
    timeMs,
    xpEarned,
    goalMet,
    goalValue,
    streakAfter,
    freezeConsumed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStat &&
          other.dateKey == this.dateKey &&
          other.reviewsDone == this.reviewsDone &&
          other.correctDone == this.correctDone &&
          other.newSeen == this.newSeen &&
          other.timeMs == this.timeMs &&
          other.xpEarned == this.xpEarned &&
          other.goalMet == this.goalMet &&
          other.goalValue == this.goalValue &&
          other.streakAfter == this.streakAfter &&
          other.freezeConsumed == this.freezeConsumed);
}

class DailyStatsCompanion extends UpdateCompanion<DailyStat> {
  final Value<String> dateKey;
  final Value<int> reviewsDone;
  final Value<int> correctDone;
  final Value<int> newSeen;
  final Value<int> timeMs;
  final Value<int> xpEarned;
  final Value<bool> goalMet;
  final Value<int?> goalValue;
  final Value<int?> streakAfter;
  final Value<bool> freezeConsumed;
  final Value<int> rowid;
  const DailyStatsCompanion({
    this.dateKey = const Value.absent(),
    this.reviewsDone = const Value.absent(),
    this.correctDone = const Value.absent(),
    this.newSeen = const Value.absent(),
    this.timeMs = const Value.absent(),
    this.xpEarned = const Value.absent(),
    this.goalMet = const Value.absent(),
    this.goalValue = const Value.absent(),
    this.streakAfter = const Value.absent(),
    this.freezeConsumed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatsCompanion.insert({
    required String dateKey,
    this.reviewsDone = const Value.absent(),
    this.correctDone = const Value.absent(),
    this.newSeen = const Value.absent(),
    this.timeMs = const Value.absent(),
    this.xpEarned = const Value.absent(),
    this.goalMet = const Value.absent(),
    this.goalValue = const Value.absent(),
    this.streakAfter = const Value.absent(),
    this.freezeConsumed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey);
  static Insertable<DailyStat> custom({
    Expression<String>? dateKey,
    Expression<int>? reviewsDone,
    Expression<int>? correctDone,
    Expression<int>? newSeen,
    Expression<int>? timeMs,
    Expression<int>? xpEarned,
    Expression<bool>? goalMet,
    Expression<int>? goalValue,
    Expression<int>? streakAfter,
    Expression<bool>? freezeConsumed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (reviewsDone != null) 'reviews_done': reviewsDone,
      if (correctDone != null) 'correct_done': correctDone,
      if (newSeen != null) 'new_seen': newSeen,
      if (timeMs != null) 'time_ms': timeMs,
      if (xpEarned != null) 'xp_earned': xpEarned,
      if (goalMet != null) 'goal_met': goalMet,
      if (goalValue != null) 'goal_value': goalValue,
      if (streakAfter != null) 'streak_after': streakAfter,
      if (freezeConsumed != null) 'freeze_consumed': freezeConsumed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatsCompanion copyWith({
    Value<String>? dateKey,
    Value<int>? reviewsDone,
    Value<int>? correctDone,
    Value<int>? newSeen,
    Value<int>? timeMs,
    Value<int>? xpEarned,
    Value<bool>? goalMet,
    Value<int?>? goalValue,
    Value<int?>? streakAfter,
    Value<bool>? freezeConsumed,
    Value<int>? rowid,
  }) {
    return DailyStatsCompanion(
      dateKey: dateKey ?? this.dateKey,
      reviewsDone: reviewsDone ?? this.reviewsDone,
      correctDone: correctDone ?? this.correctDone,
      newSeen: newSeen ?? this.newSeen,
      timeMs: timeMs ?? this.timeMs,
      xpEarned: xpEarned ?? this.xpEarned,
      goalMet: goalMet ?? this.goalMet,
      goalValue: goalValue ?? this.goalValue,
      streakAfter: streakAfter ?? this.streakAfter,
      freezeConsumed: freezeConsumed ?? this.freezeConsumed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (reviewsDone.present) {
      map['reviews_done'] = Variable<int>(reviewsDone.value);
    }
    if (correctDone.present) {
      map['correct_done'] = Variable<int>(correctDone.value);
    }
    if (newSeen.present) {
      map['new_seen'] = Variable<int>(newSeen.value);
    }
    if (timeMs.present) {
      map['time_ms'] = Variable<int>(timeMs.value);
    }
    if (xpEarned.present) {
      map['xp_earned'] = Variable<int>(xpEarned.value);
    }
    if (goalMet.present) {
      map['goal_met'] = Variable<bool>(goalMet.value);
    }
    if (goalValue.present) {
      map['goal_value'] = Variable<int>(goalValue.value);
    }
    if (streakAfter.present) {
      map['streak_after'] = Variable<int>(streakAfter.value);
    }
    if (freezeConsumed.present) {
      map['freeze_consumed'] = Variable<bool>(freezeConsumed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('reviewsDone: $reviewsDone, ')
          ..write('correctDone: $correctDone, ')
          ..write('newSeen: $newSeen, ')
          ..write('timeMs: $timeMs, ')
          ..write('xpEarned: $xpEarned, ')
          ..write('goalMet: $goalMet, ')
          ..write('goalValue: $goalValue, ')
          ..write('streakAfter: $streakAfter, ')
          ..write('freezeConsumed: $freezeConsumed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, Achievement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [code, unlockedAt, progress, seen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achievement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Achievement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achievement(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class Achievement extends DataClass implements Insertable<Achievement> {
  final String code;
  final int? unlockedAt;
  final int progress;
  final bool seen;
  const Achievement({
    required this.code,
    this.unlockedAt,
    required this.progress,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<int>(unlockedAt);
    }
    map['progress'] = Variable<int>(progress);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(
      code: Value(code),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      progress: Value(progress),
      seen: Value(seen),
    );
  }

  factory Achievement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achievement(
      code: serializer.fromJson<String>(json['code']),
      unlockedAt: serializer.fromJson<int?>(json['unlockedAt']),
      progress: serializer.fromJson<int>(json['progress']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'unlockedAt': serializer.toJson<int?>(unlockedAt),
      'progress': serializer.toJson<int>(progress),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  Achievement copyWith({
    String? code,
    Value<int?> unlockedAt = const Value.absent(),
    int? progress,
    bool? seen,
  }) => Achievement(
    code: code ?? this.code,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
    progress: progress ?? this.progress,
    seen: seen ?? this.seen,
  );
  Achievement copyWithCompanion(AchievementsCompanion data) {
    return Achievement(
      code: data.code.present ? data.code.value : this.code,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      progress: data.progress.present ? data.progress.value : this.progress,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achievement(')
          ..write('code: $code, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('progress: $progress, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, unlockedAt, progress, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achievement &&
          other.code == this.code &&
          other.unlockedAt == this.unlockedAt &&
          other.progress == this.progress &&
          other.seen == this.seen);
}

class AchievementsCompanion extends UpdateCompanion<Achievement> {
  final Value<String> code;
  final Value<int?> unlockedAt;
  final Value<int> progress;
  final Value<bool> seen;
  final Value<int> rowid;
  const AchievementsCompanion({
    this.code = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.progress = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsCompanion.insert({
    required String code,
    this.unlockedAt = const Value.absent(),
    this.progress = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code);
  static Insertable<Achievement> custom({
    Expression<String>? code,
    Expression<int>? unlockedAt,
    Expression<int>? progress,
    Expression<bool>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (progress != null) 'progress': progress,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsCompanion copyWith({
    Value<String>? code,
    Value<int?>? unlockedAt,
    Value<int>? progress,
    Value<bool>? seen,
    Value<int>? rowid,
  }) {
    return AchievementsCompanion(
      code: code ?? this.code,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('code: $code, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('progress: $progress, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta
    with TableInfo<$AppMetaTable, AppMetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaEntry extends DataClass implements Insertable<AppMetaEntry> {
  final String key;
  final String value;
  const AppMetaEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaEntry copyWith({String? key, String? value}) =>
      AppMetaEntry(key: key ?? this.key, value: value ?? this.value);
  AppMetaEntry copyWithCompanion(AppMetaCompanion data) {
    return AppMetaEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaEntry(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchesTable extends ImportBatches
    with TableInfo<$ImportBatchesTable, ImportBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packUidMeta = const VerificationMeta(
    'packUid',
  );
  @override
  late final GeneratedColumn<String> packUid = GeneratedColumn<String>(
    'pack_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _committedChunksMeta = const VerificationMeta(
    'committedChunks',
  );
  @override
  late final GeneratedColumn<int> committedChunks = GeneratedColumn<int>(
    'committed_chunks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalsJsonMeta = const VerificationMeta(
    'totalsJson',
  );
  @override
  late final GeneratedColumn<String> totalsJson = GeneratedColumn<String>(
    'totals_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorSummaryMeta = const VerificationMeta(
    'errorSummary',
  );
  @override
  late final GeneratedColumn<String> errorSummary = GeneratedColumn<String>(
    'error_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceType,
    sourceName,
    packUid,
    state,
    createdAt,
    committedChunks,
    totalsJson,
    errorSummary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('pack_uid')) {
      context.handle(
        _packUidMeta,
        packUid.isAcceptableOrUnknown(data['pack_uid']!, _packUidMeta),
      );
    } else if (isInserting) {
      context.missing(_packUidMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('committed_chunks')) {
      context.handle(
        _committedChunksMeta,
        committedChunks.isAcceptableOrUnknown(
          data['committed_chunks']!,
          _committedChunksMeta,
        ),
      );
    }
    if (data.containsKey('totals_json')) {
      context.handle(
        _totalsJsonMeta,
        totalsJson.isAcceptableOrUnknown(data['totals_json']!, _totalsJsonMeta),
      );
    }
    if (data.containsKey('error_summary')) {
      context.handle(
        _errorSummaryMeta,
        errorSummary.isAcceptableOrUnknown(
          data['error_summary']!,
          _errorSummaryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      packUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_uid'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      committedChunks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}committed_chunks'],
      )!,
      totalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}totals_json'],
      ),
      errorSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_summary'],
      ),
    );
  }

  @override
  $ImportBatchesTable createAlias(String alias) {
    return $ImportBatchesTable(attachedDatabase, alias);
  }
}

class ImportBatch extends DataClass implements Insertable<ImportBatch> {
  final int id;
  final String sourceType;
  final String sourceName;
  final String packUid;
  final String state;
  final int createdAt;
  final int committedChunks;
  final String? totalsJson;
  final String? errorSummary;
  const ImportBatch({
    required this.id,
    required this.sourceType,
    required this.sourceName,
    required this.packUid,
    required this.state,
    required this.createdAt,
    required this.committedChunks,
    this.totalsJson,
    this.errorSummary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['source_name'] = Variable<String>(sourceName);
    map['pack_uid'] = Variable<String>(packUid);
    map['state'] = Variable<String>(state);
    map['created_at'] = Variable<int>(createdAt);
    map['committed_chunks'] = Variable<int>(committedChunks);
    if (!nullToAbsent || totalsJson != null) {
      map['totals_json'] = Variable<String>(totalsJson);
    }
    if (!nullToAbsent || errorSummary != null) {
      map['error_summary'] = Variable<String>(errorSummary);
    }
    return map;
  }

  ImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchesCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      sourceName: Value(sourceName),
      packUid: Value(packUid),
      state: Value(state),
      createdAt: Value(createdAt),
      committedChunks: Value(committedChunks),
      totalsJson: totalsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(totalsJson),
      errorSummary: errorSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(errorSummary),
    );
  }

  factory ImportBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatch(
      id: serializer.fromJson<int>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      packUid: serializer.fromJson<String>(json['packUid']),
      state: serializer.fromJson<String>(json['state']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      committedChunks: serializer.fromJson<int>(json['committedChunks']),
      totalsJson: serializer.fromJson<String?>(json['totalsJson']),
      errorSummary: serializer.fromJson<String?>(json['errorSummary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceName': serializer.toJson<String>(sourceName),
      'packUid': serializer.toJson<String>(packUid),
      'state': serializer.toJson<String>(state),
      'createdAt': serializer.toJson<int>(createdAt),
      'committedChunks': serializer.toJson<int>(committedChunks),
      'totalsJson': serializer.toJson<String?>(totalsJson),
      'errorSummary': serializer.toJson<String?>(errorSummary),
    };
  }

  ImportBatch copyWith({
    int? id,
    String? sourceType,
    String? sourceName,
    String? packUid,
    String? state,
    int? createdAt,
    int? committedChunks,
    Value<String?> totalsJson = const Value.absent(),
    Value<String?> errorSummary = const Value.absent(),
  }) => ImportBatch(
    id: id ?? this.id,
    sourceType: sourceType ?? this.sourceType,
    sourceName: sourceName ?? this.sourceName,
    packUid: packUid ?? this.packUid,
    state: state ?? this.state,
    createdAt: createdAt ?? this.createdAt,
    committedChunks: committedChunks ?? this.committedChunks,
    totalsJson: totalsJson.present ? totalsJson.value : this.totalsJson,
    errorSummary: errorSummary.present ? errorSummary.value : this.errorSummary,
  );
  ImportBatch copyWithCompanion(ImportBatchesCompanion data) {
    return ImportBatch(
      id: data.id.present ? data.id.value : this.id,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      packUid: data.packUid.present ? data.packUid.value : this.packUid,
      state: data.state.present ? data.state.value : this.state,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      committedChunks: data.committedChunks.present
          ? data.committedChunks.value
          : this.committedChunks,
      totalsJson: data.totalsJson.present
          ? data.totalsJson.value
          : this.totalsJson,
      errorSummary: data.errorSummary.present
          ? data.errorSummary.value
          : this.errorSummary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatch(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('packUid: $packUid, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('committedChunks: $committedChunks, ')
          ..write('totalsJson: $totalsJson, ')
          ..write('errorSummary: $errorSummary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceType,
    sourceName,
    packUid,
    state,
    createdAt,
    committedChunks,
    totalsJson,
    errorSummary,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatch &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.sourceName == this.sourceName &&
          other.packUid == this.packUid &&
          other.state == this.state &&
          other.createdAt == this.createdAt &&
          other.committedChunks == this.committedChunks &&
          other.totalsJson == this.totalsJson &&
          other.errorSummary == this.errorSummary);
}

class ImportBatchesCompanion extends UpdateCompanion<ImportBatch> {
  final Value<int> id;
  final Value<String> sourceType;
  final Value<String> sourceName;
  final Value<String> packUid;
  final Value<String> state;
  final Value<int> createdAt;
  final Value<int> committedChunks;
  final Value<String?> totalsJson;
  final Value<String?> errorSummary;
  const ImportBatchesCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.packUid = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.committedChunks = const Value.absent(),
    this.totalsJson = const Value.absent(),
    this.errorSummary = const Value.absent(),
  });
  ImportBatchesCompanion.insert({
    this.id = const Value.absent(),
    required String sourceType,
    required String sourceName,
    required String packUid,
    required String state,
    required int createdAt,
    this.committedChunks = const Value.absent(),
    this.totalsJson = const Value.absent(),
    this.errorSummary = const Value.absent(),
  }) : sourceType = Value(sourceType),
       sourceName = Value(sourceName),
       packUid = Value(packUid),
       state = Value(state),
       createdAt = Value(createdAt);
  static Insertable<ImportBatch> custom({
    Expression<int>? id,
    Expression<String>? sourceType,
    Expression<String>? sourceName,
    Expression<String>? packUid,
    Expression<String>? state,
    Expression<int>? createdAt,
    Expression<int>? committedChunks,
    Expression<String>? totalsJson,
    Expression<String>? errorSummary,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceName != null) 'source_name': sourceName,
      if (packUid != null) 'pack_uid': packUid,
      if (state != null) 'state': state,
      if (createdAt != null) 'created_at': createdAt,
      if (committedChunks != null) 'committed_chunks': committedChunks,
      if (totalsJson != null) 'totals_json': totalsJson,
      if (errorSummary != null) 'error_summary': errorSummary,
    });
  }

  ImportBatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceType,
    Value<String>? sourceName,
    Value<String>? packUid,
    Value<String>? state,
    Value<int>? createdAt,
    Value<int>? committedChunks,
    Value<String?>? totalsJson,
    Value<String?>? errorSummary,
  }) {
    return ImportBatchesCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      sourceName: sourceName ?? this.sourceName,
      packUid: packUid ?? this.packUid,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      committedChunks: committedChunks ?? this.committedChunks,
      totalsJson: totalsJson ?? this.totalsJson,
      errorSummary: errorSummary ?? this.errorSummary,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (packUid.present) {
      map['pack_uid'] = Variable<String>(packUid.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (committedChunks.present) {
      map['committed_chunks'] = Variable<int>(committedChunks.value);
    }
    if (totalsJson.present) {
      map['totals_json'] = Variable<String>(totalsJson.value);
    }
    if (errorSummary.present) {
      map['error_summary'] = Variable<String>(errorSummary.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceName: $sourceName, ')
          ..write('packUid: $packUid, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('committedChunks: $committedChunks, ')
          ..write('totalsJson: $totalsJson, ')
          ..write('errorSummary: $errorSummary')
          ..write(')'))
        .toString();
  }
}

class $StagedQuestionsTable extends StagedQuestions
    with TableInfo<$StagedQuestionsTable, StagedQuestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StagedQuestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<int> batchId = GeneratedColumn<int>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES import_batches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rowNoMeta = const VerificationMeta('rowNo');
  @override
  late final GeneratedColumn<int> rowNo = GeneratedColumn<int>(
    'row_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalJsonMeta = const VerificationMeta(
    'canonicalJson',
  );
  @override
  late final GeneratedColumn<String> canonicalJson = GeneratedColumn<String>(
    'canonical_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validationJsonMeta = const VerificationMeta(
    'validationJson',
  );
  @override
  late final GeneratedColumn<String> validationJson = GeneratedColumn<String>(
    'validation_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchId,
    rowNo,
    canonicalJson,
    contentHash,
    validationJson,
    action,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staged_questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<StagedQuestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('row_no')) {
      context.handle(
        _rowNoMeta,
        rowNo.isAcceptableOrUnknown(data['row_no']!, _rowNoMeta),
      );
    } else if (isInserting) {
      context.missing(_rowNoMeta);
    }
    if (data.containsKey('canonical_json')) {
      context.handle(
        _canonicalJsonMeta,
        canonicalJson.isAcceptableOrUnknown(
          data['canonical_json']!,
          _canonicalJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalJsonMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHashMeta);
    }
    if (data.containsKey('validation_json')) {
      context.handle(
        _validationJsonMeta,
        validationJson.isAcceptableOrUnknown(
          data['validation_json']!,
          _validationJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_validationJsonMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StagedQuestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StagedQuestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_id'],
      )!,
      rowNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_no'],
      )!,
      canonicalJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_json'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      )!,
      validationJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}validation_json'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
    );
  }

  @override
  $StagedQuestionsTable createAlias(String alias) {
    return $StagedQuestionsTable(attachedDatabase, alias);
  }
}

class StagedQuestion extends DataClass implements Insertable<StagedQuestion> {
  final int id;
  final int batchId;
  final int rowNo;
  final String canonicalJson;
  final String contentHash;
  final String validationJson;
  final String action;
  const StagedQuestion({
    required this.id,
    required this.batchId,
    required this.rowNo,
    required this.canonicalJson,
    required this.contentHash,
    required this.validationJson,
    required this.action,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['batch_id'] = Variable<int>(batchId);
    map['row_no'] = Variable<int>(rowNo);
    map['canonical_json'] = Variable<String>(canonicalJson);
    map['content_hash'] = Variable<String>(contentHash);
    map['validation_json'] = Variable<String>(validationJson);
    map['action'] = Variable<String>(action);
    return map;
  }

  StagedQuestionsCompanion toCompanion(bool nullToAbsent) {
    return StagedQuestionsCompanion(
      id: Value(id),
      batchId: Value(batchId),
      rowNo: Value(rowNo),
      canonicalJson: Value(canonicalJson),
      contentHash: Value(contentHash),
      validationJson: Value(validationJson),
      action: Value(action),
    );
  }

  factory StagedQuestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StagedQuestion(
      id: serializer.fromJson<int>(json['id']),
      batchId: serializer.fromJson<int>(json['batchId']),
      rowNo: serializer.fromJson<int>(json['rowNo']),
      canonicalJson: serializer.fromJson<String>(json['canonicalJson']),
      contentHash: serializer.fromJson<String>(json['contentHash']),
      validationJson: serializer.fromJson<String>(json['validationJson']),
      action: serializer.fromJson<String>(json['action']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'batchId': serializer.toJson<int>(batchId),
      'rowNo': serializer.toJson<int>(rowNo),
      'canonicalJson': serializer.toJson<String>(canonicalJson),
      'contentHash': serializer.toJson<String>(contentHash),
      'validationJson': serializer.toJson<String>(validationJson),
      'action': serializer.toJson<String>(action),
    };
  }

  StagedQuestion copyWith({
    int? id,
    int? batchId,
    int? rowNo,
    String? canonicalJson,
    String? contentHash,
    String? validationJson,
    String? action,
  }) => StagedQuestion(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    rowNo: rowNo ?? this.rowNo,
    canonicalJson: canonicalJson ?? this.canonicalJson,
    contentHash: contentHash ?? this.contentHash,
    validationJson: validationJson ?? this.validationJson,
    action: action ?? this.action,
  );
  StagedQuestion copyWithCompanion(StagedQuestionsCompanion data) {
    return StagedQuestion(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      rowNo: data.rowNo.present ? data.rowNo.value : this.rowNo,
      canonicalJson: data.canonicalJson.present
          ? data.canonicalJson.value
          : this.canonicalJson,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      validationJson: data.validationJson.present
          ? data.validationJson.value
          : this.validationJson,
      action: data.action.present ? data.action.value : this.action,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StagedQuestion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('rowNo: $rowNo, ')
          ..write('canonicalJson: $canonicalJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('validationJson: $validationJson, ')
          ..write('action: $action')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchId,
    rowNo,
    canonicalJson,
    contentHash,
    validationJson,
    action,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StagedQuestion &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.rowNo == this.rowNo &&
          other.canonicalJson == this.canonicalJson &&
          other.contentHash == this.contentHash &&
          other.validationJson == this.validationJson &&
          other.action == this.action);
}

class StagedQuestionsCompanion extends UpdateCompanion<StagedQuestion> {
  final Value<int> id;
  final Value<int> batchId;
  final Value<int> rowNo;
  final Value<String> canonicalJson;
  final Value<String> contentHash;
  final Value<String> validationJson;
  final Value<String> action;
  const StagedQuestionsCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowNo = const Value.absent(),
    this.canonicalJson = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.validationJson = const Value.absent(),
    this.action = const Value.absent(),
  });
  StagedQuestionsCompanion.insert({
    this.id = const Value.absent(),
    required int batchId,
    required int rowNo,
    required String canonicalJson,
    required String contentHash,
    required String validationJson,
    required String action,
  }) : batchId = Value(batchId),
       rowNo = Value(rowNo),
       canonicalJson = Value(canonicalJson),
       contentHash = Value(contentHash),
       validationJson = Value(validationJson),
       action = Value(action);
  static Insertable<StagedQuestion> custom({
    Expression<int>? id,
    Expression<int>? batchId,
    Expression<int>? rowNo,
    Expression<String>? canonicalJson,
    Expression<String>? contentHash,
    Expression<String>? validationJson,
    Expression<String>? action,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (rowNo != null) 'row_no': rowNo,
      if (canonicalJson != null) 'canonical_json': canonicalJson,
      if (contentHash != null) 'content_hash': contentHash,
      if (validationJson != null) 'validation_json': validationJson,
      if (action != null) 'action': action,
    });
  }

  StagedQuestionsCompanion copyWith({
    Value<int>? id,
    Value<int>? batchId,
    Value<int>? rowNo,
    Value<String>? canonicalJson,
    Value<String>? contentHash,
    Value<String>? validationJson,
    Value<String>? action,
  }) {
    return StagedQuestionsCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      rowNo: rowNo ?? this.rowNo,
      canonicalJson: canonicalJson ?? this.canonicalJson,
      contentHash: contentHash ?? this.contentHash,
      validationJson: validationJson ?? this.validationJson,
      action: action ?? this.action,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<int>(batchId.value);
    }
    if (rowNo.present) {
      map['row_no'] = Variable<int>(rowNo.value);
    }
    if (canonicalJson.present) {
      map['canonical_json'] = Variable<String>(canonicalJson.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (validationJson.present) {
      map['validation_json'] = Variable<String>(validationJson.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StagedQuestionsCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('rowNo: $rowNo, ')
          ..write('canonicalJson: $canonicalJson, ')
          ..write('contentHash: $contentHash, ')
          ..write('validationJson: $validationJson, ')
          ..write('action: $action')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('question'),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    kind,
    path,
    hash,
    bytes,
    place,
    width,
    height,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final int id;
  final int questionId;
  final String kind;

  /// The file's name in the media folder.
  final String path;
  final String hash;
  final int bytes;
  final String place;
  final int? width;
  final int? height;
  const Attachment({
    required this.id,
    required this.questionId,
    required this.kind,
    required this.path,
    required this.hash,
    required this.bytes,
    required this.place,
    this.width,
    this.height,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    map['kind'] = Variable<String>(kind);
    map['path'] = Variable<String>(path);
    map['hash'] = Variable<String>(hash);
    map['bytes'] = Variable<int>(bytes);
    map['place'] = Variable<String>(place);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      kind: Value(kind),
      path: Value(path),
      hash: Value(hash),
      bytes: Value(bytes),
      place: Value(place),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      kind: serializer.fromJson<String>(json['kind']),
      path: serializer.fromJson<String>(json['path']),
      hash: serializer.fromJson<String>(json['hash']),
      bytes: serializer.fromJson<int>(json['bytes']),
      place: serializer.fromJson<String>(json['place']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'kind': serializer.toJson<String>(kind),
      'path': serializer.toJson<String>(path),
      'hash': serializer.toJson<String>(hash),
      'bytes': serializer.toJson<int>(bytes),
      'place': serializer.toJson<String>(place),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
    };
  }

  Attachment copyWith({
    int? id,
    int? questionId,
    String? kind,
    String? path,
    String? hash,
    int? bytes,
    String? place,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
  }) => Attachment(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    kind: kind ?? this.kind,
    path: path ?? this.path,
    hash: hash ?? this.hash,
    bytes: bytes ?? this.bytes,
    place: place ?? this.place,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      path: data.path.present ? data.path.value : this.path,
      hash: data.hash.present ? data.hash.value : this.hash,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      place: data.place.present ? data.place.value : this.place,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('hash: $hash, ')
          ..write('bytes: $bytes, ')
          ..write('place: $place, ')
          ..write('width: $width, ')
          ..write('height: $height')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    questionId,
    kind,
    path,
    hash,
    bytes,
    place,
    width,
    height,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.kind == this.kind &&
          other.path == this.path &&
          other.hash == this.hash &&
          other.bytes == this.bytes &&
          other.place == this.place &&
          other.width == this.width &&
          other.height == this.height);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<String> kind;
  final Value<String> path;
  final Value<String> hash;
  final Value<int> bytes;
  final Value<String> place;
  final Value<int?> width;
  final Value<int?> height;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.path = const Value.absent(),
    this.hash = const Value.absent(),
    this.bytes = const Value.absent(),
    this.place = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    required String kind,
    required String path,
    required String hash,
    required int bytes,
    this.place = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
  }) : questionId = Value(questionId),
       kind = Value(kind),
       path = Value(path),
       hash = Value(hash),
       bytes = Value(bytes);
  static Insertable<Attachment> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<String>? kind,
    Expression<String>? path,
    Expression<String>? hash,
    Expression<int>? bytes,
    Expression<String>? place,
    Expression<int>? width,
    Expression<int>? height,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (kind != null) 'kind': kind,
      if (path != null) 'path': path,
      if (hash != null) 'hash': hash,
      if (bytes != null) 'bytes': bytes,
      if (place != null) 'place': place,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
    });
  }

  AttachmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? questionId,
    Value<String>? kind,
    Value<String>? path,
    Value<String>? hash,
    Value<int>? bytes,
    Value<String>? place,
    Value<int?>? width,
    Value<int?>? height,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      kind: kind ?? this.kind,
      path: path ?? this.path,
      hash: hash ?? this.hash,
      bytes: bytes ?? this.bytes,
      place: place ?? this.place,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('hash: $hash, ')
          ..write('bytes: $bytes, ')
          ..write('place: $place, ')
          ..write('width: $width, ')
          ..write('height: $height')
          ..write(')'))
        .toString();
  }
}

class $QuestionRevisionsTable extends QuestionRevisions
    with TableInfo<$QuestionRevisionsTable, QuestionRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentJsonMeta = const VerificationMeta(
    'contentJson',
  );
  @override
  late final GeneratedColumn<String> contentJson = GeneratedColumn<String>(
    'content_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceBatchIdMeta = const VerificationMeta(
    'sourceBatchId',
  );
  @override
  late final GeneratedColumn<int> sourceBatchId = GeneratedColumn<int>(
    'source_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    rev,
    contentJson,
    sourceBatchId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('content_json')) {
      context.handle(
        _contentJsonMeta,
        contentJson.isAcceptableOrUnknown(
          data['content_json']!,
          _contentJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentJsonMeta);
    }
    if (data.containsKey('source_batch_id')) {
      context.handle(
        _sourceBatchIdMeta,
        sourceBatchId.isAcceptableOrUnknown(
          data['source_batch_id']!,
          _sourceBatchIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      contentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_json'],
      )!,
      sourceBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_batch_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QuestionRevisionsTable createAlias(String alias) {
    return $QuestionRevisionsTable(attachedDatabase, alias);
  }
}

class QuestionRevision extends DataClass
    implements Insertable<QuestionRevision> {
  final int id;
  final int questionId;
  final int rev;
  final String contentJson;
  final int? sourceBatchId;
  final int createdAt;
  const QuestionRevision({
    required this.id,
    required this.questionId,
    required this.rev,
    required this.contentJson,
    this.sourceBatchId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_id'] = Variable<int>(questionId);
    map['rev'] = Variable<int>(rev);
    map['content_json'] = Variable<String>(contentJson);
    if (!nullToAbsent || sourceBatchId != null) {
      map['source_batch_id'] = Variable<int>(sourceBatchId);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  QuestionRevisionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionRevisionsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      rev: Value(rev),
      contentJson: Value(contentJson),
      sourceBatchId: sourceBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceBatchId),
      createdAt: Value(createdAt),
    );
  }

  factory QuestionRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionRevision(
      id: serializer.fromJson<int>(json['id']),
      questionId: serializer.fromJson<int>(json['questionId']),
      rev: serializer.fromJson<int>(json['rev']),
      contentJson: serializer.fromJson<String>(json['contentJson']),
      sourceBatchId: serializer.fromJson<int?>(json['sourceBatchId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionId': serializer.toJson<int>(questionId),
      'rev': serializer.toJson<int>(rev),
      'contentJson': serializer.toJson<String>(contentJson),
      'sourceBatchId': serializer.toJson<int?>(sourceBatchId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  QuestionRevision copyWith({
    int? id,
    int? questionId,
    int? rev,
    String? contentJson,
    Value<int?> sourceBatchId = const Value.absent(),
    int? createdAt,
  }) => QuestionRevision(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    rev: rev ?? this.rev,
    contentJson: contentJson ?? this.contentJson,
    sourceBatchId: sourceBatchId.present
        ? sourceBatchId.value
        : this.sourceBatchId,
    createdAt: createdAt ?? this.createdAt,
  );
  QuestionRevision copyWithCompanion(QuestionRevisionsCompanion data) {
    return QuestionRevision(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      rev: data.rev.present ? data.rev.value : this.rev,
      contentJson: data.contentJson.present
          ? data.contentJson.value
          : this.contentJson,
      sourceBatchId: data.sourceBatchId.present
          ? data.sourceBatchId.value
          : this.sourceBatchId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionRevision(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('rev: $rev, ')
          ..write('contentJson: $contentJson, ')
          ..write('sourceBatchId: $sourceBatchId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, questionId, rev, contentJson, sourceBatchId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionRevision &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.rev == this.rev &&
          other.contentJson == this.contentJson &&
          other.sourceBatchId == this.sourceBatchId &&
          other.createdAt == this.createdAt);
}

class QuestionRevisionsCompanion extends UpdateCompanion<QuestionRevision> {
  final Value<int> id;
  final Value<int> questionId;
  final Value<int> rev;
  final Value<String> contentJson;
  final Value<int?> sourceBatchId;
  final Value<int> createdAt;
  const QuestionRevisionsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.rev = const Value.absent(),
    this.contentJson = const Value.absent(),
    this.sourceBatchId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  QuestionRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int questionId,
    required int rev,
    required String contentJson,
    this.sourceBatchId = const Value.absent(),
    required int createdAt,
  }) : questionId = Value(questionId),
       rev = Value(rev),
       contentJson = Value(contentJson),
       createdAt = Value(createdAt);
  static Insertable<QuestionRevision> custom({
    Expression<int>? id,
    Expression<int>? questionId,
    Expression<int>? rev,
    Expression<String>? contentJson,
    Expression<int>? sourceBatchId,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (rev != null) 'rev': rev,
      if (contentJson != null) 'content_json': contentJson,
      if (sourceBatchId != null) 'source_batch_id': sourceBatchId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  QuestionRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? questionId,
    Value<int>? rev,
    Value<String>? contentJson,
    Value<int?>? sourceBatchId,
    Value<int>? createdAt,
  }) {
    return QuestionRevisionsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      rev: rev ?? this.rev,
      contentJson: contentJson ?? this.contentJson,
      sourceBatchId: sourceBatchId ?? this.sourceBatchId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (contentJson.present) {
      map['content_json'] = Variable<String>(contentJson.value);
    }
    if (sourceBatchId.present) {
      map['source_batch_id'] = Variable<int>(sourceBatchId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('rev: $rev, ')
          ..write('contentJson: $contentJson, ')
          ..write('sourceBatchId: $sourceBatchId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $QuestionNotesTable extends QuestionNotes
    with TableInfo<$QuestionNotesTable, QuestionNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [questionId, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  QuestionNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionNote(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $QuestionNotesTable createAlias(String alias) {
    return $QuestionNotesTable(attachedDatabase, alias);
  }
}

class QuestionNote extends DataClass implements Insertable<QuestionNote> {
  final int questionId;
  final String body;
  final int updatedAt;
  const QuestionNote({
    required this.questionId,
    required this.body,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<int>(questionId);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  QuestionNotesCompanion toCompanion(bool nullToAbsent) {
    return QuestionNotesCompanion(
      questionId: Value(questionId),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory QuestionNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionNote(
      questionId: serializer.fromJson<int>(json['questionId']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<int>(questionId),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  QuestionNote copyWith({int? questionId, String? body, int? updatedAt}) =>
      QuestionNote(
        questionId: questionId ?? this.questionId,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  QuestionNote copyWithCompanion(QuestionNotesCompanion data) {
    return QuestionNote(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionNote(')
          ..write('questionId: $questionId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionNote &&
          other.questionId == this.questionId &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class QuestionNotesCompanion extends UpdateCompanion<QuestionNote> {
  final Value<int> questionId;
  final Value<String> body;
  final Value<int> updatedAt;
  const QuestionNotesCompanion({
    this.questionId = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  QuestionNotesCompanion.insert({
    this.questionId = const Value.absent(),
    required String body,
    required int updatedAt,
  }) : body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<QuestionNote> custom({
    Expression<int>? questionId,
    Expression<String>? body,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  QuestionNotesCompanion copyWith({
    Value<int>? questionId,
    Value<String>? body,
    Value<int>? updatedAt,
  }) {
    return QuestionNotesCompanion(
      questionId: questionId ?? this.questionId,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionNotesCompanion(')
          ..write('questionId: $questionId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, Collection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSystemMeta = const VerificationMeta(
    'isSystem',
  );
  @override
  late final GeneratedColumn<bool> isSystem = GeneratedColumn<bool>(
    'is_system',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isSystem,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Collection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_system')) {
      context.handle(
        _isSystemMeta,
        isSystem.isAcceptableOrUnknown(data['is_system']!, _isSystemMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Collection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Collection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class Collection extends DataClass implements Insertable<Collection> {
  final int id;
  final String name;

  /// The one behind the star button. Its name is translated on screen, and it
  /// can't be renamed or deleted.
  final bool isSystem;
  final int createdAt;
  final int updatedAt;
  const Collection({
    required this.id,
    required this.name,
    required this.isSystem,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_system'] = Variable<bool>(isSystem);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      name: Value(name),
      isSystem: Value(isSystem),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Collection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Collection(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isSystem: serializer.fromJson<bool>(json['isSystem']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isSystem': serializer.toJson<bool>(isSystem),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Collection copyWith({
    int? id,
    String? name,
    bool? isSystem,
    int? createdAt,
    int? updatedAt,
  }) => Collection(
    id: id ?? this.id,
    name: name ?? this.name,
    isSystem: isSystem ?? this.isSystem,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Collection copyWithCompanion(CollectionsCompanion data) {
    return Collection(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Collection(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isSystem, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Collection &&
          other.id == this.id &&
          other.name == this.name &&
          other.isSystem == this.isSystem &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CollectionsCompanion extends UpdateCompanion<Collection> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isSystem;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isSystem = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Collection> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isSystem,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isSystem != null) 'is_system': isSystem,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isSystem,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isSystem: isSystem ?? this.isSystem,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isSystem.present) {
      map['is_system'] = Variable<bool>(isSystem.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isSystem: $isSystem, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionItemsTable extends CollectionItems
    with TableInfo<$CollectionItemsTable, CollectionItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES collections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<int> questionId = GeneratedColumn<int>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [collectionId, questionId, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collectionId, questionId};
  @override
  CollectionItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionItem(
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $CollectionItemsTable createAlias(String alias) {
    return $CollectionItemsTable(attachedDatabase, alias);
  }
}

class CollectionItem extends DataClass implements Insertable<CollectionItem> {
  final int collectionId;
  final int questionId;
  final int addedAt;
  const CollectionItem({
    required this.collectionId,
    required this.questionId,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collection_id'] = Variable<int>(collectionId);
    map['question_id'] = Variable<int>(questionId);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  CollectionItemsCompanion toCompanion(bool nullToAbsent) {
    return CollectionItemsCompanion(
      collectionId: Value(collectionId),
      questionId: Value(questionId),
      addedAt: Value(addedAt),
    );
  }

  factory CollectionItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionItem(
      collectionId: serializer.fromJson<int>(json['collectionId']),
      questionId: serializer.fromJson<int>(json['questionId']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collectionId': serializer.toJson<int>(collectionId),
      'questionId': serializer.toJson<int>(questionId),
      'addedAt': serializer.toJson<int>(addedAt),
    };
  }

  CollectionItem copyWith({int? collectionId, int? questionId, int? addedAt}) =>
      CollectionItem(
        collectionId: collectionId ?? this.collectionId,
        questionId: questionId ?? this.questionId,
        addedAt: addedAt ?? this.addedAt,
      );
  CollectionItem copyWithCompanion(CollectionItemsCompanion data) {
    return CollectionItem(
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionItem(')
          ..write('collectionId: $collectionId, ')
          ..write('questionId: $questionId, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(collectionId, questionId, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionItem &&
          other.collectionId == this.collectionId &&
          other.questionId == this.questionId &&
          other.addedAt == this.addedAt);
}

class CollectionItemsCompanion extends UpdateCompanion<CollectionItem> {
  final Value<int> collectionId;
  final Value<int> questionId;
  final Value<int> addedAt;
  final Value<int> rowid;
  const CollectionItemsCompanion({
    this.collectionId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionItemsCompanion.insert({
    required int collectionId,
    required int questionId,
    required int addedAt,
    this.rowid = const Value.absent(),
  }) : collectionId = Value(collectionId),
       questionId = Value(questionId),
       addedAt = Value(addedAt);
  static Insertable<CollectionItem> custom({
    Expression<int>? collectionId,
    Expression<int>? questionId,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collectionId != null) 'collection_id': collectionId,
      if (questionId != null) 'question_id': questionId,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionItemsCompanion copyWith({
    Value<int>? collectionId,
    Value<int>? questionId,
    Value<int>? addedAt,
    Value<int>? rowid,
  }) {
    return CollectionItemsCompanion(
      collectionId: collectionId ?? this.collectionId,
      questionId: questionId ?? this.questionId,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<int>(questionId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionItemsCompanion(')
          ..write('collectionId: $collectionId, ')
          ..write('questionId: $questionId, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CertificationsTable extends Certifications
    with TableInfo<$CertificationsTable, Certification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CertificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examDateMeta = const VerificationMeta(
    'examDate',
  );
  @override
  late final GeneratedColumn<int> examDate = GeneratedColumn<int>(
    'exam_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetScoreMeta = const VerificationMeta(
    'targetScore',
  );
  @override
  late final GeneratedColumn<int> targetScore = GeneratedColumn<int>(
    'target_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('planned'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    examDate,
    targetScore,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'certifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Certification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('exam_date')) {
      context.handle(
        _examDateMeta,
        examDate.isAcceptableOrUnknown(data['exam_date']!, _examDateMeta),
      );
    }
    if (data.containsKey('target_score')) {
      context.handle(
        _targetScoreMeta,
        targetScore.isAcceptableOrUnknown(
          data['target_score']!,
          _targetScoreMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Certification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Certification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      examDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_date'],
      ),
      targetScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_score'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CertificationsTable createAlias(String alias) {
    return $CertificationsTable(attachedDatabase, alias);
  }
}

class Certification extends DataClass implements Insertable<Certification> {
  final int id;
  final String name;
  final int? examDate;
  final int? targetScore;
  final String status;
  final int createdAt;
  final int updatedAt;
  const Certification({
    required this.id,
    required this.name,
    this.examDate,
    this.targetScore,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || examDate != null) {
      map['exam_date'] = Variable<int>(examDate);
    }
    if (!nullToAbsent || targetScore != null) {
      map['target_score'] = Variable<int>(targetScore);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CertificationsCompanion toCompanion(bool nullToAbsent) {
    return CertificationsCompanion(
      id: Value(id),
      name: Value(name),
      examDate: examDate == null && nullToAbsent
          ? const Value.absent()
          : Value(examDate),
      targetScore: targetScore == null && nullToAbsent
          ? const Value.absent()
          : Value(targetScore),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Certification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Certification(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      examDate: serializer.fromJson<int?>(json['examDate']),
      targetScore: serializer.fromJson<int?>(json['targetScore']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'examDate': serializer.toJson<int?>(examDate),
      'targetScore': serializer.toJson<int?>(targetScore),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Certification copyWith({
    int? id,
    String? name,
    Value<int?> examDate = const Value.absent(),
    Value<int?> targetScore = const Value.absent(),
    String? status,
    int? createdAt,
    int? updatedAt,
  }) => Certification(
    id: id ?? this.id,
    name: name ?? this.name,
    examDate: examDate.present ? examDate.value : this.examDate,
    targetScore: targetScore.present ? targetScore.value : this.targetScore,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Certification copyWithCompanion(CertificationsCompanion data) {
    return Certification(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      examDate: data.examDate.present ? data.examDate.value : this.examDate,
      targetScore: data.targetScore.present
          ? data.targetScore.value
          : this.targetScore,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Certification(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('examDate: $examDate, ')
          ..write('targetScore: $targetScore, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    examDate,
    targetScore,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Certification &&
          other.id == this.id &&
          other.name == this.name &&
          other.examDate == this.examDate &&
          other.targetScore == this.targetScore &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CertificationsCompanion extends UpdateCompanion<Certification> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> examDate;
  final Value<int?> targetScore;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const CertificationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.examDate = const Value.absent(),
    this.targetScore = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CertificationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.examDate = const Value.absent(),
    this.targetScore = const Value.absent(),
    this.status = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Certification> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? examDate,
    Expression<int>? targetScore,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (examDate != null) 'exam_date': examDate,
      if (targetScore != null) 'target_score': targetScore,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CertificationsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? examDate,
    Value<int?>? targetScore,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return CertificationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      examDate: examDate ?? this.examDate,
      targetScore: targetScore ?? this.targetScore,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (examDate.present) {
      map['exam_date'] = Variable<int>(examDate.value);
    }
    if (targetScore.present) {
      map['target_score'] = Variable<int>(targetScore.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CertificationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('examDate: $examDate, ')
          ..write('targetScore: $targetScore, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CertificationPacksTable extends CertificationPacks
    with TableInfo<$CertificationPacksTable, CertificationPack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CertificationPacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _certIdMeta = const VerificationMeta('certId');
  @override
  late final GeneratedColumn<int> certId = GeneratedColumn<int>(
    'cert_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES certifications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<int> packId = GeneratedColumn<int>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES packs (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [certId, packId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'certification_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CertificationPack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cert_id')) {
      context.handle(
        _certIdMeta,
        certId.isAcceptableOrUnknown(data['cert_id']!, _certIdMeta),
      );
    } else if (isInserting) {
      context.missing(_certIdMeta);
    }
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {certId, packId};
  @override
  CertificationPack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CertificationPack(
      certId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cert_id'],
      )!,
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_id'],
      )!,
    );
  }

  @override
  $CertificationPacksTable createAlias(String alias) {
    return $CertificationPacksTable(attachedDatabase, alias);
  }
}

class CertificationPack extends DataClass
    implements Insertable<CertificationPack> {
  final int certId;
  final int packId;
  const CertificationPack({required this.certId, required this.packId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cert_id'] = Variable<int>(certId);
    map['pack_id'] = Variable<int>(packId);
    return map;
  }

  CertificationPacksCompanion toCompanion(bool nullToAbsent) {
    return CertificationPacksCompanion(
      certId: Value(certId),
      packId: Value(packId),
    );
  }

  factory CertificationPack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CertificationPack(
      certId: serializer.fromJson<int>(json['certId']),
      packId: serializer.fromJson<int>(json['packId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'certId': serializer.toJson<int>(certId),
      'packId': serializer.toJson<int>(packId),
    };
  }

  CertificationPack copyWith({int? certId, int? packId}) => CertificationPack(
    certId: certId ?? this.certId,
    packId: packId ?? this.packId,
  );
  CertificationPack copyWithCompanion(CertificationPacksCompanion data) {
    return CertificationPack(
      certId: data.certId.present ? data.certId.value : this.certId,
      packId: data.packId.present ? data.packId.value : this.packId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CertificationPack(')
          ..write('certId: $certId, ')
          ..write('packId: $packId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(certId, packId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CertificationPack &&
          other.certId == this.certId &&
          other.packId == this.packId);
}

class CertificationPacksCompanion extends UpdateCompanion<CertificationPack> {
  final Value<int> certId;
  final Value<int> packId;
  final Value<int> rowid;
  const CertificationPacksCompanion({
    this.certId = const Value.absent(),
    this.packId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CertificationPacksCompanion.insert({
    required int certId,
    required int packId,
    this.rowid = const Value.absent(),
  }) : certId = Value(certId),
       packId = Value(packId);
  static Insertable<CertificationPack> custom({
    Expression<int>? certId,
    Expression<int>? packId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (certId != null) 'cert_id': certId,
      if (packId != null) 'pack_id': packId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CertificationPacksCompanion copyWith({
    Value<int>? certId,
    Value<int>? packId,
    Value<int>? rowid,
  }) {
    return CertificationPacksCompanion(
      certId: certId ?? this.certId,
      packId: packId ?? this.packId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (certId.present) {
      map['cert_id'] = Variable<int>(certId.value);
    }
    if (packId.present) {
      map['pack_id'] = Variable<int>(packId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CertificationPacksCompanion(')
          ..write('certId: $certId, ')
          ..write('packId: $packId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$QeDatabase extends GeneratedDatabase {
  _$QeDatabase(QueryExecutor e) : super(e);
  $QeDatabaseManager get managers => $QeDatabaseManager(this);
  late final $PacksTable packs = $PacksTable(this);
  late final $TopicsTable topics = $TopicsTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $ReviewStatesTable reviewStates = $ReviewStatesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $ReviewLogTable reviewLog = $ReviewLogTable(this);
  late final $DailyStatsTable dailyStats = $DailyStatsTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $ImportBatchesTable importBatches = $ImportBatchesTable(this);
  late final $StagedQuestionsTable stagedQuestions = $StagedQuestionsTable(
    this,
  );
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $QuestionRevisionsTable questionRevisions =
      $QuestionRevisionsTable(this);
  late final $QuestionNotesTable questionNotes = $QuestionNotesTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $CollectionItemsTable collectionItems = $CollectionItemsTable(
    this,
  );
  late final $CertificationsTable certifications = $CertificationsTable(this);
  late final $CertificationPacksTable certificationPacks =
      $CertificationPacksTable(this);
  late final PacksDao packsDao = PacksDao(this as QeDatabase);
  late final QuestionsDao questionsDao = QuestionsDao(this as QeDatabase);
  late final LearningDao learningDao = LearningDao(this as QeDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    packs,
    topics,
    questions,
    reviewStates,
    sessions,
    reviewLog,
    dailyStats,
    achievements,
    appMeta,
    importBatches,
    stagedQuestions,
    attachments,
    questionRevisions,
    questionNotes,
    collections,
    collectionItems,
    certifications,
    certificationPacks,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'packs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('topics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'packs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('questions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'topics',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('questions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'import_batches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('staged_questions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('question_revisions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('question_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'collections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('collection_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('collection_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'certifications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('certification_packs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'packs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('certification_packs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PacksTableCreateCompanionBuilder =
    PacksCompanion Function({
      Value<int> id,
      required String packUid,
      required String title,
      Value<String> certification,
      Value<int> version,
      required int schemaVersion,
      Value<String> language,
      Value<String> author,
      Value<String> description,
      Value<String> sourceFile,
      required int questionCount,
      Value<bool> isArchived,
      Value<bool> isPaused,
      required int importedAt,
      required int updatedAt,
      Value<int?> deletedAt,
      Value<String> overview,
    });
typedef $$PacksTableUpdateCompanionBuilder =
    PacksCompanion Function({
      Value<int> id,
      Value<String> packUid,
      Value<String> title,
      Value<String> certification,
      Value<int> version,
      Value<int> schemaVersion,
      Value<String> language,
      Value<String> author,
      Value<String> description,
      Value<String> sourceFile,
      Value<int> questionCount,
      Value<bool> isArchived,
      Value<bool> isPaused,
      Value<int> importedAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> overview,
    });

final class $$PacksTableReferences
    extends BaseReferences<_$QeDatabase, $PacksTable, Pack> {
  $$PacksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TopicsTable, List<Topic>> _topicsRefsTable(
    _$QeDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.topics,
    aliasName: $_aliasNameGenerator(db.packs.id, db.topics.packId),
  );

  $$TopicsTableProcessedTableManager get topicsRefs {
    final manager = $$TopicsTableTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.packId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_topicsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: $_aliasNameGenerator(db.packs.id, db.questions.packId),
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.packId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CertificationPacksTable, List<CertificationPack>>
  _certificationPacksRefsTable(_$QeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.certificationPacks,
        aliasName: $_aliasNameGenerator(
          db.packs.id,
          db.certificationPacks.packId,
        ),
      );

  $$CertificationPacksTableProcessedTableManager get certificationPacksRefs {
    final manager = $$CertificationPacksTableTableManager(
      $_db,
      $_db.certificationPacks,
    ).filter((f) => f.packId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _certificationPacksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PacksTableFilterComposer extends Composer<_$QeDatabase, $PacksTable> {
  $$PacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packUid => $composableBuilder(
    column: $table.packUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get certification => $composableBuilder(
    column: $table.certification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> topicsRefs(
    Expression<bool> Function($$TopicsTableFilterComposer f) f,
  ) {
    final $$TopicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.packId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TopicsTableFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.packId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> certificationPacksRefs(
    Expression<bool> Function($$CertificationPacksTableFilterComposer f) f,
  ) {
    final $$CertificationPacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.certificationPacks,
      getReferencedColumn: (t) => t.packId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CertificationPacksTableFilterComposer(
            $db: $db,
            $table: $db.certificationPacks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PacksTableOrderingComposer extends Composer<_$QeDatabase, $PacksTable> {
  $$PacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packUid => $composableBuilder(
    column: $table.packUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get certification => $composableBuilder(
    column: $table.certification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaused => $composableBuilder(
    column: $table.isPaused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PacksTableAnnotationComposer
    extends Composer<_$QeDatabase, $PacksTable> {
  $$PacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packUid =>
      $composableBuilder(column: $table.packUid, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get certification => $composableBuilder(
    column: $table.certification,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceFile => $composableBuilder(
    column: $table.sourceFile,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPaused =>
      $composableBuilder(column: $table.isPaused, builder: (column) => column);

  GeneratedColumn<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  Expression<T> topicsRefs<T extends Object>(
    Expression<T> Function($$TopicsTableAnnotationComposer a) f,
  ) {
    final $$TopicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.packId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TopicsTableAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.packId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> certificationPacksRefs<T extends Object>(
    Expression<T> Function($$CertificationPacksTableAnnotationComposer a) f,
  ) {
    final $$CertificationPacksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.certificationPacks,
          getReferencedColumn: (t) => t.packId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CertificationPacksTableAnnotationComposer(
                $db: $db,
                $table: $db.certificationPacks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PacksTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $PacksTable,
          Pack,
          $$PacksTableFilterComposer,
          $$PacksTableOrderingComposer,
          $$PacksTableAnnotationComposer,
          $$PacksTableCreateCompanionBuilder,
          $$PacksTableUpdateCompanionBuilder,
          (Pack, $$PacksTableReferences),
          Pack,
          PrefetchHooks Function({
            bool topicsRefs,
            bool questionsRefs,
            bool certificationPacksRefs,
          })
        > {
  $$PacksTableTableManager(_$QeDatabase db, $PacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> packUid = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> certification = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> sourceFile = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                Value<int> importedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> overview = const Value.absent(),
              }) => PacksCompanion(
                id: id,
                packUid: packUid,
                title: title,
                certification: certification,
                version: version,
                schemaVersion: schemaVersion,
                language: language,
                author: author,
                description: description,
                sourceFile: sourceFile,
                questionCount: questionCount,
                isArchived: isArchived,
                isPaused: isPaused,
                importedAt: importedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                overview: overview,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String packUid,
                required String title,
                Value<String> certification = const Value.absent(),
                Value<int> version = const Value.absent(),
                required int schemaVersion,
                Value<String> language = const Value.absent(),
                Value<String> author = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> sourceFile = const Value.absent(),
                required int questionCount,
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isPaused = const Value.absent(),
                required int importedAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<String> overview = const Value.absent(),
              }) => PacksCompanion.insert(
                id: id,
                packUid: packUid,
                title: title,
                certification: certification,
                version: version,
                schemaVersion: schemaVersion,
                language: language,
                author: author,
                description: description,
                sourceFile: sourceFile,
                questionCount: questionCount,
                isArchived: isArchived,
                isPaused: isPaused,
                importedAt: importedAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                overview: overview,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PacksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                topicsRefs = false,
                questionsRefs = false,
                certificationPacksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (topicsRefs) db.topics,
                    if (questionsRefs) db.questions,
                    if (certificationPacksRefs) db.certificationPacks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (topicsRefs)
                        await $_getPrefetchedData<Pack, $PacksTable, Topic>(
                          currentTable: table,
                          referencedTable: $$PacksTableReferences
                              ._topicsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PacksTableReferences(db, table, p0).topicsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.packId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (questionsRefs)
                        await $_getPrefetchedData<Pack, $PacksTable, Question>(
                          currentTable: table,
                          referencedTable: $$PacksTableReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PacksTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.packId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (certificationPacksRefs)
                        await $_getPrefetchedData<
                          Pack,
                          $PacksTable,
                          CertificationPack
                        >(
                          currentTable: table,
                          referencedTable: $$PacksTableReferences
                              ._certificationPacksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PacksTableReferences(
                                db,
                                table,
                                p0,
                              ).certificationPacksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.packId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PacksTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $PacksTable,
      Pack,
      $$PacksTableFilterComposer,
      $$PacksTableOrderingComposer,
      $$PacksTableAnnotationComposer,
      $$PacksTableCreateCompanionBuilder,
      $$PacksTableUpdateCompanionBuilder,
      (Pack, $$PacksTableReferences),
      Pack,
      PrefetchHooks Function({
        bool topicsRefs,
        bool questionsRefs,
        bool certificationPacksRefs,
      })
    >;
typedef $$TopicsTableCreateCompanionBuilder =
    TopicsCompanion Function({
      Value<int> id,
      required int packId,
      required String name,
      required int sortOrder,
      Value<String> summary,
      Value<String> keyPoints,
      Value<String> whyEssential,
      Value<bool> introSeen,
      Value<int?> updatedAt,
      Value<int?> deletedAt,
    });
typedef $$TopicsTableUpdateCompanionBuilder =
    TopicsCompanion Function({
      Value<int> id,
      Value<int> packId,
      Value<String> name,
      Value<int> sortOrder,
      Value<String> summary,
      Value<String> keyPoints,
      Value<String> whyEssential,
      Value<bool> introSeen,
      Value<int?> updatedAt,
      Value<int?> deletedAt,
    });

final class $$TopicsTableReferences
    extends BaseReferences<_$QeDatabase, $TopicsTable, Topic> {
  $$TopicsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PacksTable _packIdTable(_$QeDatabase db) =>
      db.packs.createAlias($_aliasNameGenerator(db.topics.packId, db.packs.id));

  $$PacksTableProcessedTableManager get packId {
    final $_column = $_itemColumn<int>('pack_id')!;

    final manager = $$PacksTableTableManager(
      $_db,
      $_db.packs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$QuestionsTable, List<Question>>
  _questionsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: $_aliasNameGenerator(db.topics.id, db.questions.topicId),
  );

  $$QuestionsTableProcessedTableManager get questionsRefs {
    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.topicId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TopicsTableFilterComposer extends Composer<_$QeDatabase, $TopicsTable> {
  $$TopicsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyPoints => $composableBuilder(
    column: $table.keyPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whyEssential => $composableBuilder(
    column: $table.whyEssential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get introSeen => $composableBuilder(
    column: $table.introSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PacksTableFilterComposer get packId {
    final $$PacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableFilterComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($$QuestionsTableFilterComposer f) f,
  ) {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TopicsTableOrderingComposer
    extends Composer<_$QeDatabase, $TopicsTable> {
  $$TopicsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyPoints => $composableBuilder(
    column: $table.keyPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whyEssential => $composableBuilder(
    column: $table.whyEssential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get introSeen => $composableBuilder(
    column: $table.introSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PacksTableOrderingComposer get packId {
    final $$PacksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableOrderingComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TopicsTableAnnotationComposer
    extends Composer<_$QeDatabase, $TopicsTable> {
  $$TopicsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get keyPoints =>
      $composableBuilder(column: $table.keyPoints, builder: (column) => column);

  GeneratedColumn<String> get whyEssential => $composableBuilder(
    column: $table.whyEssential,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get introSeen =>
      $composableBuilder(column: $table.introSeen, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PacksTableAnnotationComposer get packId {
    final $$PacksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableAnnotationComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($$QuestionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TopicsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $TopicsTable,
          Topic,
          $$TopicsTableFilterComposer,
          $$TopicsTableOrderingComposer,
          $$TopicsTableAnnotationComposer,
          $$TopicsTableCreateCompanionBuilder,
          $$TopicsTableUpdateCompanionBuilder,
          (Topic, $$TopicsTableReferences),
          Topic,
          PrefetchHooks Function({bool packId, bool questionsRefs})
        > {
  $$TopicsTableTableManager(_$QeDatabase db, $TopicsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TopicsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TopicsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TopicsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> packId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> keyPoints = const Value.absent(),
                Value<String> whyEssential = const Value.absent(),
                Value<bool> introSeen = const Value.absent(),
                Value<int?> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
              }) => TopicsCompanion(
                id: id,
                packId: packId,
                name: name,
                sortOrder: sortOrder,
                summary: summary,
                keyPoints: keyPoints,
                whyEssential: whyEssential,
                introSeen: introSeen,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int packId,
                required String name,
                required int sortOrder,
                Value<String> summary = const Value.absent(),
                Value<String> keyPoints = const Value.absent(),
                Value<String> whyEssential = const Value.absent(),
                Value<bool> introSeen = const Value.absent(),
                Value<int?> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
              }) => TopicsCompanion.insert(
                id: id,
                packId: packId,
                name: name,
                sortOrder: sortOrder,
                summary: summary,
                keyPoints: keyPoints,
                whyEssential: whyEssential,
                introSeen: introSeen,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TopicsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({packId = false, questionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (questionsRefs) db.questions],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (packId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.packId,
                                referencedTable: $$TopicsTableReferences
                                    ._packIdTable(db),
                                referencedColumn: $$TopicsTableReferences
                                    ._packIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (questionsRefs)
                    await $_getPrefetchedData<Topic, $TopicsTable, Question>(
                      currentTable: table,
                      referencedTable: $$TopicsTableReferences
                          ._questionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TopicsTableReferences(db, table, p0).questionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.topicId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TopicsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $TopicsTable,
      Topic,
      $$TopicsTableFilterComposer,
      $$TopicsTableOrderingComposer,
      $$TopicsTableAnnotationComposer,
      $$TopicsTableCreateCompanionBuilder,
      $$TopicsTableUpdateCompanionBuilder,
      (Topic, $$TopicsTableReferences),
      Topic,
      PrefetchHooks Function({bool packId, bool questionsRefs})
    >;
typedef $$QuestionsTableCreateCompanionBuilder =
    QuestionsCompanion Function({
      Value<int> id,
      required int packId,
      required int topicId,
      required String questionUid,
      required String contentHash,
      required String qtype,
      required String stem,
      required String optionsJson,
      required String correctJson,
      Value<String> explanation,
      Value<String> reference,
      Value<String> subtopic,
      Value<int> difficulty,
      Value<String> tags,
      Value<String> mediaJson,
      Value<bool> isActive,
      Value<int?> updatedAt,
      Value<int?> deletedAt,
    });
typedef $$QuestionsTableUpdateCompanionBuilder =
    QuestionsCompanion Function({
      Value<int> id,
      Value<int> packId,
      Value<int> topicId,
      Value<String> questionUid,
      Value<String> contentHash,
      Value<String> qtype,
      Value<String> stem,
      Value<String> optionsJson,
      Value<String> correctJson,
      Value<String> explanation,
      Value<String> reference,
      Value<String> subtopic,
      Value<int> difficulty,
      Value<String> tags,
      Value<String> mediaJson,
      Value<bool> isActive,
      Value<int?> updatedAt,
      Value<int?> deletedAt,
    });

final class $$QuestionsTableReferences
    extends BaseReferences<_$QeDatabase, $QuestionsTable, Question> {
  $$QuestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PacksTable _packIdTable(_$QeDatabase db) => db.packs.createAlias(
    $_aliasNameGenerator(db.questions.packId, db.packs.id),
  );

  $$PacksTableProcessedTableManager get packId {
    final $_column = $_itemColumn<int>('pack_id')!;

    final manager = $$PacksTableTableManager(
      $_db,
      $_db.packs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TopicsTable _topicIdTable(_$QeDatabase db) => db.topics.createAlias(
    $_aliasNameGenerator(db.questions.topicId, db.topics.id),
  );

  $$TopicsTableProcessedTableManager get topicId {
    final $_column = $_itemColumn<int>('topic_id')!;

    final manager = $$TopicsTableTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_topicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewStatesTable, List<ReviewState>>
  _reviewStatesRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewStates,
    aliasName: $_aliasNameGenerator(
      db.questions.id,
      db.reviewStates.questionId,
    ),
  );

  $$ReviewStatesTableProcessedTableManager get reviewStatesRefs {
    final manager = $$ReviewStatesTableTableManager(
      $_db,
      $_db.reviewStates,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: $_aliasNameGenerator(db.questions.id, db.attachments.questionId),
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionRevisionsTable, List<QuestionRevision>>
  _questionRevisionsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.questionRevisions,
    aliasName: $_aliasNameGenerator(
      db.questions.id,
      db.questionRevisions.questionId,
    ),
  );

  $$QuestionRevisionsTableProcessedTableManager get questionRevisionsRefs {
    final manager = $$QuestionRevisionsTableTableManager(
      $_db,
      $_db.questionRevisions,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionNotesTable, List<QuestionNote>>
  _questionNotesRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.questionNotes,
    aliasName: $_aliasNameGenerator(
      db.questions.id,
      db.questionNotes.questionId,
    ),
  );

  $$QuestionNotesTableProcessedTableManager get questionNotesRefs {
    final manager = $$QuestionNotesTableTableManager(
      $_db,
      $_db.questionNotes,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CollectionItemsTable, List<CollectionItem>>
  _collectionItemsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.collectionItems,
    aliasName: $_aliasNameGenerator(
      db.questions.id,
      db.collectionItems.questionId,
    ),
  );

  $$CollectionItemsTableProcessedTableManager get collectionItemsRefs {
    final manager = $$CollectionItemsTableTableManager(
      $_db,
      $_db.collectionItems,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _collectionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestionsTableFilterComposer
    extends Composer<_$QeDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionUid => $composableBuilder(
    column: $table.questionUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qtype => $composableBuilder(
    column: $table.qtype,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctJson => $composableBuilder(
    column: $table.correctJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtopic => $composableBuilder(
    column: $table.subtopic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PacksTableFilterComposer get packId {
    final $$PacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableFilterComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TopicsTableFilterComposer get topicId {
    final $$TopicsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TopicsTableFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewStatesRefs(
    Expression<bool> Function($$ReviewStatesTableFilterComposer f) f,
  ) {
    final $$ReviewStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewStates,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewStatesTableFilterComposer(
            $db: $db,
            $table: $db.reviewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionRevisionsRefs(
    Expression<bool> Function($$QuestionRevisionsTableFilterComposer f) f,
  ) {
    final $$QuestionRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionRevisions,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.questionRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionNotesRefs(
    Expression<bool> Function($$QuestionNotesTableFilterComposer f) f,
  ) {
    final $$QuestionNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionNotes,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionNotesTableFilterComposer(
            $db: $db,
            $table: $db.questionNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> collectionItemsRefs(
    Expression<bool> Function($$CollectionItemsTableFilterComposer f) f,
  ) {
    final $$CollectionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionItems,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionItemsTableFilterComposer(
            $db: $db,
            $table: $db.collectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$QeDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionUid => $composableBuilder(
    column: $table.questionUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qtype => $composableBuilder(
    column: $table.qtype,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctJson => $composableBuilder(
    column: $table.correctJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtopic => $composableBuilder(
    column: $table.subtopic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PacksTableOrderingComposer get packId {
    final $$PacksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableOrderingComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TopicsTableOrderingComposer get topicId {
    final $$TopicsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TopicsTableOrderingComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$QeDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionUid => $composableBuilder(
    column: $table.questionUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qtype =>
      $composableBuilder(column: $table.qtype, builder: (column) => column);

  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctJson => $composableBuilder(
    column: $table.correctJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get subtopic =>
      $composableBuilder(column: $table.subtopic, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PacksTableAnnotationComposer get packId {
    final $$PacksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableAnnotationComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TopicsTableAnnotationComposer get topicId {
    final $$TopicsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TopicsTableAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewStatesRefs<T extends Object>(
    Expression<T> Function($$ReviewStatesTableAnnotationComposer a) f,
  ) {
    final $$ReviewStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewStates,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionRevisionsRefs<T extends Object>(
    Expression<T> Function($$QuestionRevisionsTableAnnotationComposer a) f,
  ) {
    final $$QuestionRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.questionRevisions,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.questionRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> questionNotesRefs<T extends Object>(
    Expression<T> Function($$QuestionNotesTableAnnotationComposer a) f,
  ) {
    final $$QuestionNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionNotes,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.questionNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> collectionItemsRefs<T extends Object>(
    Expression<T> Function($$CollectionItemsTableAnnotationComposer a) f,
  ) {
    final $$CollectionItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionItems,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.collectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $QuestionsTable,
          Question,
          $$QuestionsTableFilterComposer,
          $$QuestionsTableOrderingComposer,
          $$QuestionsTableAnnotationComposer,
          $$QuestionsTableCreateCompanionBuilder,
          $$QuestionsTableUpdateCompanionBuilder,
          (Question, $$QuestionsTableReferences),
          Question,
          PrefetchHooks Function({
            bool packId,
            bool topicId,
            bool reviewStatesRefs,
            bool attachmentsRefs,
            bool questionRevisionsRefs,
            bool questionNotesRefs,
            bool collectionItemsRefs,
          })
        > {
  $$QuestionsTableTableManager(_$QeDatabase db, $QuestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> packId = const Value.absent(),
                Value<int> topicId = const Value.absent(),
                Value<String> questionUid = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> qtype = const Value.absent(),
                Value<String> stem = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<String> correctJson = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String> subtopic = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int?> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
              }) => QuestionsCompanion(
                id: id,
                packId: packId,
                topicId: topicId,
                questionUid: questionUid,
                contentHash: contentHash,
                qtype: qtype,
                stem: stem,
                optionsJson: optionsJson,
                correctJson: correctJson,
                explanation: explanation,
                reference: reference,
                subtopic: subtopic,
                difficulty: difficulty,
                tags: tags,
                mediaJson: mediaJson,
                isActive: isActive,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int packId,
                required int topicId,
                required String questionUid,
                required String contentHash,
                required String qtype,
                required String stem,
                required String optionsJson,
                required String correctJson,
                Value<String> explanation = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String> subtopic = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int?> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
              }) => QuestionsCompanion.insert(
                id: id,
                packId: packId,
                topicId: topicId,
                questionUid: questionUid,
                contentHash: contentHash,
                qtype: qtype,
                stem: stem,
                optionsJson: optionsJson,
                correctJson: correctJson,
                explanation: explanation,
                reference: reference,
                subtopic: subtopic,
                difficulty: difficulty,
                tags: tags,
                mediaJson: mediaJson,
                isActive: isActive,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                packId = false,
                topicId = false,
                reviewStatesRefs = false,
                attachmentsRefs = false,
                questionRevisionsRefs = false,
                questionNotesRefs = false,
                collectionItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (reviewStatesRefs) db.reviewStates,
                    if (attachmentsRefs) db.attachments,
                    if (questionRevisionsRefs) db.questionRevisions,
                    if (questionNotesRefs) db.questionNotes,
                    if (collectionItemsRefs) db.collectionItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (packId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.packId,
                                    referencedTable: $$QuestionsTableReferences
                                        ._packIdTable(db),
                                    referencedColumn: $$QuestionsTableReferences
                                        ._packIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (topicId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.topicId,
                                    referencedTable: $$QuestionsTableReferences
                                        ._topicIdTable(db),
                                    referencedColumn: $$QuestionsTableReferences
                                        ._topicIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (reviewStatesRefs)
                        await $_getPrefetchedData<
                          Question,
                          $QuestionsTable,
                          ReviewState
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._reviewStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewStatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.questionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedData<
                          Question,
                          $QuestionsTable,
                          Attachment
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.questionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (questionRevisionsRefs)
                        await $_getPrefetchedData<
                          Question,
                          $QuestionsTable,
                          QuestionRevision
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._questionRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).questionRevisionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.questionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (questionNotesRefs)
                        await $_getPrefetchedData<
                          Question,
                          $QuestionsTable,
                          QuestionNote
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._questionNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).questionNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.questionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (collectionItemsRefs)
                        await $_getPrefetchedData<
                          Question,
                          $QuestionsTable,
                          CollectionItem
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsTableReferences
                              ._collectionItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsTableReferences(
                                db,
                                table,
                                p0,
                              ).collectionItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.questionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $QuestionsTable,
      Question,
      $$QuestionsTableFilterComposer,
      $$QuestionsTableOrderingComposer,
      $$QuestionsTableAnnotationComposer,
      $$QuestionsTableCreateCompanionBuilder,
      $$QuestionsTableUpdateCompanionBuilder,
      (Question, $$QuestionsTableReferences),
      Question,
      PrefetchHooks Function({
        bool packId,
        bool topicId,
        bool reviewStatesRefs,
        bool attachmentsRefs,
        bool questionRevisionsRefs,
        bool questionNotesRefs,
        bool collectionItemsRefs,
      })
    >;
typedef $$ReviewStatesTableCreateCompanionBuilder =
    ReviewStatesCompanion Function({
      Value<int> questionId,
      required String srsState,
      Value<int> learningStep,
      Value<double> ease,
      Value<int> intervalDays,
      Value<int?> dueAt,
      Value<int> repetitions,
      Value<int> lapses,
      Value<int> consecutiveCorrect,
      Value<bool> isWeak,
      Value<int?> weakSetAt,
      Value<bool> isSuspended,
      Value<int?> lastReviewedAt,
      Value<int?> firstLearnedAt,
    });
typedef $$ReviewStatesTableUpdateCompanionBuilder =
    ReviewStatesCompanion Function({
      Value<int> questionId,
      Value<String> srsState,
      Value<int> learningStep,
      Value<double> ease,
      Value<int> intervalDays,
      Value<int?> dueAt,
      Value<int> repetitions,
      Value<int> lapses,
      Value<int> consecutiveCorrect,
      Value<bool> isWeak,
      Value<int?> weakSetAt,
      Value<bool> isSuspended,
      Value<int?> lastReviewedAt,
      Value<int?> firstLearnedAt,
    });

final class $$ReviewStatesTableReferences
    extends BaseReferences<_$QeDatabase, $ReviewStatesTable, ReviewState> {
  $$ReviewStatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuestionsTable _questionIdTable(_$QeDatabase db) =>
      db.questions.createAlias(
        $_aliasNameGenerator(db.reviewStates.questionId, db.questions.id),
      );

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewStatesTableFilterComposer
    extends Composer<_$QeDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get srsState => $composableBuilder(
    column: $table.srsState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWeak => $composableBuilder(
    column: $table.isWeak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weakSetAt => $composableBuilder(
    column: $table.weakSetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewStatesTableOrderingComposer
    extends Composer<_$QeDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get srsState => $composableBuilder(
    column: $table.srsState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ease => $composableBuilder(
    column: $table.ease,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWeak => $composableBuilder(
    column: $table.isWeak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weakSetAt => $composableBuilder(
    column: $table.weakSetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewStatesTableAnnotationComposer
    extends Composer<_$QeDatabase, $ReviewStatesTable> {
  $$ReviewStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get srsState =>
      $composableBuilder(column: $table.srsState, builder: (column) => column);

  GeneratedColumn<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ease =>
      $composableBuilder(column: $table.ease, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get consecutiveCorrect => $composableBuilder(
    column: $table.consecutiveCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isWeak =>
      $composableBuilder(column: $table.isWeak, builder: (column) => column);

  GeneratedColumn<int> get weakSetAt =>
      $composableBuilder(column: $table.weakSetAt, builder: (column) => column);

  GeneratedColumn<bool> get isSuspended => $composableBuilder(
    column: $table.isSuspended,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstLearnedAt => $composableBuilder(
    column: $table.firstLearnedAt,
    builder: (column) => column,
  );

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewStatesTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $ReviewStatesTable,
          ReviewState,
          $$ReviewStatesTableFilterComposer,
          $$ReviewStatesTableOrderingComposer,
          $$ReviewStatesTableAnnotationComposer,
          $$ReviewStatesTableCreateCompanionBuilder,
          $$ReviewStatesTableUpdateCompanionBuilder,
          (ReviewState, $$ReviewStatesTableReferences),
          ReviewState,
          PrefetchHooks Function({bool questionId})
        > {
  $$ReviewStatesTableTableManager(_$QeDatabase db, $ReviewStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> questionId = const Value.absent(),
                Value<String> srsState = const Value.absent(),
                Value<int> learningStep = const Value.absent(),
                Value<double> ease = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> consecutiveCorrect = const Value.absent(),
                Value<bool> isWeak = const Value.absent(),
                Value<int?> weakSetAt = const Value.absent(),
                Value<bool> isSuspended = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<int?> firstLearnedAt = const Value.absent(),
              }) => ReviewStatesCompanion(
                questionId: questionId,
                srsState: srsState,
                learningStep: learningStep,
                ease: ease,
                intervalDays: intervalDays,
                dueAt: dueAt,
                repetitions: repetitions,
                lapses: lapses,
                consecutiveCorrect: consecutiveCorrect,
                isWeak: isWeak,
                weakSetAt: weakSetAt,
                isSuspended: isSuspended,
                lastReviewedAt: lastReviewedAt,
                firstLearnedAt: firstLearnedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> questionId = const Value.absent(),
                required String srsState,
                Value<int> learningStep = const Value.absent(),
                Value<double> ease = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int?> dueAt = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> consecutiveCorrect = const Value.absent(),
                Value<bool> isWeak = const Value.absent(),
                Value<int?> weakSetAt = const Value.absent(),
                Value<bool> isSuspended = const Value.absent(),
                Value<int?> lastReviewedAt = const Value.absent(),
                Value<int?> firstLearnedAt = const Value.absent(),
              }) => ReviewStatesCompanion.insert(
                questionId: questionId,
                srsState: srsState,
                learningStep: learningStep,
                ease: ease,
                intervalDays: intervalDays,
                dueAt: dueAt,
                repetitions: repetitions,
                lapses: lapses,
                consecutiveCorrect: consecutiveCorrect,
                isWeak: isWeak,
                weakSetAt: weakSetAt,
                isSuspended: isSuspended,
                lastReviewedAt: lastReviewedAt,
                firstLearnedAt: firstLearnedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReviewStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.questionId,
                                referencedTable: $$ReviewStatesTableReferences
                                    ._questionIdTable(db),
                                referencedColumn: $$ReviewStatesTableReferences
                                    ._questionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReviewStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $ReviewStatesTable,
      ReviewState,
      $$ReviewStatesTableFilterComposer,
      $$ReviewStatesTableOrderingComposer,
      $$ReviewStatesTableAnnotationComposer,
      $$ReviewStatesTableCreateCompanionBuilder,
      $$ReviewStatesTableUpdateCompanionBuilder,
      (ReviewState, $$ReviewStatesTableReferences),
      ReviewState,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      required int startedAt,
      Value<int?> endedAt,
      required String mode,
      Value<int?> packId,
      Value<int?> topicId,
      Value<int> plannedCount,
      Value<int> answeredCount,
      Value<int> correctCount,
      Value<int> xpEarned,
      required String state,
      required String queueJson,
      Value<bool> singleRun,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      Value<int> startedAt,
      Value<int?> endedAt,
      Value<String> mode,
      Value<int?> packId,
      Value<int?> topicId,
      Value<int> plannedCount,
      Value<int> answeredCount,
      Value<int> correctCount,
      Value<int> xpEarned,
      Value<String> state,
      Value<String> queueJson,
      Value<bool> singleRun,
    });

class $$SessionsTableFilterComposer
    extends Composer<_$QeDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedCount => $composableBuilder(
    column: $table.plannedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queueJson => $composableBuilder(
    column: $table.queueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get singleRun => $composableBuilder(
    column: $table.singleRun,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$QeDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedCount => $composableBuilder(
    column: $table.plannedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queueJson => $composableBuilder(
    column: $table.queueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get singleRun => $composableBuilder(
    column: $table.singleRun,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$QeDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get packId =>
      $composableBuilder(column: $table.packId, builder: (column) => column);

  GeneratedColumn<int> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<int> get plannedCount => $composableBuilder(
    column: $table.plannedCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answeredCount => $composableBuilder(
    column: $table.answeredCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get xpEarned =>
      $composableBuilder(column: $table.xpEarned, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get queueJson =>
      $composableBuilder(column: $table.queueJson, builder: (column) => column);

  GeneratedColumn<bool> get singleRun =>
      $composableBuilder(column: $table.singleRun, builder: (column) => column);
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, BaseReferences<_$QeDatabase, $SessionsTable, Session>),
          Session,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$QeDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int?> packId = const Value.absent(),
                Value<int?> topicId = const Value.absent(),
                Value<int> plannedCount = const Value.absent(),
                Value<int> answeredCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> queueJson = const Value.absent(),
                Value<bool> singleRun = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                packId: packId,
                topicId: topicId,
                plannedCount: plannedCount,
                answeredCount: answeredCount,
                correctCount: correctCount,
                xpEarned: xpEarned,
                state: state,
                queueJson: queueJson,
                singleRun: singleRun,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                required String mode,
                Value<int?> packId = const Value.absent(),
                Value<int?> topicId = const Value.absent(),
                Value<int> plannedCount = const Value.absent(),
                Value<int> answeredCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                required String state,
                required String queueJson,
                Value<bool> singleRun = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                mode: mode,
                packId: packId,
                topicId: topicId,
                plannedCount: plannedCount,
                answeredCount: answeredCount,
                correctCount: correctCount,
                xpEarned: xpEarned,
                state: state,
                queueJson: queueJson,
                singleRun: singleRun,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, BaseReferences<_$QeDatabase, $SessionsTable, Session>),
      Session,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogTableCreateCompanionBuilder =
    ReviewLogCompanion Function({
      Value<int> id,
      required int questionId,
      required int sessionId,
      required int reviewedAt,
      required bool wasCorrect,
      required String grade,
      required int responseMs,
      Value<String?> stateBefore,
      Value<String?> stateAfter,
      Value<int?> intervalBefore,
      Value<int?> intervalAfter,
      Value<double?> easeBefore,
      Value<double?> easeAfter,
      required bool wasNew,
      required String reviewKind,
    });
typedef $$ReviewLogTableUpdateCompanionBuilder =
    ReviewLogCompanion Function({
      Value<int> id,
      Value<int> questionId,
      Value<int> sessionId,
      Value<int> reviewedAt,
      Value<bool> wasCorrect,
      Value<String> grade,
      Value<int> responseMs,
      Value<String?> stateBefore,
      Value<String?> stateAfter,
      Value<int?> intervalBefore,
      Value<int?> intervalAfter,
      Value<double?> easeBefore,
      Value<double?> easeAfter,
      Value<bool> wasNew,
      Value<String> reviewKind,
    });

class $$ReviewLogTableFilterComposer
    extends Composer<_$QeDatabase, $ReviewLogTable> {
  $$ReviewLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasCorrect => $composableBuilder(
    column: $table.wasCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalBefore => $composableBuilder(
    column: $table.intervalBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalAfter => $composableBuilder(
    column: $table.intervalAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeBefore => $composableBuilder(
    column: $table.easeBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeAfter => $composableBuilder(
    column: $table.easeAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wasNew => $composableBuilder(
    column: $table.wasNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewKind => $composableBuilder(
    column: $table.reviewKind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogTableOrderingComposer
    extends Composer<_$QeDatabase, $ReviewLogTable> {
  $$ReviewLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasCorrect => $composableBuilder(
    column: $table.wasCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalBefore => $composableBuilder(
    column: $table.intervalBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalAfter => $composableBuilder(
    column: $table.intervalAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeBefore => $composableBuilder(
    column: $table.easeBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeAfter => $composableBuilder(
    column: $table.easeAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasNew => $composableBuilder(
    column: $table.wasNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewKind => $composableBuilder(
    column: $table.reviewKind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogTableAnnotationComposer
    extends Composer<_$QeDatabase, $ReviewLogTable> {
  $$ReviewLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasCorrect => $composableBuilder(
    column: $table.wasCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateAfter => $composableBuilder(
    column: $table.stateAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalBefore => $composableBuilder(
    column: $table.intervalBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalAfter => $composableBuilder(
    column: $table.intervalAfter,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeBefore => $composableBuilder(
    column: $table.easeBefore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeAfter =>
      $composableBuilder(column: $table.easeAfter, builder: (column) => column);

  GeneratedColumn<bool> get wasNew =>
      $composableBuilder(column: $table.wasNew, builder: (column) => column);

  GeneratedColumn<String> get reviewKind => $composableBuilder(
    column: $table.reviewKind,
    builder: (column) => column,
  );
}

class $$ReviewLogTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $ReviewLogTable,
          ReviewLogEntry,
          $$ReviewLogTableFilterComposer,
          $$ReviewLogTableOrderingComposer,
          $$ReviewLogTableAnnotationComposer,
          $$ReviewLogTableCreateCompanionBuilder,
          $$ReviewLogTableUpdateCompanionBuilder,
          (
            ReviewLogEntry,
            BaseReferences<_$QeDatabase, $ReviewLogTable, ReviewLogEntry>,
          ),
          ReviewLogEntry,
          PrefetchHooks Function()
        > {
  $$ReviewLogTableTableManager(_$QeDatabase db, $ReviewLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> reviewedAt = const Value.absent(),
                Value<bool> wasCorrect = const Value.absent(),
                Value<String> grade = const Value.absent(),
                Value<int> responseMs = const Value.absent(),
                Value<String?> stateBefore = const Value.absent(),
                Value<String?> stateAfter = const Value.absent(),
                Value<int?> intervalBefore = const Value.absent(),
                Value<int?> intervalAfter = const Value.absent(),
                Value<double?> easeBefore = const Value.absent(),
                Value<double?> easeAfter = const Value.absent(),
                Value<bool> wasNew = const Value.absent(),
                Value<String> reviewKind = const Value.absent(),
              }) => ReviewLogCompanion(
                id: id,
                questionId: questionId,
                sessionId: sessionId,
                reviewedAt: reviewedAt,
                wasCorrect: wasCorrect,
                grade: grade,
                responseMs: responseMs,
                stateBefore: stateBefore,
                stateAfter: stateAfter,
                intervalBefore: intervalBefore,
                intervalAfter: intervalAfter,
                easeBefore: easeBefore,
                easeAfter: easeAfter,
                wasNew: wasNew,
                reviewKind: reviewKind,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int questionId,
                required int sessionId,
                required int reviewedAt,
                required bool wasCorrect,
                required String grade,
                required int responseMs,
                Value<String?> stateBefore = const Value.absent(),
                Value<String?> stateAfter = const Value.absent(),
                Value<int?> intervalBefore = const Value.absent(),
                Value<int?> intervalAfter = const Value.absent(),
                Value<double?> easeBefore = const Value.absent(),
                Value<double?> easeAfter = const Value.absent(),
                required bool wasNew,
                required String reviewKind,
              }) => ReviewLogCompanion.insert(
                id: id,
                questionId: questionId,
                sessionId: sessionId,
                reviewedAt: reviewedAt,
                wasCorrect: wasCorrect,
                grade: grade,
                responseMs: responseMs,
                stateBefore: stateBefore,
                stateAfter: stateAfter,
                intervalBefore: intervalBefore,
                intervalAfter: intervalAfter,
                easeBefore: easeBefore,
                easeAfter: easeAfter,
                wasNew: wasNew,
                reviewKind: reviewKind,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $ReviewLogTable,
      ReviewLogEntry,
      $$ReviewLogTableFilterComposer,
      $$ReviewLogTableOrderingComposer,
      $$ReviewLogTableAnnotationComposer,
      $$ReviewLogTableCreateCompanionBuilder,
      $$ReviewLogTableUpdateCompanionBuilder,
      (
        ReviewLogEntry,
        BaseReferences<_$QeDatabase, $ReviewLogTable, ReviewLogEntry>,
      ),
      ReviewLogEntry,
      PrefetchHooks Function()
    >;
typedef $$DailyStatsTableCreateCompanionBuilder =
    DailyStatsCompanion Function({
      required String dateKey,
      Value<int> reviewsDone,
      Value<int> correctDone,
      Value<int> newSeen,
      Value<int> timeMs,
      Value<int> xpEarned,
      Value<bool> goalMet,
      Value<int?> goalValue,
      Value<int?> streakAfter,
      Value<bool> freezeConsumed,
      Value<int> rowid,
    });
typedef $$DailyStatsTableUpdateCompanionBuilder =
    DailyStatsCompanion Function({
      Value<String> dateKey,
      Value<int> reviewsDone,
      Value<int> correctDone,
      Value<int> newSeen,
      Value<int> timeMs,
      Value<int> xpEarned,
      Value<bool> goalMet,
      Value<int?> goalValue,
      Value<int?> streakAfter,
      Value<bool> freezeConsumed,
      Value<int> rowid,
    });

class $$DailyStatsTableFilterComposer
    extends Composer<_$QeDatabase, $DailyStatsTable> {
  $$DailyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewsDone => $composableBuilder(
    column: $table.reviewsDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctDone => $composableBuilder(
    column: $table.correctDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newSeen => $composableBuilder(
    column: $table.newSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeMs => $composableBuilder(
    column: $table.timeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get goalMet => $composableBuilder(
    column: $table.goalMet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalValue => $composableBuilder(
    column: $table.goalValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakAfter => $composableBuilder(
    column: $table.streakAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get freezeConsumed => $composableBuilder(
    column: $table.freezeConsumed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStatsTableOrderingComposer
    extends Composer<_$QeDatabase, $DailyStatsTable> {
  $$DailyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewsDone => $composableBuilder(
    column: $table.reviewsDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctDone => $composableBuilder(
    column: $table.correctDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newSeen => $composableBuilder(
    column: $table.newSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMs => $composableBuilder(
    column: $table.timeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpEarned => $composableBuilder(
    column: $table.xpEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get goalMet => $composableBuilder(
    column: $table.goalMet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalValue => $composableBuilder(
    column: $table.goalValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakAfter => $composableBuilder(
    column: $table.streakAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get freezeConsumed => $composableBuilder(
    column: $table.freezeConsumed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStatsTableAnnotationComposer
    extends Composer<_$QeDatabase, $DailyStatsTable> {
  $$DailyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get reviewsDone => $composableBuilder(
    column: $table.reviewsDone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctDone => $composableBuilder(
    column: $table.correctDone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newSeen =>
      $composableBuilder(column: $table.newSeen, builder: (column) => column);

  GeneratedColumn<int> get timeMs =>
      $composableBuilder(column: $table.timeMs, builder: (column) => column);

  GeneratedColumn<int> get xpEarned =>
      $composableBuilder(column: $table.xpEarned, builder: (column) => column);

  GeneratedColumn<bool> get goalMet =>
      $composableBuilder(column: $table.goalMet, builder: (column) => column);

  GeneratedColumn<int> get goalValue =>
      $composableBuilder(column: $table.goalValue, builder: (column) => column);

  GeneratedColumn<int> get streakAfter => $composableBuilder(
    column: $table.streakAfter,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get freezeConsumed => $composableBuilder(
    column: $table.freezeConsumed,
    builder: (column) => column,
  );
}

class $$DailyStatsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $DailyStatsTable,
          DailyStat,
          $$DailyStatsTableFilterComposer,
          $$DailyStatsTableOrderingComposer,
          $$DailyStatsTableAnnotationComposer,
          $$DailyStatsTableCreateCompanionBuilder,
          $$DailyStatsTableUpdateCompanionBuilder,
          (
            DailyStat,
            BaseReferences<_$QeDatabase, $DailyStatsTable, DailyStat>,
          ),
          DailyStat,
          PrefetchHooks Function()
        > {
  $$DailyStatsTableTableManager(_$QeDatabase db, $DailyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<int> reviewsDone = const Value.absent(),
                Value<int> correctDone = const Value.absent(),
                Value<int> newSeen = const Value.absent(),
                Value<int> timeMs = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                Value<bool> goalMet = const Value.absent(),
                Value<int?> goalValue = const Value.absent(),
                Value<int?> streakAfter = const Value.absent(),
                Value<bool> freezeConsumed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion(
                dateKey: dateKey,
                reviewsDone: reviewsDone,
                correctDone: correctDone,
                newSeen: newSeen,
                timeMs: timeMs,
                xpEarned: xpEarned,
                goalMet: goalMet,
                goalValue: goalValue,
                streakAfter: streakAfter,
                freezeConsumed: freezeConsumed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                Value<int> reviewsDone = const Value.absent(),
                Value<int> correctDone = const Value.absent(),
                Value<int> newSeen = const Value.absent(),
                Value<int> timeMs = const Value.absent(),
                Value<int> xpEarned = const Value.absent(),
                Value<bool> goalMet = const Value.absent(),
                Value<int?> goalValue = const Value.absent(),
                Value<int?> streakAfter = const Value.absent(),
                Value<bool> freezeConsumed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion.insert(
                dateKey: dateKey,
                reviewsDone: reviewsDone,
                correctDone: correctDone,
                newSeen: newSeen,
                timeMs: timeMs,
                xpEarned: xpEarned,
                goalMet: goalMet,
                goalValue: goalValue,
                streakAfter: streakAfter,
                freezeConsumed: freezeConsumed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $DailyStatsTable,
      DailyStat,
      $$DailyStatsTableFilterComposer,
      $$DailyStatsTableOrderingComposer,
      $$DailyStatsTableAnnotationComposer,
      $$DailyStatsTableCreateCompanionBuilder,
      $$DailyStatsTableUpdateCompanionBuilder,
      (DailyStat, BaseReferences<_$QeDatabase, $DailyStatsTable, DailyStat>),
      DailyStat,
      PrefetchHooks Function()
    >;
typedef $$AchievementsTableCreateCompanionBuilder =
    AchievementsCompanion Function({
      required String code,
      Value<int?> unlockedAt,
      Value<int> progress,
      Value<bool> seen,
      Value<int> rowid,
    });
typedef $$AchievementsTableUpdateCompanionBuilder =
    AchievementsCompanion Function({
      Value<String> code,
      Value<int?> unlockedAt,
      Value<int> progress,
      Value<bool> seen,
      Value<int> rowid,
    });

class $$AchievementsTableFilterComposer
    extends Composer<_$QeDatabase, $AchievementsTable> {
  $$AchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AchievementsTableOrderingComposer
    extends Composer<_$QeDatabase, $AchievementsTable> {
  $$AchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AchievementsTableAnnotationComposer
    extends Composer<_$QeDatabase, $AchievementsTable> {
  $$AchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);
}

class $$AchievementsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $AchievementsTable,
          Achievement,
          $$AchievementsTableFilterComposer,
          $$AchievementsTableOrderingComposer,
          $$AchievementsTableAnnotationComposer,
          $$AchievementsTableCreateCompanionBuilder,
          $$AchievementsTableUpdateCompanionBuilder,
          (
            Achievement,
            BaseReferences<_$QeDatabase, $AchievementsTable, Achievement>,
          ),
          Achievement,
          PrefetchHooks Function()
        > {
  $$AchievementsTableTableManager(_$QeDatabase db, $AchievementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchievementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchievementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int?> unlockedAt = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion(
                code: code,
                unlockedAt: unlockedAt,
                progress: progress,
                seen: seen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                Value<int?> unlockedAt = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchievementsCompanion.insert(
                code: code,
                unlockedAt: unlockedAt,
                progress: progress,
                seen: seen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $AchievementsTable,
      Achievement,
      $$AchievementsTableFilterComposer,
      $$AchievementsTableOrderingComposer,
      $$AchievementsTableAnnotationComposer,
      $$AchievementsTableCreateCompanionBuilder,
      $$AchievementsTableUpdateCompanionBuilder,
      (
        Achievement,
        BaseReferences<_$QeDatabase, $AchievementsTable, Achievement>,
      ),
      Achievement,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$QeDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$QeDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$QeDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $AppMetaTable,
          AppMetaEntry,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaEntry,
            BaseReferences<_$QeDatabase, $AppMetaTable, AppMetaEntry>,
          ),
          AppMetaEntry,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$QeDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) =>
                  AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $AppMetaTable,
      AppMetaEntry,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaEntry, BaseReferences<_$QeDatabase, $AppMetaTable, AppMetaEntry>),
      AppMetaEntry,
      PrefetchHooks Function()
    >;
typedef $$ImportBatchesTableCreateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<int> id,
      required String sourceType,
      required String sourceName,
      required String packUid,
      required String state,
      required int createdAt,
      Value<int> committedChunks,
      Value<String?> totalsJson,
      Value<String?> errorSummary,
    });
typedef $$ImportBatchesTableUpdateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<int> id,
      Value<String> sourceType,
      Value<String> sourceName,
      Value<String> packUid,
      Value<String> state,
      Value<int> createdAt,
      Value<int> committedChunks,
      Value<String?> totalsJson,
      Value<String?> errorSummary,
    });

final class $$ImportBatchesTableReferences
    extends BaseReferences<_$QeDatabase, $ImportBatchesTable, ImportBatch> {
  $$ImportBatchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$StagedQuestionsTable, List<StagedQuestion>>
  _stagedQuestionsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.stagedQuestions,
    aliasName: $_aliasNameGenerator(
      db.importBatches.id,
      db.stagedQuestions.batchId,
    ),
  );

  $$StagedQuestionsTableProcessedTableManager get stagedQuestionsRefs {
    final manager = $$StagedQuestionsTableTableManager(
      $_db,
      $_db.stagedQuestions,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _stagedQuestionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ImportBatchesTableFilterComposer
    extends Composer<_$QeDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packUid => $composableBuilder(
    column: $table.packUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get committedChunks => $composableBuilder(
    column: $table.committedChunks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stagedQuestionsRefs(
    Expression<bool> Function($$StagedQuestionsTableFilterComposer f) f,
  ) {
    final $$StagedQuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stagedQuestions,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StagedQuestionsTableFilterComposer(
            $db: $db,
            $table: $db.stagedQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ImportBatchesTableOrderingComposer
    extends Composer<_$QeDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packUid => $composableBuilder(
    column: $table.packUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get committedChunks => $composableBuilder(
    column: $table.committedChunks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportBatchesTableAnnotationComposer
    extends Composer<_$QeDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packUid =>
      $composableBuilder(column: $table.packUid, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get committedChunks => $composableBuilder(
    column: $table.committedChunks,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totalsJson => $composableBuilder(
    column: $table.totalsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorSummary => $composableBuilder(
    column: $table.errorSummary,
    builder: (column) => column,
  );

  Expression<T> stagedQuestionsRefs<T extends Object>(
    Expression<T> Function($$StagedQuestionsTableAnnotationComposer a) f,
  ) {
    final $$StagedQuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stagedQuestions,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StagedQuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.stagedQuestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ImportBatchesTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $ImportBatchesTable,
          ImportBatch,
          $$ImportBatchesTableFilterComposer,
          $$ImportBatchesTableOrderingComposer,
          $$ImportBatchesTableAnnotationComposer,
          $$ImportBatchesTableCreateCompanionBuilder,
          $$ImportBatchesTableUpdateCompanionBuilder,
          (ImportBatch, $$ImportBatchesTableReferences),
          ImportBatch,
          PrefetchHooks Function({bool stagedQuestionsRefs})
        > {
  $$ImportBatchesTableTableManager(_$QeDatabase db, $ImportBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> packUid = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> committedChunks = const Value.absent(),
                Value<String?> totalsJson = const Value.absent(),
                Value<String?> errorSummary = const Value.absent(),
              }) => ImportBatchesCompanion(
                id: id,
                sourceType: sourceType,
                sourceName: sourceName,
                packUid: packUid,
                state: state,
                createdAt: createdAt,
                committedChunks: committedChunks,
                totalsJson: totalsJson,
                errorSummary: errorSummary,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceType,
                required String sourceName,
                required String packUid,
                required String state,
                required int createdAt,
                Value<int> committedChunks = const Value.absent(),
                Value<String?> totalsJson = const Value.absent(),
                Value<String?> errorSummary = const Value.absent(),
              }) => ImportBatchesCompanion.insert(
                id: id,
                sourceType: sourceType,
                sourceName: sourceName,
                packUid: packUid,
                state: state,
                createdAt: createdAt,
                committedChunks: committedChunks,
                totalsJson: totalsJson,
                errorSummary: errorSummary,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ImportBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({stagedQuestionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (stagedQuestionsRefs) db.stagedQuestions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (stagedQuestionsRefs)
                    await $_getPrefetchedData<
                      ImportBatch,
                      $ImportBatchesTable,
                      StagedQuestion
                    >(
                      currentTable: table,
                      referencedTable: $$ImportBatchesTableReferences
                          ._stagedQuestionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ImportBatchesTableReferences(
                            db,
                            table,
                            p0,
                          ).stagedQuestionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.batchId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ImportBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $ImportBatchesTable,
      ImportBatch,
      $$ImportBatchesTableFilterComposer,
      $$ImportBatchesTableOrderingComposer,
      $$ImportBatchesTableAnnotationComposer,
      $$ImportBatchesTableCreateCompanionBuilder,
      $$ImportBatchesTableUpdateCompanionBuilder,
      (ImportBatch, $$ImportBatchesTableReferences),
      ImportBatch,
      PrefetchHooks Function({bool stagedQuestionsRefs})
    >;
typedef $$StagedQuestionsTableCreateCompanionBuilder =
    StagedQuestionsCompanion Function({
      Value<int> id,
      required int batchId,
      required int rowNo,
      required String canonicalJson,
      required String contentHash,
      required String validationJson,
      required String action,
    });
typedef $$StagedQuestionsTableUpdateCompanionBuilder =
    StagedQuestionsCompanion Function({
      Value<int> id,
      Value<int> batchId,
      Value<int> rowNo,
      Value<String> canonicalJson,
      Value<String> contentHash,
      Value<String> validationJson,
      Value<String> action,
    });

final class $$StagedQuestionsTableReferences
    extends
        BaseReferences<_$QeDatabase, $StagedQuestionsTable, StagedQuestion> {
  $$StagedQuestionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ImportBatchesTable _batchIdTable(_$QeDatabase db) =>
      db.importBatches.createAlias(
        $_aliasNameGenerator(db.stagedQuestions.batchId, db.importBatches.id),
      );

  $$ImportBatchesTableProcessedTableManager get batchId {
    final $_column = $_itemColumn<int>('batch_id')!;

    final manager = $$ImportBatchesTableTableManager(
      $_db,
      $_db.importBatches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StagedQuestionsTableFilterComposer
    extends Composer<_$QeDatabase, $StagedQuestionsTable> {
  $$StagedQuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowNo => $composableBuilder(
    column: $table.rowNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalJson => $composableBuilder(
    column: $table.canonicalJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get validationJson => $composableBuilder(
    column: $table.validationJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  $$ImportBatchesTableFilterComposer get batchId {
    final $$ImportBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchesTableFilterComposer(
            $db: $db,
            $table: $db.importBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagedQuestionsTableOrderingComposer
    extends Composer<_$QeDatabase, $StagedQuestionsTable> {
  $$StagedQuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowNo => $composableBuilder(
    column: $table.rowNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalJson => $composableBuilder(
    column: $table.canonicalJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validationJson => $composableBuilder(
    column: $table.validationJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  $$ImportBatchesTableOrderingComposer get batchId {
    final $$ImportBatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchesTableOrderingComposer(
            $db: $db,
            $table: $db.importBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagedQuestionsTableAnnotationComposer
    extends Composer<_$QeDatabase, $StagedQuestionsTable> {
  $$StagedQuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rowNo =>
      $composableBuilder(column: $table.rowNo, builder: (column) => column);

  GeneratedColumn<String> get canonicalJson => $composableBuilder(
    column: $table.canonicalJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get validationJson => $composableBuilder(
    column: $table.validationJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  $$ImportBatchesTableAnnotationComposer get batchId {
    final $$ImportBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.importBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.importBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagedQuestionsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $StagedQuestionsTable,
          StagedQuestion,
          $$StagedQuestionsTableFilterComposer,
          $$StagedQuestionsTableOrderingComposer,
          $$StagedQuestionsTableAnnotationComposer,
          $$StagedQuestionsTableCreateCompanionBuilder,
          $$StagedQuestionsTableUpdateCompanionBuilder,
          (StagedQuestion, $$StagedQuestionsTableReferences),
          StagedQuestion,
          PrefetchHooks Function({bool batchId})
        > {
  $$StagedQuestionsTableTableManager(
    _$QeDatabase db,
    $StagedQuestionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StagedQuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StagedQuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StagedQuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> batchId = const Value.absent(),
                Value<int> rowNo = const Value.absent(),
                Value<String> canonicalJson = const Value.absent(),
                Value<String> contentHash = const Value.absent(),
                Value<String> validationJson = const Value.absent(),
                Value<String> action = const Value.absent(),
              }) => StagedQuestionsCompanion(
                id: id,
                batchId: batchId,
                rowNo: rowNo,
                canonicalJson: canonicalJson,
                contentHash: contentHash,
                validationJson: validationJson,
                action: action,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int batchId,
                required int rowNo,
                required String canonicalJson,
                required String contentHash,
                required String validationJson,
                required String action,
              }) => StagedQuestionsCompanion.insert(
                id: id,
                batchId: batchId,
                rowNo: rowNo,
                canonicalJson: canonicalJson,
                contentHash: contentHash,
                validationJson: validationJson,
                action: action,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StagedQuestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({batchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (batchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.batchId,
                                referencedTable:
                                    $$StagedQuestionsTableReferences
                                        ._batchIdTable(db),
                                referencedColumn:
                                    $$StagedQuestionsTableReferences
                                        ._batchIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StagedQuestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $StagedQuestionsTable,
      StagedQuestion,
      $$StagedQuestionsTableFilterComposer,
      $$StagedQuestionsTableOrderingComposer,
      $$StagedQuestionsTableAnnotationComposer,
      $$StagedQuestionsTableCreateCompanionBuilder,
      $$StagedQuestionsTableUpdateCompanionBuilder,
      (StagedQuestion, $$StagedQuestionsTableReferences),
      StagedQuestion,
      PrefetchHooks Function({bool batchId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      required int questionId,
      required String kind,
      required String path,
      required String hash,
      required int bytes,
      Value<String> place,
      Value<int?> width,
      Value<int?> height,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<int> id,
      Value<int> questionId,
      Value<String> kind,
      Value<String> path,
      Value<String> hash,
      Value<int> bytes,
      Value<String> place,
      Value<int?> width,
      Value<int?> height,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$QeDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuestionsTable _questionIdTable(_$QeDatabase db) =>
      db.questions.createAlias(
        $_aliasNameGenerator(db.attachments.questionId, db.questions.id),
      );

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$QeDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$QeDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$QeDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool questionId})
        > {
  $$AttachmentsTableTableManager(_$QeDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> hash = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<String> place = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                questionId: questionId,
                kind: kind,
                path: path,
                hash: hash,
                bytes: bytes,
                place: place,
                width: width,
                height: height,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int questionId,
                required String kind,
                required String path,
                required String hash,
                required int bytes,
                Value<String> place = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                questionId: questionId,
                kind: kind,
                path: path,
                hash: hash,
                bytes: bytes,
                place: place,
                width: width,
                height: height,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.questionId,
                                referencedTable: $$AttachmentsTableReferences
                                    ._questionIdTable(db),
                                referencedColumn: $$AttachmentsTableReferences
                                    ._questionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$QuestionRevisionsTableCreateCompanionBuilder =
    QuestionRevisionsCompanion Function({
      Value<int> id,
      required int questionId,
      required int rev,
      required String contentJson,
      Value<int?> sourceBatchId,
      required int createdAt,
    });
typedef $$QuestionRevisionsTableUpdateCompanionBuilder =
    QuestionRevisionsCompanion Function({
      Value<int> id,
      Value<int> questionId,
      Value<int> rev,
      Value<String> contentJson,
      Value<int?> sourceBatchId,
      Value<int> createdAt,
    });

final class $$QuestionRevisionsTableReferences
    extends
        BaseReferences<
          _$QeDatabase,
          $QuestionRevisionsTable,
          QuestionRevision
        > {
  $$QuestionRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuestionsTable _questionIdTable(_$QeDatabase db) =>
      db.questions.createAlias(
        $_aliasNameGenerator(db.questionRevisions.questionId, db.questions.id),
      );

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuestionRevisionsTableFilterComposer
    extends Composer<_$QeDatabase, $QuestionRevisionsTable> {
  $$QuestionRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceBatchId => $composableBuilder(
    column: $table.sourceBatchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionRevisionsTableOrderingComposer
    extends Composer<_$QeDatabase, $QuestionRevisionsTable> {
  $$QuestionRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceBatchId => $composableBuilder(
    column: $table.sourceBatchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionRevisionsTableAnnotationComposer
    extends Composer<_$QeDatabase, $QuestionRevisionsTable> {
  $$QuestionRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<String> get contentJson => $composableBuilder(
    column: $table.contentJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceBatchId => $composableBuilder(
    column: $table.sourceBatchId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionRevisionsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $QuestionRevisionsTable,
          QuestionRevision,
          $$QuestionRevisionsTableFilterComposer,
          $$QuestionRevisionsTableOrderingComposer,
          $$QuestionRevisionsTableAnnotationComposer,
          $$QuestionRevisionsTableCreateCompanionBuilder,
          $$QuestionRevisionsTableUpdateCompanionBuilder,
          (QuestionRevision, $$QuestionRevisionsTableReferences),
          QuestionRevision,
          PrefetchHooks Function({bool questionId})
        > {
  $$QuestionRevisionsTableTableManager(
    _$QeDatabase db,
    $QuestionRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionRevisionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<String> contentJson = const Value.absent(),
                Value<int?> sourceBatchId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => QuestionRevisionsCompanion(
                id: id,
                questionId: questionId,
                rev: rev,
                contentJson: contentJson,
                sourceBatchId: sourceBatchId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int questionId,
                required int rev,
                required String contentJson,
                Value<int?> sourceBatchId = const Value.absent(),
                required int createdAt,
              }) => QuestionRevisionsCompanion.insert(
                id: id,
                questionId: questionId,
                rev: rev,
                contentJson: contentJson,
                sourceBatchId: sourceBatchId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuestionRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.questionId,
                                referencedTable:
                                    $$QuestionRevisionsTableReferences
                                        ._questionIdTable(db),
                                referencedColumn:
                                    $$QuestionRevisionsTableReferences
                                        ._questionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$QuestionRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $QuestionRevisionsTable,
      QuestionRevision,
      $$QuestionRevisionsTableFilterComposer,
      $$QuestionRevisionsTableOrderingComposer,
      $$QuestionRevisionsTableAnnotationComposer,
      $$QuestionRevisionsTableCreateCompanionBuilder,
      $$QuestionRevisionsTableUpdateCompanionBuilder,
      (QuestionRevision, $$QuestionRevisionsTableReferences),
      QuestionRevision,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$QuestionNotesTableCreateCompanionBuilder =
    QuestionNotesCompanion Function({
      Value<int> questionId,
      required String body,
      required int updatedAt,
    });
typedef $$QuestionNotesTableUpdateCompanionBuilder =
    QuestionNotesCompanion Function({
      Value<int> questionId,
      Value<String> body,
      Value<int> updatedAt,
    });

final class $$QuestionNotesTableReferences
    extends BaseReferences<_$QeDatabase, $QuestionNotesTable, QuestionNote> {
  $$QuestionNotesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuestionsTable _questionIdTable(_$QeDatabase db) =>
      db.questions.createAlias(
        $_aliasNameGenerator(db.questionNotes.questionId, db.questions.id),
      );

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuestionNotesTableFilterComposer
    extends Composer<_$QeDatabase, $QuestionNotesTable> {
  $$QuestionNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionNotesTableOrderingComposer
    extends Composer<_$QeDatabase, $QuestionNotesTable> {
  $$QuestionNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionNotesTableAnnotationComposer
    extends Composer<_$QeDatabase, $QuestionNotesTable> {
  $$QuestionNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionNotesTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $QuestionNotesTable,
          QuestionNote,
          $$QuestionNotesTableFilterComposer,
          $$QuestionNotesTableOrderingComposer,
          $$QuestionNotesTableAnnotationComposer,
          $$QuestionNotesTableCreateCompanionBuilder,
          $$QuestionNotesTableUpdateCompanionBuilder,
          (QuestionNote, $$QuestionNotesTableReferences),
          QuestionNote,
          PrefetchHooks Function({bool questionId})
        > {
  $$QuestionNotesTableTableManager(_$QeDatabase db, $QuestionNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> questionId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => QuestionNotesCompanion(
                questionId: questionId,
                body: body,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> questionId = const Value.absent(),
                required String body,
                required int updatedAt,
              }) => QuestionNotesCompanion.insert(
                questionId: questionId,
                body: body,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuestionNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.questionId,
                                referencedTable: $$QuestionNotesTableReferences
                                    ._questionIdTable(db),
                                referencedColumn: $$QuestionNotesTableReferences
                                    ._questionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$QuestionNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $QuestionNotesTable,
      QuestionNote,
      $$QuestionNotesTableFilterComposer,
      $$QuestionNotesTableOrderingComposer,
      $$QuestionNotesTableAnnotationComposer,
      $$QuestionNotesTableCreateCompanionBuilder,
      $$QuestionNotesTableUpdateCompanionBuilder,
      (QuestionNote, $$QuestionNotesTableReferences),
      QuestionNote,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> isSystem,
      required int createdAt,
      required int updatedAt,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> isSystem,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$CollectionsTableReferences
    extends BaseReferences<_$QeDatabase, $CollectionsTable, Collection> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CollectionItemsTable, List<CollectionItem>>
  _collectionItemsRefsTable(_$QeDatabase db) => MultiTypedResultKey.fromTable(
    db.collectionItems,
    aliasName: $_aliasNameGenerator(
      db.collections.id,
      db.collectionItems.collectionId,
    ),
  );

  $$CollectionItemsTableProcessedTableManager get collectionItemsRefs {
    final manager = $$CollectionItemsTableTableManager(
      $_db,
      $_db.collectionItems,
    ).filter((f) => f.collectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _collectionItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$QeDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> collectionItemsRefs(
    Expression<bool> Function($$CollectionItemsTableFilterComposer f) f,
  ) {
    final $$CollectionItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionItems,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionItemsTableFilterComposer(
            $db: $db,
            $table: $db.collectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$QeDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystem => $composableBuilder(
    column: $table.isSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$QeDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> collectionItemsRefs<T extends Object>(
    Expression<T> Function($$CollectionItemsTableAnnotationComposer a) f,
  ) {
    final $$CollectionItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectionItems,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.collectionItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $CollectionsTable,
          Collection,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (Collection, $$CollectionsTableReferences),
          Collection,
          PrefetchHooks Function({bool collectionItemsRefs})
        > {
  $$CollectionsTableTableManager(_$QeDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isSystem = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                name: name,
                isSystem: isSystem,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isSystem = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => CollectionsCompanion.insert(
                id: id,
                name: name,
                isSystem: isSystem,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({collectionItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (collectionItemsRefs) db.collectionItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (collectionItemsRefs)
                    await $_getPrefetchedData<
                      Collection,
                      $CollectionsTable,
                      CollectionItem
                    >(
                      currentTable: table,
                      referencedTable: $$CollectionsTableReferences
                          ._collectionItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CollectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).collectionItemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.collectionId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $CollectionsTable,
      Collection,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (Collection, $$CollectionsTableReferences),
      Collection,
      PrefetchHooks Function({bool collectionItemsRefs})
    >;
typedef $$CollectionItemsTableCreateCompanionBuilder =
    CollectionItemsCompanion Function({
      required int collectionId,
      required int questionId,
      required int addedAt,
      Value<int> rowid,
    });
typedef $$CollectionItemsTableUpdateCompanionBuilder =
    CollectionItemsCompanion Function({
      Value<int> collectionId,
      Value<int> questionId,
      Value<int> addedAt,
      Value<int> rowid,
    });

final class $$CollectionItemsTableReferences
    extends
        BaseReferences<_$QeDatabase, $CollectionItemsTable, CollectionItem> {
  $$CollectionItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CollectionsTable _collectionIdTable(_$QeDatabase db) =>
      db.collections.createAlias(
        $_aliasNameGenerator(
          db.collectionItems.collectionId,
          db.collections.id,
        ),
      );

  $$CollectionsTableProcessedTableManager get collectionId {
    final $_column = $_itemColumn<int>('collection_id')!;

    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QuestionsTable _questionIdTable(_$QeDatabase db) =>
      db.questions.createAlias(
        $_aliasNameGenerator(db.collectionItems.questionId, db.questions.id),
      );

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<int>('question_id')!;

    final manager = $$QuestionsTableTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CollectionItemsTableFilterComposer
    extends Composer<_$QeDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionItemsTableOrderingComposer
    extends Composer<_$QeDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableOrderingComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionItemsTableAnnotationComposer
    extends Composer<_$QeDatabase, $CollectionItemsTable> {
  $$CollectionItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectionItemsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $CollectionItemsTable,
          CollectionItem,
          $$CollectionItemsTableFilterComposer,
          $$CollectionItemsTableOrderingComposer,
          $$CollectionItemsTableAnnotationComposer,
          $$CollectionItemsTableCreateCompanionBuilder,
          $$CollectionItemsTableUpdateCompanionBuilder,
          (CollectionItem, $$CollectionItemsTableReferences),
          CollectionItem,
          PrefetchHooks Function({bool collectionId, bool questionId})
        > {
  $$CollectionItemsTableTableManager(
    _$QeDatabase db,
    $CollectionItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> collectionId = const Value.absent(),
                Value<int> questionId = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectionItemsCompanion(
                collectionId: collectionId,
                questionId: questionId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int collectionId,
                required int questionId,
                required int addedAt,
                Value<int> rowid = const Value.absent(),
              }) => CollectionItemsCompanion.insert(
                collectionId: collectionId,
                questionId: questionId,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CollectionItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({collectionId = false, questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (collectionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.collectionId,
                                referencedTable:
                                    $$CollectionItemsTableReferences
                                        ._collectionIdTable(db),
                                referencedColumn:
                                    $$CollectionItemsTableReferences
                                        ._collectionIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (questionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.questionId,
                                referencedTable:
                                    $$CollectionItemsTableReferences
                                        ._questionIdTable(db),
                                referencedColumn:
                                    $$CollectionItemsTableReferences
                                        ._questionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CollectionItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $CollectionItemsTable,
      CollectionItem,
      $$CollectionItemsTableFilterComposer,
      $$CollectionItemsTableOrderingComposer,
      $$CollectionItemsTableAnnotationComposer,
      $$CollectionItemsTableCreateCompanionBuilder,
      $$CollectionItemsTableUpdateCompanionBuilder,
      (CollectionItem, $$CollectionItemsTableReferences),
      CollectionItem,
      PrefetchHooks Function({bool collectionId, bool questionId})
    >;
typedef $$CertificationsTableCreateCompanionBuilder =
    CertificationsCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> examDate,
      Value<int?> targetScore,
      Value<String> status,
      required int createdAt,
      required int updatedAt,
    });
typedef $$CertificationsTableUpdateCompanionBuilder =
    CertificationsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> examDate,
      Value<int?> targetScore,
      Value<String> status,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$CertificationsTableReferences
    extends BaseReferences<_$QeDatabase, $CertificationsTable, Certification> {
  $$CertificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CertificationPacksTable, List<CertificationPack>>
  _certificationPacksRefsTable(_$QeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.certificationPacks,
        aliasName: $_aliasNameGenerator(
          db.certifications.id,
          db.certificationPacks.certId,
        ),
      );

  $$CertificationPacksTableProcessedTableManager get certificationPacksRefs {
    final manager = $$CertificationPacksTableTableManager(
      $_db,
      $_db.certificationPacks,
    ).filter((f) => f.certId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _certificationPacksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CertificationsTableFilterComposer
    extends Composer<_$QeDatabase, $CertificationsTable> {
  $$CertificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> certificationPacksRefs(
    Expression<bool> Function($$CertificationPacksTableFilterComposer f) f,
  ) {
    final $$CertificationPacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.certificationPacks,
      getReferencedColumn: (t) => t.certId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CertificationPacksTableFilterComposer(
            $db: $db,
            $table: $db.certificationPacks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CertificationsTableOrderingComposer
    extends Composer<_$QeDatabase, $CertificationsTable> {
  $$CertificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CertificationsTableAnnotationComposer
    extends Composer<_$QeDatabase, $CertificationsTable> {
  $$CertificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get examDate =>
      $composableBuilder(column: $table.examDate, builder: (column) => column);

  GeneratedColumn<int> get targetScore => $composableBuilder(
    column: $table.targetScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> certificationPacksRefs<T extends Object>(
    Expression<T> Function($$CertificationPacksTableAnnotationComposer a) f,
  ) {
    final $$CertificationPacksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.certificationPacks,
          getReferencedColumn: (t) => t.certId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CertificationPacksTableAnnotationComposer(
                $db: $db,
                $table: $db.certificationPacks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CertificationsTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $CertificationsTable,
          Certification,
          $$CertificationsTableFilterComposer,
          $$CertificationsTableOrderingComposer,
          $$CertificationsTableAnnotationComposer,
          $$CertificationsTableCreateCompanionBuilder,
          $$CertificationsTableUpdateCompanionBuilder,
          (Certification, $$CertificationsTableReferences),
          Certification,
          PrefetchHooks Function({bool certificationPacksRefs})
        > {
  $$CertificationsTableTableManager(_$QeDatabase db, $CertificationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CertificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CertificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CertificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> examDate = const Value.absent(),
                Value<int?> targetScore = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => CertificationsCompanion(
                id: id,
                name: name,
                examDate: examDate,
                targetScore: targetScore,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> examDate = const Value.absent(),
                Value<int?> targetScore = const Value.absent(),
                Value<String> status = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => CertificationsCompanion.insert(
                id: id,
                name: name,
                examDate: examDate,
                targetScore: targetScore,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CertificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({certificationPacksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (certificationPacksRefs) db.certificationPacks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (certificationPacksRefs)
                    await $_getPrefetchedData<
                      Certification,
                      $CertificationsTable,
                      CertificationPack
                    >(
                      currentTable: table,
                      referencedTable: $$CertificationsTableReferences
                          ._certificationPacksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CertificationsTableReferences(
                            db,
                            table,
                            p0,
                          ).certificationPacksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.certId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CertificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $CertificationsTable,
      Certification,
      $$CertificationsTableFilterComposer,
      $$CertificationsTableOrderingComposer,
      $$CertificationsTableAnnotationComposer,
      $$CertificationsTableCreateCompanionBuilder,
      $$CertificationsTableUpdateCompanionBuilder,
      (Certification, $$CertificationsTableReferences),
      Certification,
      PrefetchHooks Function({bool certificationPacksRefs})
    >;
typedef $$CertificationPacksTableCreateCompanionBuilder =
    CertificationPacksCompanion Function({
      required int certId,
      required int packId,
      Value<int> rowid,
    });
typedef $$CertificationPacksTableUpdateCompanionBuilder =
    CertificationPacksCompanion Function({
      Value<int> certId,
      Value<int> packId,
      Value<int> rowid,
    });

final class $$CertificationPacksTableReferences
    extends
        BaseReferences<
          _$QeDatabase,
          $CertificationPacksTable,
          CertificationPack
        > {
  $$CertificationPacksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CertificationsTable _certIdTable(_$QeDatabase db) =>
      db.certifications.createAlias(
        $_aliasNameGenerator(
          db.certificationPacks.certId,
          db.certifications.id,
        ),
      );

  $$CertificationsTableProcessedTableManager get certId {
    final $_column = $_itemColumn<int>('cert_id')!;

    final manager = $$CertificationsTableTableManager(
      $_db,
      $_db.certifications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_certIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PacksTable _packIdTable(_$QeDatabase db) => db.packs.createAlias(
    $_aliasNameGenerator(db.certificationPacks.packId, db.packs.id),
  );

  $$PacksTableProcessedTableManager get packId {
    final $_column = $_itemColumn<int>('pack_id')!;

    final manager = $$PacksTableTableManager(
      $_db,
      $_db.packs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_packIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CertificationPacksTableFilterComposer
    extends Composer<_$QeDatabase, $CertificationPacksTable> {
  $$CertificationPacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CertificationsTableFilterComposer get certId {
    final $$CertificationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.certId,
      referencedTable: $db.certifications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CertificationsTableFilterComposer(
            $db: $db,
            $table: $db.certifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PacksTableFilterComposer get packId {
    final $$PacksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableFilterComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CertificationPacksTableOrderingComposer
    extends Composer<_$QeDatabase, $CertificationPacksTable> {
  $$CertificationPacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CertificationsTableOrderingComposer get certId {
    final $$CertificationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.certId,
      referencedTable: $db.certifications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CertificationsTableOrderingComposer(
            $db: $db,
            $table: $db.certifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PacksTableOrderingComposer get packId {
    final $$PacksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableOrderingComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CertificationPacksTableAnnotationComposer
    extends Composer<_$QeDatabase, $CertificationPacksTable> {
  $$CertificationPacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$CertificationsTableAnnotationComposer get certId {
    final $$CertificationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.certId,
      referencedTable: $db.certifications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CertificationsTableAnnotationComposer(
            $db: $db,
            $table: $db.certifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PacksTableAnnotationComposer get packId {
    final $$PacksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.packId,
      referencedTable: $db.packs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PacksTableAnnotationComposer(
            $db: $db,
            $table: $db.packs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CertificationPacksTableTableManager
    extends
        RootTableManager<
          _$QeDatabase,
          $CertificationPacksTable,
          CertificationPack,
          $$CertificationPacksTableFilterComposer,
          $$CertificationPacksTableOrderingComposer,
          $$CertificationPacksTableAnnotationComposer,
          $$CertificationPacksTableCreateCompanionBuilder,
          $$CertificationPacksTableUpdateCompanionBuilder,
          (CertificationPack, $$CertificationPacksTableReferences),
          CertificationPack,
          PrefetchHooks Function({bool certId, bool packId})
        > {
  $$CertificationPacksTableTableManager(
    _$QeDatabase db,
    $CertificationPacksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CertificationPacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CertificationPacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CertificationPacksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> certId = const Value.absent(),
                Value<int> packId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CertificationPacksCompanion(
                certId: certId,
                packId: packId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int certId,
                required int packId,
                Value<int> rowid = const Value.absent(),
              }) => CertificationPacksCompanion.insert(
                certId: certId,
                packId: packId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CertificationPacksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({certId = false, packId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (certId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.certId,
                                referencedTable:
                                    $$CertificationPacksTableReferences
                                        ._certIdTable(db),
                                referencedColumn:
                                    $$CertificationPacksTableReferences
                                        ._certIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (packId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.packId,
                                referencedTable:
                                    $$CertificationPacksTableReferences
                                        ._packIdTable(db),
                                referencedColumn:
                                    $$CertificationPacksTableReferences
                                        ._packIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CertificationPacksTableProcessedTableManager =
    ProcessedTableManager<
      _$QeDatabase,
      $CertificationPacksTable,
      CertificationPack,
      $$CertificationPacksTableFilterComposer,
      $$CertificationPacksTableOrderingComposer,
      $$CertificationPacksTableAnnotationComposer,
      $$CertificationPacksTableCreateCompanionBuilder,
      $$CertificationPacksTableUpdateCompanionBuilder,
      (CertificationPack, $$CertificationPacksTableReferences),
      CertificationPack,
      PrefetchHooks Function({bool certId, bool packId})
    >;

class $QeDatabaseManager {
  final _$QeDatabase _db;
  $QeDatabaseManager(this._db);
  $$PacksTableTableManager get packs =>
      $$PacksTableTableManager(_db, _db.packs);
  $$TopicsTableTableManager get topics =>
      $$TopicsTableTableManager(_db, _db.topics);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$ReviewStatesTableTableManager get reviewStates =>
      $$ReviewStatesTableTableManager(_db, _db.reviewStates);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$ReviewLogTableTableManager get reviewLog =>
      $$ReviewLogTableTableManager(_db, _db.reviewLog);
  $$DailyStatsTableTableManager get dailyStats =>
      $$DailyStatsTableTableManager(_db, _db.dailyStats);
  $$AchievementsTableTableManager get achievements =>
      $$AchievementsTableTableManager(_db, _db.achievements);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$ImportBatchesTableTableManager get importBatches =>
      $$ImportBatchesTableTableManager(_db, _db.importBatches);
  $$StagedQuestionsTableTableManager get stagedQuestions =>
      $$StagedQuestionsTableTableManager(_db, _db.stagedQuestions);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$QuestionRevisionsTableTableManager get questionRevisions =>
      $$QuestionRevisionsTableTableManager(_db, _db.questionRevisions);
  $$QuestionNotesTableTableManager get questionNotes =>
      $$QuestionNotesTableTableManager(_db, _db.questionNotes);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$CollectionItemsTableTableManager get collectionItems =>
      $$CollectionItemsTableTableManager(_db, _db.collectionItems);
  $$CertificationsTableTableManager get certifications =>
      $$CertificationsTableTableManager(_db, _db.certifications);
  $$CertificationPacksTableTableManager get certificationPacks =>
      $$CertificationPacksTableTableManager(_db, _db.certificationPacks);
}
