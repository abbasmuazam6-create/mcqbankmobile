// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CurriculumNodesTable extends CurriculumNodes
    with TableInfo<$CurriculumNodesTable, CurriculumNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CurriculumNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
      'parent_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
      'level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _orderIndexMeta =
      const VerificationMeta('orderIndex');
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
      'order_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, parentId, level, orderIndex, status, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'curriculum_nodes';
  @override
  VerificationContext validateIntegrity(Insertable<CurriculumNode> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level']!, _levelMeta));
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
          _orderIndexMeta,
          orderIndex.isAcceptableOrUnknown(
              data['order_index']!, _orderIndexMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CurriculumNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CurriculumNode(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}parent_id']),
      level: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}level'])!,
      orderIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}order_index'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $CurriculumNodesTable createAlias(String alias) {
    return $CurriculumNodesTable(attachedDatabase, alias);
  }
}

class CurriculumNode extends DataClass implements Insertable<CurriculumNode> {
  final String id;
  final String title;
  final String? parentId;
  final String level;
  final int orderIndex;
  final String status;
  final int updatedAtMs;
  const CurriculumNode(
      {required this.id,
      required this.title,
      this.parentId,
      required this.level,
      required this.orderIndex,
      required this.status,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['level'] = Variable<String>(level);
    map['order_index'] = Variable<int>(orderIndex);
    map['status'] = Variable<String>(status);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  CurriculumNodesCompanion toCompanion(bool nullToAbsent) {
    return CurriculumNodesCompanion(
      id: Value(id),
      title: Value(title),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      level: Value(level),
      orderIndex: Value(orderIndex),
      status: Value(status),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory CurriculumNode.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CurriculumNode(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      level: serializer.fromJson<String>(json['level']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      status: serializer.fromJson<String>(json['status']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'parentId': serializer.toJson<String?>(parentId),
      'level': serializer.toJson<String>(level),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'status': serializer.toJson<String>(status),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  CurriculumNode copyWith(
          {String? id,
          String? title,
          Value<String?> parentId = const Value.absent(),
          String? level,
          int? orderIndex,
          String? status,
          int? updatedAtMs}) =>
      CurriculumNode(
        id: id ?? this.id,
        title: title ?? this.title,
        parentId: parentId.present ? parentId.value : this.parentId,
        level: level ?? this.level,
        orderIndex: orderIndex ?? this.orderIndex,
        status: status ?? this.status,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  CurriculumNode copyWithCompanion(CurriculumNodesCompanion data) {
    return CurriculumNode(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      level: data.level.present ? data.level.value : this.level,
      orderIndex:
          data.orderIndex.present ? data.orderIndex.value : this.orderIndex,
      status: data.status.present ? data.status.value : this.status,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CurriculumNode(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('status: $status, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, parentId, level, orderIndex, status, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurriculumNode &&
          other.id == this.id &&
          other.title == this.title &&
          other.parentId == this.parentId &&
          other.level == this.level &&
          other.orderIndex == this.orderIndex &&
          other.status == this.status &&
          other.updatedAtMs == this.updatedAtMs);
}

class CurriculumNodesCompanion extends UpdateCompanion<CurriculumNode> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> parentId;
  final Value<String> level;
  final Value<int> orderIndex;
  final Value<String> status;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const CurriculumNodesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.parentId = const Value.absent(),
    this.level = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CurriculumNodesCompanion.insert({
    required String id,
    required String title,
    this.parentId = const Value.absent(),
    required String level,
    this.orderIndex = const Value.absent(),
    this.status = const Value.absent(),
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        level = Value(level),
        updatedAtMs = Value(updatedAtMs);
  static Insertable<CurriculumNode> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? parentId,
    Expression<String>? level,
    Expression<int>? orderIndex,
    Expression<String>? status,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (parentId != null) 'parent_id': parentId,
      if (level != null) 'level': level,
      if (orderIndex != null) 'order_index': orderIndex,
      if (status != null) 'status': status,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CurriculumNodesCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String?>? parentId,
      Value<String>? level,
      Value<int>? orderIndex,
      Value<String>? status,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return CurriculumNodesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      orderIndex: orderIndex ?? this.orderIndex,
      status: status ?? this.status,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CurriculumNodesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('level: $level, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('status: $status, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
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
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
      'node_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nodeLevelMeta =
      const VerificationMeta('nodeLevel');
  @override
  late final GeneratedColumn<String> nodeLevel = GeneratedColumn<String>(
      'node_level', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _topicIdMeta =
      const VerificationMeta('topicId');
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
      'topic_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pathJsonMeta =
      const VerificationMeta('pathJson');
  @override
  late final GeneratedColumn<String> pathJson = GeneratedColumn<String>(
      'path_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
      'prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _optionsJsonMeta =
      const VerificationMeta('optionsJson');
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
      'options_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _correctIndexMeta =
      const VerificationMeta('correctIndex');
  @override
  late final GeneratedColumn<int> correctIndex = GeneratedColumn<int>(
      'correct_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _explanationMeta =
      const VerificationMeta('explanation');
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
      'explanation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _isBookmarkedMeta =
      const VerificationMeta('isBookmarked');
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
      'is_bookmarked', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_bookmarked" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _bookmarkFolderMeta =
      const VerificationMeta('bookmarkFolder');
  @override
  late final GeneratedColumn<String> bookmarkFolder = GeneratedColumn<String>(
      'bookmark_folder', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMsMeta =
      const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
      'created_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nodeId,
        nodeLevel,
        topicId,
        pathJson,
        difficulty,
        status,
        prompt,
        optionsJson,
        correctIndex,
        explanation,
        version,
        isBookmarked,
        bookmarkFolder,
        createdAtMs,
        updatedAtMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(Insertable<Question> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(_nodeIdMeta,
          nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta));
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('node_level')) {
      context.handle(_nodeLevelMeta,
          nodeLevel.isAcceptableOrUnknown(data['node_level']!, _nodeLevelMeta));
    } else if (isInserting) {
      context.missing(_nodeLevelMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(_topicIdMeta,
          topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta));
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('path_json')) {
      context.handle(_pathJsonMeta,
          pathJson.isAcceptableOrUnknown(data['path_json']!, _pathJsonMeta));
    } else if (isInserting) {
      context.missing(_pathJsonMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(_promptMeta,
          prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta));
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
          _optionsJsonMeta,
          optionsJson.isAcceptableOrUnknown(
              data['options_json']!, _optionsJsonMeta));
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('correct_index')) {
      context.handle(
          _correctIndexMeta,
          correctIndex.isAcceptableOrUnknown(
              data['correct_index']!, _correctIndexMeta));
    } else if (isInserting) {
      context.missing(_correctIndexMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
          _explanationMeta,
          explanation.isAcceptableOrUnknown(
              data['explanation']!, _explanationMeta));
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
          _isBookmarkedMeta,
          isBookmarked.isAcceptableOrUnknown(
              data['is_bookmarked']!, _isBookmarkedMeta));
    }
    if (data.containsKey('bookmark_folder')) {
      context.handle(
          _bookmarkFolderMeta,
          bookmarkFolder.isAcceptableOrUnknown(
              data['bookmark_folder']!, _bookmarkFolderMeta));
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
          _createdAtMsMeta,
          createdAtMs.isAcceptableOrUnknown(
              data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Question map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Question(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nodeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}node_id'])!,
      nodeLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}node_level'])!,
      topicId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topic_id'])!,
      pathJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}path_json'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}difficulty'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      prompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prompt'])!,
      optionsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}options_json'])!,
      correctIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_index'])!,
      explanation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}explanation'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      isBookmarked: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_bookmarked'])!,
      bookmarkFolder: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bookmark_folder']),
      createdAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $QuestionsTable createAlias(String alias) {
    return $QuestionsTable(attachedDatabase, alias);
  }
}

class Question extends DataClass implements Insertable<Question> {
  final String id;
  final String nodeId;
  final String nodeLevel;
  final String topicId;
  final String pathJson;
  final String difficulty;
  final String status;
  final String prompt;
  final String optionsJson;
  final int correctIndex;
  final String explanation;
  final int version;
  final bool isBookmarked;
  final String? bookmarkFolder;
  final int createdAtMs;
  final int updatedAtMs;
  const Question(
      {required this.id,
      required this.nodeId,
      required this.nodeLevel,
      required this.topicId,
      required this.pathJson,
      required this.difficulty,
      required this.status,
      required this.prompt,
      required this.optionsJson,
      required this.correctIndex,
      required this.explanation,
      required this.version,
      required this.isBookmarked,
      this.bookmarkFolder,
      required this.createdAtMs,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['node_id'] = Variable<String>(nodeId);
    map['node_level'] = Variable<String>(nodeLevel);
    map['topic_id'] = Variable<String>(topicId);
    map['path_json'] = Variable<String>(pathJson);
    map['difficulty'] = Variable<String>(difficulty);
    map['status'] = Variable<String>(status);
    map['prompt'] = Variable<String>(prompt);
    map['options_json'] = Variable<String>(optionsJson);
    map['correct_index'] = Variable<int>(correctIndex);
    map['explanation'] = Variable<String>(explanation);
    map['version'] = Variable<int>(version);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    if (!nullToAbsent || bookmarkFolder != null) {
      map['bookmark_folder'] = Variable<String>(bookmarkFolder);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      nodeId: Value(nodeId),
      nodeLevel: Value(nodeLevel),
      topicId: Value(topicId),
      pathJson: Value(pathJson),
      difficulty: Value(difficulty),
      status: Value(status),
      prompt: Value(prompt),
      optionsJson: Value(optionsJson),
      correctIndex: Value(correctIndex),
      explanation: Value(explanation),
      version: Value(version),
      isBookmarked: Value(isBookmarked),
      bookmarkFolder: bookmarkFolder == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkFolder),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory Question.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Question(
      id: serializer.fromJson<String>(json['id']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      nodeLevel: serializer.fromJson<String>(json['nodeLevel']),
      topicId: serializer.fromJson<String>(json['topicId']),
      pathJson: serializer.fromJson<String>(json['pathJson']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      status: serializer.fromJson<String>(json['status']),
      prompt: serializer.fromJson<String>(json['prompt']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      correctIndex: serializer.fromJson<int>(json['correctIndex']),
      explanation: serializer.fromJson<String>(json['explanation']),
      version: serializer.fromJson<int>(json['version']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      bookmarkFolder: serializer.fromJson<String?>(json['bookmarkFolder']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nodeId': serializer.toJson<String>(nodeId),
      'nodeLevel': serializer.toJson<String>(nodeLevel),
      'topicId': serializer.toJson<String>(topicId),
      'pathJson': serializer.toJson<String>(pathJson),
      'difficulty': serializer.toJson<String>(difficulty),
      'status': serializer.toJson<String>(status),
      'prompt': serializer.toJson<String>(prompt),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'correctIndex': serializer.toJson<int>(correctIndex),
      'explanation': serializer.toJson<String>(explanation),
      'version': serializer.toJson<int>(version),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'bookmarkFolder': serializer.toJson<String?>(bookmarkFolder),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  Question copyWith(
          {String? id,
          String? nodeId,
          String? nodeLevel,
          String? topicId,
          String? pathJson,
          String? difficulty,
          String? status,
          String? prompt,
          String? optionsJson,
          int? correctIndex,
          String? explanation,
          int? version,
          bool? isBookmarked,
          Value<String?> bookmarkFolder = const Value.absent(),
          int? createdAtMs,
          int? updatedAtMs}) =>
      Question(
        id: id ?? this.id,
        nodeId: nodeId ?? this.nodeId,
        nodeLevel: nodeLevel ?? this.nodeLevel,
        topicId: topicId ?? this.topicId,
        pathJson: pathJson ?? this.pathJson,
        difficulty: difficulty ?? this.difficulty,
        status: status ?? this.status,
        prompt: prompt ?? this.prompt,
        optionsJson: optionsJson ?? this.optionsJson,
        correctIndex: correctIndex ?? this.correctIndex,
        explanation: explanation ?? this.explanation,
        version: version ?? this.version,
        isBookmarked: isBookmarked ?? this.isBookmarked,
        bookmarkFolder:
            bookmarkFolder.present ? bookmarkFolder.value : this.bookmarkFolder,
        createdAtMs: createdAtMs ?? this.createdAtMs,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  Question copyWithCompanion(QuestionsCompanion data) {
    return Question(
      id: data.id.present ? data.id.value : this.id,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      nodeLevel: data.nodeLevel.present ? data.nodeLevel.value : this.nodeLevel,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      pathJson: data.pathJson.present ? data.pathJson.value : this.pathJson,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      status: data.status.present ? data.status.value : this.status,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      optionsJson:
          data.optionsJson.present ? data.optionsJson.value : this.optionsJson,
      correctIndex: data.correctIndex.present
          ? data.correctIndex.value
          : this.correctIndex,
      explanation:
          data.explanation.present ? data.explanation.value : this.explanation,
      version: data.version.present ? data.version.value : this.version,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      bookmarkFolder: data.bookmarkFolder.present
          ? data.bookmarkFolder.value
          : this.bookmarkFolder,
      createdAtMs:
          data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Question(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('nodeLevel: $nodeLevel, ')
          ..write('topicId: $topicId, ')
          ..write('pathJson: $pathJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('status: $status, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('explanation: $explanation, ')
          ..write('version: $version, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('bookmarkFolder: $bookmarkFolder, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      nodeId,
      nodeLevel,
      topicId,
      pathJson,
      difficulty,
      status,
      prompt,
      optionsJson,
      correctIndex,
      explanation,
      version,
      isBookmarked,
      bookmarkFolder,
      createdAtMs,
      updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Question &&
          other.id == this.id &&
          other.nodeId == this.nodeId &&
          other.nodeLevel == this.nodeLevel &&
          other.topicId == this.topicId &&
          other.pathJson == this.pathJson &&
          other.difficulty == this.difficulty &&
          other.status == this.status &&
          other.prompt == this.prompt &&
          other.optionsJson == this.optionsJson &&
          other.correctIndex == this.correctIndex &&
          other.explanation == this.explanation &&
          other.version == this.version &&
          other.isBookmarked == this.isBookmarked &&
          other.bookmarkFolder == this.bookmarkFolder &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class QuestionsCompanion extends UpdateCompanion<Question> {
  final Value<String> id;
  final Value<String> nodeId;
  final Value<String> nodeLevel;
  final Value<String> topicId;
  final Value<String> pathJson;
  final Value<String> difficulty;
  final Value<String> status;
  final Value<String> prompt;
  final Value<String> optionsJson;
  final Value<int> correctIndex;
  final Value<String> explanation;
  final Value<int> version;
  final Value<bool> isBookmarked;
  final Value<String?> bookmarkFolder;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.nodeLevel = const Value.absent(),
    this.topicId = const Value.absent(),
    this.pathJson = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.status = const Value.absent(),
    this.prompt = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.correctIndex = const Value.absent(),
    this.explanation = const Value.absent(),
    this.version = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.bookmarkFolder = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsCompanion.insert({
    required String id,
    required String nodeId,
    required String nodeLevel,
    required String topicId,
    required String pathJson,
    required String difficulty,
    required String status,
    required String prompt,
    required String optionsJson,
    required int correctIndex,
    required String explanation,
    this.version = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.bookmarkFolder = const Value.absent(),
    required int createdAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nodeId = Value(nodeId),
        nodeLevel = Value(nodeLevel),
        topicId = Value(topicId),
        pathJson = Value(pathJson),
        difficulty = Value(difficulty),
        status = Value(status),
        prompt = Value(prompt),
        optionsJson = Value(optionsJson),
        correctIndex = Value(correctIndex),
        explanation = Value(explanation),
        createdAtMs = Value(createdAtMs),
        updatedAtMs = Value(updatedAtMs);
  static Insertable<Question> custom({
    Expression<String>? id,
    Expression<String>? nodeId,
    Expression<String>? nodeLevel,
    Expression<String>? topicId,
    Expression<String>? pathJson,
    Expression<String>? difficulty,
    Expression<String>? status,
    Expression<String>? prompt,
    Expression<String>? optionsJson,
    Expression<int>? correctIndex,
    Expression<String>? explanation,
    Expression<int>? version,
    Expression<bool>? isBookmarked,
    Expression<String>? bookmarkFolder,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nodeId != null) 'node_id': nodeId,
      if (nodeLevel != null) 'node_level': nodeLevel,
      if (topicId != null) 'topic_id': topicId,
      if (pathJson != null) 'path_json': pathJson,
      if (difficulty != null) 'difficulty': difficulty,
      if (status != null) 'status': status,
      if (prompt != null) 'prompt': prompt,
      if (optionsJson != null) 'options_json': optionsJson,
      if (correctIndex != null) 'correct_index': correctIndex,
      if (explanation != null) 'explanation': explanation,
      if (version != null) 'version': version,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (bookmarkFolder != null) 'bookmark_folder': bookmarkFolder,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? nodeId,
      Value<String>? nodeLevel,
      Value<String>? topicId,
      Value<String>? pathJson,
      Value<String>? difficulty,
      Value<String>? status,
      Value<String>? prompt,
      Value<String>? optionsJson,
      Value<int>? correctIndex,
      Value<String>? explanation,
      Value<int>? version,
      Value<bool>? isBookmarked,
      Value<String?>? bookmarkFolder,
      Value<int>? createdAtMs,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return QuestionsCompanion(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      nodeLevel: nodeLevel ?? this.nodeLevel,
      topicId: topicId ?? this.topicId,
      pathJson: pathJson ?? this.pathJson,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      prompt: prompt ?? this.prompt,
      optionsJson: optionsJson ?? this.optionsJson,
      correctIndex: correctIndex ?? this.correctIndex,
      explanation: explanation ?? this.explanation,
      version: version ?? this.version,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      bookmarkFolder: bookmarkFolder ?? this.bookmarkFolder,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (nodeLevel.present) {
      map['node_level'] = Variable<String>(nodeLevel.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (pathJson.present) {
      map['path_json'] = Variable<String>(pathJson.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (correctIndex.present) {
      map['correct_index'] = Variable<int>(correctIndex.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (bookmarkFolder.present) {
      map['bookmark_folder'] = Variable<String>(bookmarkFolder.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('nodeId: $nodeId, ')
          ..write('nodeLevel: $nodeLevel, ')
          ..write('topicId: $topicId, ')
          ..write('pathJson: $pathJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('status: $status, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('explanation: $explanation, ')
          ..write('version: $version, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('bookmarkFolder: $bookmarkFolder, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptsTable extends Attempts with TableInfo<$AttemptsTable, Attempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
      'question_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES questions (id)'));
  static const VerificationMeta _selectedIndexMeta =
      const VerificationMeta('selectedIndex');
  @override
  late final GeneratedColumn<int> selectedIndex = GeneratedColumn<int>(
      'selected_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isCorrectMeta =
      const VerificationMeta('isCorrect');
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
      'is_correct', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_correct" IN (0, 1))'));
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
      'mode', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timeTakenSecMeta =
      const VerificationMeta('timeTakenSec');
  @override
  late final GeneratedColumn<int> timeTakenSec = GeneratedColumn<int>(
      'time_taken_sec', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _attemptedAtMeta =
      const VerificationMeta('attemptedAt');
  @override
  late final GeneratedColumn<DateTime> attemptedAt = GeneratedColumn<DateTime>(
      'attempted_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        questionId,
        selectedIndex,
        isCorrect,
        mode,
        timeTakenSec,
        attemptedAt,
        isSynced
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(Insertable<Attempt> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('selected_index')) {
      context.handle(
          _selectedIndexMeta,
          selectedIndex.isAcceptableOrUnknown(
              data['selected_index']!, _selectedIndexMeta));
    } else if (isInserting) {
      context.missing(_selectedIndexMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(_isCorrectMeta,
          isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta));
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
          _modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('time_taken_sec')) {
      context.handle(
          _timeTakenSecMeta,
          timeTakenSec.isAcceptableOrUnknown(
              data['time_taken_sec']!, _timeTakenSecMeta));
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
          _attemptedAtMeta,
          attemptedAt.isAcceptableOrUnknown(
              data['attempted_at']!, _attemptedAtMeta));
    } else if (isInserting) {
      context.missing(_attemptedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attempt(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}question_id'])!,
      selectedIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}selected_index'])!,
      isCorrect: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_correct'])!,
      mode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      timeTakenSec: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}time_taken_sec'])!,
      attemptedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}attempted_at'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class Attempt extends DataClass implements Insertable<Attempt> {
  final String id;
  final String questionId;
  final int selectedIndex;
  final bool isCorrect;
  final String mode;
  final int timeTakenSec;
  final DateTime attemptedAt;
  final bool isSynced;
  const Attempt(
      {required this.id,
      required this.questionId,
      required this.selectedIndex,
      required this.isCorrect,
      required this.mode,
      required this.timeTakenSec,
      required this.attemptedAt,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['selected_index'] = Variable<int>(selectedIndex);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['mode'] = Variable<String>(mode);
    map['time_taken_sec'] = Variable<int>(timeTakenSec);
    map['attempted_at'] = Variable<DateTime>(attemptedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      id: Value(id),
      questionId: Value(questionId),
      selectedIndex: Value(selectedIndex),
      isCorrect: Value(isCorrect),
      mode: Value(mode),
      timeTakenSec: Value(timeTakenSec),
      attemptedAt: Value(attemptedAt),
      isSynced: Value(isSynced),
    );
  }

  factory Attempt.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attempt(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      selectedIndex: serializer.fromJson<int>(json['selectedIndex']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      mode: serializer.fromJson<String>(json['mode']),
      timeTakenSec: serializer.fromJson<int>(json['timeTakenSec']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'selectedIndex': serializer.toJson<int>(selectedIndex),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'mode': serializer.toJson<String>(mode),
      'timeTakenSec': serializer.toJson<int>(timeTakenSec),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  Attempt copyWith(
          {String? id,
          String? questionId,
          int? selectedIndex,
          bool? isCorrect,
          String? mode,
          int? timeTakenSec,
          DateTime? attemptedAt,
          bool? isSynced}) =>
      Attempt(
        id: id ?? this.id,
        questionId: questionId ?? this.questionId,
        selectedIndex: selectedIndex ?? this.selectedIndex,
        isCorrect: isCorrect ?? this.isCorrect,
        mode: mode ?? this.mode,
        timeTakenSec: timeTakenSec ?? this.timeTakenSec,
        attemptedAt: attemptedAt ?? this.attemptedAt,
        isSynced: isSynced ?? this.isSynced,
      );
  Attempt copyWithCompanion(AttemptsCompanion data) {
    return Attempt(
      id: data.id.present ? data.id.value : this.id,
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      selectedIndex: data.selectedIndex.present
          ? data.selectedIndex.value
          : this.selectedIndex,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      mode: data.mode.present ? data.mode.value : this.mode,
      timeTakenSec: data.timeTakenSec.present
          ? data.timeTakenSec.value
          : this.timeTakenSec,
      attemptedAt:
          data.attemptedAt.present ? data.attemptedAt.value : this.attemptedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attempt(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('selectedIndex: $selectedIndex, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('mode: $mode, ')
          ..write('timeTakenSec: $timeTakenSec, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questionId, selectedIndex, isCorrect,
      mode, timeTakenSec, attemptedAt, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attempt &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.selectedIndex == this.selectedIndex &&
          other.isCorrect == this.isCorrect &&
          other.mode == this.mode &&
          other.timeTakenSec == this.timeTakenSec &&
          other.attemptedAt == this.attemptedAt &&
          other.isSynced == this.isSynced);
}

class AttemptsCompanion extends UpdateCompanion<Attempt> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<int> selectedIndex;
  final Value<bool> isCorrect;
  final Value<String> mode;
  final Value<int> timeTakenSec;
  final Value<DateTime> attemptedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const AttemptsCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.selectedIndex = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.mode = const Value.absent(),
    this.timeTakenSec = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptsCompanion.insert({
    required String id,
    required String questionId,
    required int selectedIndex,
    required bool isCorrect,
    required String mode,
    this.timeTakenSec = const Value.absent(),
    required DateTime attemptedAt,
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        questionId = Value(questionId),
        selectedIndex = Value(selectedIndex),
        isCorrect = Value(isCorrect),
        mode = Value(mode),
        attemptedAt = Value(attemptedAt);
  static Insertable<Attempt> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<int>? selectedIndex,
    Expression<bool>? isCorrect,
    Expression<String>? mode,
    Expression<int>? timeTakenSec,
    Expression<DateTime>? attemptedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (selectedIndex != null) 'selected_index': selectedIndex,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (mode != null) 'mode': mode,
      if (timeTakenSec != null) 'time_taken_sec': timeTakenSec,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptsCompanion copyWith(
      {Value<String>? id,
      Value<String>? questionId,
      Value<int>? selectedIndex,
      Value<bool>? isCorrect,
      Value<String>? mode,
      Value<int>? timeTakenSec,
      Value<DateTime>? attemptedAt,
      Value<bool>? isSynced,
      Value<int>? rowid}) {
    return AttemptsCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      isCorrect: isCorrect ?? this.isCorrect,
      mode: mode ?? this.mode,
      timeTakenSec: timeTakenSec ?? this.timeTakenSec,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (selectedIndex.present) {
      map['selected_index'] = Variable<int>(selectedIndex.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (timeTakenSec.present) {
      map['time_taken_sec'] = Variable<int>(timeTakenSec.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<DateTime>(attemptedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('selectedIndex: $selectedIndex, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('mode: $mode, ')
          ..write('timeTakenSec: $timeTakenSec, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VideosTable extends Videos with TableInfo<$VideosTable, Video> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nodeIdMeta = const VerificationMeta('nodeId');
  @override
  late final GeneratedColumn<String> nodeId = GeneratedColumn<String>(
      'node_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _videoUrlMeta =
      const VerificationMeta('videoUrl');
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
      'video_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _durationSecMeta =
      const VerificationMeta('durationSec');
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
      'duration_sec', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastPositionSecMeta =
      const VerificationMeta('lastPositionSec');
  @override
  late final GeneratedColumn<int> lastPositionSec = GeneratedColumn<int>(
      'last_position_sec', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesJsonMeta =
      const VerificationMeta('notesJson');
  @override
  late final GeneratedColumn<String> notesJson = GeneratedColumn<String>(
      'notes_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        nodeId,
        videoUrl,
        durationSec,
        lastPositionSec,
        notesJson,
        updatedAtMs
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'videos';
  @override
  VerificationContext validateIntegrity(Insertable<Video> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('node_id')) {
      context.handle(_nodeIdMeta,
          nodeId.isAcceptableOrUnknown(data['node_id']!, _nodeIdMeta));
    } else if (isInserting) {
      context.missing(_nodeIdMeta);
    }
    if (data.containsKey('video_url')) {
      context.handle(_videoUrlMeta,
          videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta));
    } else if (isInserting) {
      context.missing(_videoUrlMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
          _durationSecMeta,
          durationSec.isAcceptableOrUnknown(
              data['duration_sec']!, _durationSecMeta));
    }
    if (data.containsKey('last_position_sec')) {
      context.handle(
          _lastPositionSecMeta,
          lastPositionSec.isAcceptableOrUnknown(
              data['last_position_sec']!, _lastPositionSecMeta));
    }
    if (data.containsKey('notes_json')) {
      context.handle(_notesJsonMeta,
          notesJson.isAcceptableOrUnknown(data['notes_json']!, _notesJsonMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Video map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Video(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      nodeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}node_id'])!,
      videoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}video_url'])!,
      durationSec: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_sec'])!,
      lastPositionSec: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_position_sec'])!,
      notesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes_json'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $VideosTable createAlias(String alias) {
    return $VideosTable(attachedDatabase, alias);
  }
}

class Video extends DataClass implements Insertable<Video> {
  final String id;
  final String title;
  final String nodeId;
  final String videoUrl;
  final int durationSec;
  final int lastPositionSec;
  final String notesJson;
  final int updatedAtMs;
  const Video(
      {required this.id,
      required this.title,
      required this.nodeId,
      required this.videoUrl,
      required this.durationSec,
      required this.lastPositionSec,
      required this.notesJson,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['node_id'] = Variable<String>(nodeId);
    map['video_url'] = Variable<String>(videoUrl);
    map['duration_sec'] = Variable<int>(durationSec);
    map['last_position_sec'] = Variable<int>(lastPositionSec);
    map['notes_json'] = Variable<String>(notesJson);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  VideosCompanion toCompanion(bool nullToAbsent) {
    return VideosCompanion(
      id: Value(id),
      title: Value(title),
      nodeId: Value(nodeId),
      videoUrl: Value(videoUrl),
      durationSec: Value(durationSec),
      lastPositionSec: Value(lastPositionSec),
      notesJson: Value(notesJson),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory Video.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Video(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      nodeId: serializer.fromJson<String>(json['nodeId']),
      videoUrl: serializer.fromJson<String>(json['videoUrl']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      lastPositionSec: serializer.fromJson<int>(json['lastPositionSec']),
      notesJson: serializer.fromJson<String>(json['notesJson']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'nodeId': serializer.toJson<String>(nodeId),
      'videoUrl': serializer.toJson<String>(videoUrl),
      'durationSec': serializer.toJson<int>(durationSec),
      'lastPositionSec': serializer.toJson<int>(lastPositionSec),
      'notesJson': serializer.toJson<String>(notesJson),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  Video copyWith(
          {String? id,
          String? title,
          String? nodeId,
          String? videoUrl,
          int? durationSec,
          int? lastPositionSec,
          String? notesJson,
          int? updatedAtMs}) =>
      Video(
        id: id ?? this.id,
        title: title ?? this.title,
        nodeId: nodeId ?? this.nodeId,
        videoUrl: videoUrl ?? this.videoUrl,
        durationSec: durationSec ?? this.durationSec,
        lastPositionSec: lastPositionSec ?? this.lastPositionSec,
        notesJson: notesJson ?? this.notesJson,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  Video copyWithCompanion(VideosCompanion data) {
    return Video(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      nodeId: data.nodeId.present ? data.nodeId.value : this.nodeId,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      durationSec:
          data.durationSec.present ? data.durationSec.value : this.durationSec,
      lastPositionSec: data.lastPositionSec.present
          ? data.lastPositionSec.value
          : this.lastPositionSec,
      notesJson: data.notesJson.present ? data.notesJson.value : this.notesJson,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Video(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('nodeId: $nodeId, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('durationSec: $durationSec, ')
          ..write('lastPositionSec: $lastPositionSec, ')
          ..write('notesJson: $notesJson, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, nodeId, videoUrl, durationSec,
      lastPositionSec, notesJson, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Video &&
          other.id == this.id &&
          other.title == this.title &&
          other.nodeId == this.nodeId &&
          other.videoUrl == this.videoUrl &&
          other.durationSec == this.durationSec &&
          other.lastPositionSec == this.lastPositionSec &&
          other.notesJson == this.notesJson &&
          other.updatedAtMs == this.updatedAtMs);
}

class VideosCompanion extends UpdateCompanion<Video> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> nodeId;
  final Value<String> videoUrl;
  final Value<int> durationSec;
  final Value<int> lastPositionSec;
  final Value<String> notesJson;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const VideosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.nodeId = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.lastPositionSec = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideosCompanion.insert({
    required String id,
    required String title,
    required String nodeId,
    required String videoUrl,
    this.durationSec = const Value.absent(),
    this.lastPositionSec = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        nodeId = Value(nodeId),
        videoUrl = Value(videoUrl);
  static Insertable<Video> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? nodeId,
    Expression<String>? videoUrl,
    Expression<int>? durationSec,
    Expression<int>? lastPositionSec,
    Expression<String>? notesJson,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (nodeId != null) 'node_id': nodeId,
      if (videoUrl != null) 'video_url': videoUrl,
      if (durationSec != null) 'duration_sec': durationSec,
      if (lastPositionSec != null) 'last_position_sec': lastPositionSec,
      if (notesJson != null) 'notes_json': notesJson,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideosCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? nodeId,
      Value<String>? videoUrl,
      Value<int>? durationSec,
      Value<int>? lastPositionSec,
      Value<String>? notesJson,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return VideosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      nodeId: nodeId ?? this.nodeId,
      videoUrl: videoUrl ?? this.videoUrl,
      durationSec: durationSec ?? this.durationSec,
      lastPositionSec: lastPositionSec ?? this.lastPositionSec,
      notesJson: notesJson ?? this.notesJson,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (nodeId.present) {
      map['node_id'] = Variable<String>(nodeId.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (lastPositionSec.present) {
      map['last_position_sec'] = Variable<int>(lastPositionSec.value);
    }
    if (notesJson.present) {
      map['notes_json'] = Variable<String>(notesJson.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('nodeId: $nodeId, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('durationSec: $durationSec, ')
          ..write('lastPositionSec: $lastPositionSec, ')
          ..write('notesJson: $notesJson, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MistakeEntriesTable extends MistakeEntries
    with TableInfo<$MistakeEntriesTable, MistakeEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MistakeEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta =
      const VerificationMeta('questionId');
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
      'question_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES questions (id)'));
  static const VerificationMeta _wrongCountMeta =
      const VerificationMeta('wrongCount');
  @override
  late final GeneratedColumn<int> wrongCount = GeneratedColumn<int>(
      'wrong_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _consecutiveCorrectMeta =
      const VerificationMeta('consecutiveCorrect');
  @override
  late final GeneratedColumn<int> consecutiveCorrect = GeneratedColumn<int>(
      'consecutive_correct', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _intervalDaysMeta =
      const VerificationMeta('intervalDays');
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
      'interval_days', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _nextReviewAtMeta =
      const VerificationMeta('nextReviewAt');
  @override
  late final GeneratedColumn<DateTime> nextReviewAt = GeneratedColumn<DateTime>(
      'next_review_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _resolvedMeta =
      const VerificationMeta('resolved');
  @override
  late final GeneratedColumn<bool> resolved = GeneratedColumn<bool>(
      'resolved', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("resolved" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        questionId,
        wrongCount,
        consecutiveCorrect,
        intervalDays,
        nextReviewAt,
        resolved
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mistake_entries';
  @override
  VerificationContext validateIntegrity(Insertable<MistakeEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
          _questionIdMeta,
          questionId.isAcceptableOrUnknown(
              data['question_id']!, _questionIdMeta));
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('wrong_count')) {
      context.handle(
          _wrongCountMeta,
          wrongCount.isAcceptableOrUnknown(
              data['wrong_count']!, _wrongCountMeta));
    }
    if (data.containsKey('consecutive_correct')) {
      context.handle(
          _consecutiveCorrectMeta,
          consecutiveCorrect.isAcceptableOrUnknown(
              data['consecutive_correct']!, _consecutiveCorrectMeta));
    }
    if (data.containsKey('interval_days')) {
      context.handle(
          _intervalDaysMeta,
          intervalDays.isAcceptableOrUnknown(
              data['interval_days']!, _intervalDaysMeta));
    }
    if (data.containsKey('next_review_at')) {
      context.handle(
          _nextReviewAtMeta,
          nextReviewAt.isAcceptableOrUnknown(
              data['next_review_at']!, _nextReviewAtMeta));
    } else if (isInserting) {
      context.missing(_nextReviewAtMeta);
    }
    if (data.containsKey('resolved')) {
      context.handle(_resolvedMeta,
          resolved.isAcceptableOrUnknown(data['resolved']!, _resolvedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  MistakeEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MistakeEntry(
      questionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}question_id'])!,
      wrongCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}wrong_count'])!,
      consecutiveCorrect: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_correct'])!,
      intervalDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}interval_days'])!,
      nextReviewAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}next_review_at'])!,
      resolved: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}resolved'])!,
    );
  }

  @override
  $MistakeEntriesTable createAlias(String alias) {
    return $MistakeEntriesTable(attachedDatabase, alias);
  }
}

class MistakeEntry extends DataClass implements Insertable<MistakeEntry> {
  final String questionId;
  final int wrongCount;
  final int consecutiveCorrect;
  final int intervalDays;
  final DateTime nextReviewAt;
  final bool resolved;
  const MistakeEntry(
      {required this.questionId,
      required this.wrongCount,
      required this.consecutiveCorrect,
      required this.intervalDays,
      required this.nextReviewAt,
      required this.resolved});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['wrong_count'] = Variable<int>(wrongCount);
    map['consecutive_correct'] = Variable<int>(consecutiveCorrect);
    map['interval_days'] = Variable<int>(intervalDays);
    map['next_review_at'] = Variable<DateTime>(nextReviewAt);
    map['resolved'] = Variable<bool>(resolved);
    return map;
  }

  MistakeEntriesCompanion toCompanion(bool nullToAbsent) {
    return MistakeEntriesCompanion(
      questionId: Value(questionId),
      wrongCount: Value(wrongCount),
      consecutiveCorrect: Value(consecutiveCorrect),
      intervalDays: Value(intervalDays),
      nextReviewAt: Value(nextReviewAt),
      resolved: Value(resolved),
    );
  }

  factory MistakeEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MistakeEntry(
      questionId: serializer.fromJson<String>(json['questionId']),
      wrongCount: serializer.fromJson<int>(json['wrongCount']),
      consecutiveCorrect: serializer.fromJson<int>(json['consecutiveCorrect']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      nextReviewAt: serializer.fromJson<DateTime>(json['nextReviewAt']),
      resolved: serializer.fromJson<bool>(json['resolved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<String>(questionId),
      'wrongCount': serializer.toJson<int>(wrongCount),
      'consecutiveCorrect': serializer.toJson<int>(consecutiveCorrect),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'nextReviewAt': serializer.toJson<DateTime>(nextReviewAt),
      'resolved': serializer.toJson<bool>(resolved),
    };
  }

  MistakeEntry copyWith(
          {String? questionId,
          int? wrongCount,
          int? consecutiveCorrect,
          int? intervalDays,
          DateTime? nextReviewAt,
          bool? resolved}) =>
      MistakeEntry(
        questionId: questionId ?? this.questionId,
        wrongCount: wrongCount ?? this.wrongCount,
        consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
        intervalDays: intervalDays ?? this.intervalDays,
        nextReviewAt: nextReviewAt ?? this.nextReviewAt,
        resolved: resolved ?? this.resolved,
      );
  MistakeEntry copyWithCompanion(MistakeEntriesCompanion data) {
    return MistakeEntry(
      questionId:
          data.questionId.present ? data.questionId.value : this.questionId,
      wrongCount:
          data.wrongCount.present ? data.wrongCount.value : this.wrongCount,
      consecutiveCorrect: data.consecutiveCorrect.present
          ? data.consecutiveCorrect.value
          : this.consecutiveCorrect,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      nextReviewAt: data.nextReviewAt.present
          ? data.nextReviewAt.value
          : this.nextReviewAt,
      resolved: data.resolved.present ? data.resolved.value : this.resolved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MistakeEntry(')
          ..write('questionId: $questionId, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('resolved: $resolved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, wrongCount, consecutiveCorrect,
      intervalDays, nextReviewAt, resolved);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MistakeEntry &&
          other.questionId == this.questionId &&
          other.wrongCount == this.wrongCount &&
          other.consecutiveCorrect == this.consecutiveCorrect &&
          other.intervalDays == this.intervalDays &&
          other.nextReviewAt == this.nextReviewAt &&
          other.resolved == this.resolved);
}

class MistakeEntriesCompanion extends UpdateCompanion<MistakeEntry> {
  final Value<String> questionId;
  final Value<int> wrongCount;
  final Value<int> consecutiveCorrect;
  final Value<int> intervalDays;
  final Value<DateTime> nextReviewAt;
  final Value<bool> resolved;
  final Value<int> rowid;
  const MistakeEntriesCompanion({
    this.questionId = const Value.absent(),
    this.wrongCount = const Value.absent(),
    this.consecutiveCorrect = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextReviewAt = const Value.absent(),
    this.resolved = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MistakeEntriesCompanion.insert({
    required String questionId,
    this.wrongCount = const Value.absent(),
    this.consecutiveCorrect = const Value.absent(),
    this.intervalDays = const Value.absent(),
    required DateTime nextReviewAt,
    this.resolved = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : questionId = Value(questionId),
        nextReviewAt = Value(nextReviewAt);
  static Insertable<MistakeEntry> custom({
    Expression<String>? questionId,
    Expression<int>? wrongCount,
    Expression<int>? consecutiveCorrect,
    Expression<int>? intervalDays,
    Expression<DateTime>? nextReviewAt,
    Expression<bool>? resolved,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (wrongCount != null) 'wrong_count': wrongCount,
      if (consecutiveCorrect != null) 'consecutive_correct': consecutiveCorrect,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (nextReviewAt != null) 'next_review_at': nextReviewAt,
      if (resolved != null) 'resolved': resolved,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MistakeEntriesCompanion copyWith(
      {Value<String>? questionId,
      Value<int>? wrongCount,
      Value<int>? consecutiveCorrect,
      Value<int>? intervalDays,
      Value<DateTime>? nextReviewAt,
      Value<bool>? resolved,
      Value<int>? rowid}) {
    return MistakeEntriesCompanion(
      questionId: questionId ?? this.questionId,
      wrongCount: wrongCount ?? this.wrongCount,
      consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
      intervalDays: intervalDays ?? this.intervalDays,
      nextReviewAt: nextReviewAt ?? this.nextReviewAt,
      resolved: resolved ?? this.resolved,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (wrongCount.present) {
      map['wrong_count'] = Variable<int>(wrongCount.value);
    }
    if (consecutiveCorrect.present) {
      map['consecutive_correct'] = Variable<int>(consecutiveCorrect.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (nextReviewAt.present) {
      map['next_review_at'] = Variable<DateTime>(nextReviewAt.value);
    }
    if (resolved.present) {
      map['resolved'] = Variable<bool>(resolved.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MistakeEntriesCompanion(')
          ..write('questionId: $questionId, ')
          ..write('wrongCount: $wrongCount, ')
          ..write('consecutiveCorrect: $consecutiveCorrect, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextReviewAt: $nextReviewAt, ')
          ..write('resolved: $resolved, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomMcqsTable extends CustomMcqs
    with TableInfo<$CustomMcqsTable, CustomMcq> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomMcqsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deckNameMeta =
      const VerificationMeta('deckName');
  @override
  late final GeneratedColumn<String> deckName = GeneratedColumn<String>(
      'deck_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subjectMeta =
      const VerificationMeta('subject');
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
      'subject', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
      'prompt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _optionsJsonMeta =
      const VerificationMeta('optionsJson');
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
      'options_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _correctIndexMeta =
      const VerificationMeta('correctIndex');
  @override
  late final GeneratedColumn<int> correctIndex = GeneratedColumn<int>(
      'correct_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _memoryTrickMeta =
      const VerificationMeta('memoryTrick');
  @override
  late final GeneratedColumn<String> memoryTrick = GeneratedColumn<String>(
      'memory_trick', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _localPhotoPathMeta =
      const VerificationMeta('localPhotoPath');
  @override
  late final GeneratedColumn<String> localPhotoPath = GeneratedColumn<String>(
      'local_photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _remotePhotoUrlMeta =
      const VerificationMeta('remotePhotoUrl');
  @override
  late final GeneratedColumn<String> remotePhotoUrl = GeneratedColumn<String>(
      'remote_photo_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        deckName,
        subject,
        prompt,
        optionsJson,
        correctIndex,
        memoryTrick,
        localPhotoPath,
        remotePhotoUrl,
        updatedAt,
        isSynced
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_mcqs';
  @override
  VerificationContext validateIntegrity(Insertable<CustomMcq> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_name')) {
      context.handle(_deckNameMeta,
          deckName.isAcceptableOrUnknown(data['deck_name']!, _deckNameMeta));
    } else if (isInserting) {
      context.missing(_deckNameMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(_subjectMeta,
          subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta));
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('prompt')) {
      context.handle(_promptMeta,
          prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta));
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
          _optionsJsonMeta,
          optionsJson.isAcceptableOrUnknown(
              data['options_json']!, _optionsJsonMeta));
    } else if (isInserting) {
      context.missing(_optionsJsonMeta);
    }
    if (data.containsKey('correct_index')) {
      context.handle(
          _correctIndexMeta,
          correctIndex.isAcceptableOrUnknown(
              data['correct_index']!, _correctIndexMeta));
    } else if (isInserting) {
      context.missing(_correctIndexMeta);
    }
    if (data.containsKey('memory_trick')) {
      context.handle(
          _memoryTrickMeta,
          memoryTrick.isAcceptableOrUnknown(
              data['memory_trick']!, _memoryTrickMeta));
    }
    if (data.containsKey('local_photo_path')) {
      context.handle(
          _localPhotoPathMeta,
          localPhotoPath.isAcceptableOrUnknown(
              data['local_photo_path']!, _localPhotoPathMeta));
    }
    if (data.containsKey('remote_photo_url')) {
      context.handle(
          _remotePhotoUrlMeta,
          remotePhotoUrl.isAcceptableOrUnknown(
              data['remote_photo_url']!, _remotePhotoUrlMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomMcq map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomMcq(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      deckName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deck_name'])!,
      subject: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subject'])!,
      prompt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prompt'])!,
      optionsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}options_json'])!,
      correctIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_index'])!,
      memoryTrick: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memory_trick']),
      localPhotoPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}local_photo_path']),
      remotePhotoUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}remote_photo_url']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $CustomMcqsTable createAlias(String alias) {
    return $CustomMcqsTable(attachedDatabase, alias);
  }
}

class CustomMcq extends DataClass implements Insertable<CustomMcq> {
  final String id;
  final String deckName;
  final String subject;
  final String prompt;
  final String optionsJson;
  final int correctIndex;
  final String? memoryTrick;
  final String? localPhotoPath;
  final String? remotePhotoUrl;
  final DateTime updatedAt;
  final bool isSynced;
  const CustomMcq(
      {required this.id,
      required this.deckName,
      required this.subject,
      required this.prompt,
      required this.optionsJson,
      required this.correctIndex,
      this.memoryTrick,
      this.localPhotoPath,
      this.remotePhotoUrl,
      required this.updatedAt,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_name'] = Variable<String>(deckName);
    map['subject'] = Variable<String>(subject);
    map['prompt'] = Variable<String>(prompt);
    map['options_json'] = Variable<String>(optionsJson);
    map['correct_index'] = Variable<int>(correctIndex);
    if (!nullToAbsent || memoryTrick != null) {
      map['memory_trick'] = Variable<String>(memoryTrick);
    }
    if (!nullToAbsent || localPhotoPath != null) {
      map['local_photo_path'] = Variable<String>(localPhotoPath);
    }
    if (!nullToAbsent || remotePhotoUrl != null) {
      map['remote_photo_url'] = Variable<String>(remotePhotoUrl);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  CustomMcqsCompanion toCompanion(bool nullToAbsent) {
    return CustomMcqsCompanion(
      id: Value(id),
      deckName: Value(deckName),
      subject: Value(subject),
      prompt: Value(prompt),
      optionsJson: Value(optionsJson),
      correctIndex: Value(correctIndex),
      memoryTrick: memoryTrick == null && nullToAbsent
          ? const Value.absent()
          : Value(memoryTrick),
      localPhotoPath: localPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoPath),
      remotePhotoUrl: remotePhotoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remotePhotoUrl),
      updatedAt: Value(updatedAt),
      isSynced: Value(isSynced),
    );
  }

  factory CustomMcq.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomMcq(
      id: serializer.fromJson<String>(json['id']),
      deckName: serializer.fromJson<String>(json['deckName']),
      subject: serializer.fromJson<String>(json['subject']),
      prompt: serializer.fromJson<String>(json['prompt']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      correctIndex: serializer.fromJson<int>(json['correctIndex']),
      memoryTrick: serializer.fromJson<String?>(json['memoryTrick']),
      localPhotoPath: serializer.fromJson<String?>(json['localPhotoPath']),
      remotePhotoUrl: serializer.fromJson<String?>(json['remotePhotoUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckName': serializer.toJson<String>(deckName),
      'subject': serializer.toJson<String>(subject),
      'prompt': serializer.toJson<String>(prompt),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'correctIndex': serializer.toJson<int>(correctIndex),
      'memoryTrick': serializer.toJson<String?>(memoryTrick),
      'localPhotoPath': serializer.toJson<String?>(localPhotoPath),
      'remotePhotoUrl': serializer.toJson<String?>(remotePhotoUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  CustomMcq copyWith(
          {String? id,
          String? deckName,
          String? subject,
          String? prompt,
          String? optionsJson,
          int? correctIndex,
          Value<String?> memoryTrick = const Value.absent(),
          Value<String?> localPhotoPath = const Value.absent(),
          Value<String?> remotePhotoUrl = const Value.absent(),
          DateTime? updatedAt,
          bool? isSynced}) =>
      CustomMcq(
        id: id ?? this.id,
        deckName: deckName ?? this.deckName,
        subject: subject ?? this.subject,
        prompt: prompt ?? this.prompt,
        optionsJson: optionsJson ?? this.optionsJson,
        correctIndex: correctIndex ?? this.correctIndex,
        memoryTrick: memoryTrick.present ? memoryTrick.value : this.memoryTrick,
        localPhotoPath:
            localPhotoPath.present ? localPhotoPath.value : this.localPhotoPath,
        remotePhotoUrl:
            remotePhotoUrl.present ? remotePhotoUrl.value : this.remotePhotoUrl,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );
  CustomMcq copyWithCompanion(CustomMcqsCompanion data) {
    return CustomMcq(
      id: data.id.present ? data.id.value : this.id,
      deckName: data.deckName.present ? data.deckName.value : this.deckName,
      subject: data.subject.present ? data.subject.value : this.subject,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      optionsJson:
          data.optionsJson.present ? data.optionsJson.value : this.optionsJson,
      correctIndex: data.correctIndex.present
          ? data.correctIndex.value
          : this.correctIndex,
      memoryTrick:
          data.memoryTrick.present ? data.memoryTrick.value : this.memoryTrick,
      localPhotoPath: data.localPhotoPath.present
          ? data.localPhotoPath.value
          : this.localPhotoPath,
      remotePhotoUrl: data.remotePhotoUrl.present
          ? data.remotePhotoUrl.value
          : this.remotePhotoUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomMcq(')
          ..write('id: $id, ')
          ..write('deckName: $deckName, ')
          ..write('subject: $subject, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('memoryTrick: $memoryTrick, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('remotePhotoUrl: $remotePhotoUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      deckName,
      subject,
      prompt,
      optionsJson,
      correctIndex,
      memoryTrick,
      localPhotoPath,
      remotePhotoUrl,
      updatedAt,
      isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomMcq &&
          other.id == this.id &&
          other.deckName == this.deckName &&
          other.subject == this.subject &&
          other.prompt == this.prompt &&
          other.optionsJson == this.optionsJson &&
          other.correctIndex == this.correctIndex &&
          other.memoryTrick == this.memoryTrick &&
          other.localPhotoPath == this.localPhotoPath &&
          other.remotePhotoUrl == this.remotePhotoUrl &&
          other.updatedAt == this.updatedAt &&
          other.isSynced == this.isSynced);
}

class CustomMcqsCompanion extends UpdateCompanion<CustomMcq> {
  final Value<String> id;
  final Value<String> deckName;
  final Value<String> subject;
  final Value<String> prompt;
  final Value<String> optionsJson;
  final Value<int> correctIndex;
  final Value<String?> memoryTrick;
  final Value<String?> localPhotoPath;
  final Value<String?> remotePhotoUrl;
  final Value<DateTime> updatedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const CustomMcqsCompanion({
    this.id = const Value.absent(),
    this.deckName = const Value.absent(),
    this.subject = const Value.absent(),
    this.prompt = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.correctIndex = const Value.absent(),
    this.memoryTrick = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.remotePhotoUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomMcqsCompanion.insert({
    required String id,
    required String deckName,
    required String subject,
    required String prompt,
    required String optionsJson,
    required int correctIndex,
    this.memoryTrick = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.remotePhotoUrl = const Value.absent(),
    required DateTime updatedAt,
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        deckName = Value(deckName),
        subject = Value(subject),
        prompt = Value(prompt),
        optionsJson = Value(optionsJson),
        correctIndex = Value(correctIndex),
        updatedAt = Value(updatedAt);
  static Insertable<CustomMcq> custom({
    Expression<String>? id,
    Expression<String>? deckName,
    Expression<String>? subject,
    Expression<String>? prompt,
    Expression<String>? optionsJson,
    Expression<int>? correctIndex,
    Expression<String>? memoryTrick,
    Expression<String>? localPhotoPath,
    Expression<String>? remotePhotoUrl,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckName != null) 'deck_name': deckName,
      if (subject != null) 'subject': subject,
      if (prompt != null) 'prompt': prompt,
      if (optionsJson != null) 'options_json': optionsJson,
      if (correctIndex != null) 'correct_index': correctIndex,
      if (memoryTrick != null) 'memory_trick': memoryTrick,
      if (localPhotoPath != null) 'local_photo_path': localPhotoPath,
      if (remotePhotoUrl != null) 'remote_photo_url': remotePhotoUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomMcqsCompanion copyWith(
      {Value<String>? id,
      Value<String>? deckName,
      Value<String>? subject,
      Value<String>? prompt,
      Value<String>? optionsJson,
      Value<int>? correctIndex,
      Value<String?>? memoryTrick,
      Value<String?>? localPhotoPath,
      Value<String?>? remotePhotoUrl,
      Value<DateTime>? updatedAt,
      Value<bool>? isSynced,
      Value<int>? rowid}) {
    return CustomMcqsCompanion(
      id: id ?? this.id,
      deckName: deckName ?? this.deckName,
      subject: subject ?? this.subject,
      prompt: prompt ?? this.prompt,
      optionsJson: optionsJson ?? this.optionsJson,
      correctIndex: correctIndex ?? this.correctIndex,
      memoryTrick: memoryTrick ?? this.memoryTrick,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      remotePhotoUrl: remotePhotoUrl ?? this.remotePhotoUrl,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckName.present) {
      map['deck_name'] = Variable<String>(deckName.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (correctIndex.present) {
      map['correct_index'] = Variable<int>(correctIndex.value);
    }
    if (memoryTrick.present) {
      map['memory_trick'] = Variable<String>(memoryTrick.value);
    }
    if (localPhotoPath.present) {
      map['local_photo_path'] = Variable<String>(localPhotoPath.value);
    }
    if (remotePhotoUrl.present) {
      map['remote_photo_url'] = Variable<String>(remotePhotoUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomMcqsCompanion(')
          ..write('id: $id, ')
          ..write('deckName: $deckName, ')
          ..write('subject: $subject, ')
          ..write('prompt: $prompt, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('correctIndex: $correctIndex, ')
          ..write('memoryTrick: $memoryTrick, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('remotePhotoUrl: $remotePhotoUrl, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyBlocksTable extends StudyBlocks
    with TableInfo<$StudyBlocksTable, StudyBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionTypeMeta =
      const VerificationMeta('actionType');
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
      'action_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionTargetIdMeta =
      const VerificationMeta('actionTargetId');
  @override
  late final GeneratedColumn<String> actionTargetId = GeneratedColumn<String>(
      'action_target_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startAtMeta =
      const VerificationMeta('startAt');
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
      'start_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<DateTime> endAt = GeneratedColumn<DateTime>(
      'end_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isCompletedMeta =
      const VerificationMeta('isCompleted');
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
      'is_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isSyncedMeta =
      const VerificationMeta('isSynced');
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
      'is_synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        actionType,
        actionTargetId,
        startAt,
        endAt,
        isCompleted,
        updatedAt,
        isSynced
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_blocks';
  @override
  VerificationContext validateIntegrity(Insertable<StudyBlock> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
          _actionTypeMeta,
          actionType.isAcceptableOrUnknown(
              data['action_type']!, _actionTypeMeta));
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('action_target_id')) {
      context.handle(
          _actionTargetIdMeta,
          actionTargetId.isAcceptableOrUnknown(
              data['action_target_id']!, _actionTargetIdMeta));
    } else if (isInserting) {
      context.missing(_actionTargetIdMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(_startAtMeta,
          startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta));
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
          _endAtMeta, endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta));
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
          _isCompletedMeta,
          isCompleted.isAcceptableOrUnknown(
              data['is_completed']!, _isCompletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(_isSyncedMeta,
          isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyBlock(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      actionType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_type'])!,
      actionTargetId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}action_target_id'])!,
      startAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_at'])!,
      endAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_at'])!,
      isCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_completed'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      isSynced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_synced'])!,
    );
  }

  @override
  $StudyBlocksTable createAlias(String alias) {
    return $StudyBlocksTable(attachedDatabase, alias);
  }
}

class StudyBlock extends DataClass implements Insertable<StudyBlock> {
  final String id;
  final String title;
  final String actionType;
  final String actionTargetId;
  final DateTime startAt;
  final DateTime endAt;
  final bool isCompleted;
  final DateTime updatedAt;
  final bool isSynced;
  const StudyBlock(
      {required this.id,
      required this.title,
      required this.actionType,
      required this.actionTargetId,
      required this.startAt,
      required this.endAt,
      required this.isCompleted,
      required this.updatedAt,
      required this.isSynced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['action_type'] = Variable<String>(actionType);
    map['action_target_id'] = Variable<String>(actionTargetId);
    map['start_at'] = Variable<DateTime>(startAt);
    map['end_at'] = Variable<DateTime>(endAt);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  StudyBlocksCompanion toCompanion(bool nullToAbsent) {
    return StudyBlocksCompanion(
      id: Value(id),
      title: Value(title),
      actionType: Value(actionType),
      actionTargetId: Value(actionTargetId),
      startAt: Value(startAt),
      endAt: Value(endAt),
      isCompleted: Value(isCompleted),
      updatedAt: Value(updatedAt),
      isSynced: Value(isSynced),
    );
  }

  factory StudyBlock.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyBlock(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      actionType: serializer.fromJson<String>(json['actionType']),
      actionTargetId: serializer.fromJson<String>(json['actionTargetId']),
      startAt: serializer.fromJson<DateTime>(json['startAt']),
      endAt: serializer.fromJson<DateTime>(json['endAt']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'actionType': serializer.toJson<String>(actionType),
      'actionTargetId': serializer.toJson<String>(actionTargetId),
      'startAt': serializer.toJson<DateTime>(startAt),
      'endAt': serializer.toJson<DateTime>(endAt),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  StudyBlock copyWith(
          {String? id,
          String? title,
          String? actionType,
          String? actionTargetId,
          DateTime? startAt,
          DateTime? endAt,
          bool? isCompleted,
          DateTime? updatedAt,
          bool? isSynced}) =>
      StudyBlock(
        id: id ?? this.id,
        title: title ?? this.title,
        actionType: actionType ?? this.actionType,
        actionTargetId: actionTargetId ?? this.actionTargetId,
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        isCompleted: isCompleted ?? this.isCompleted,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );
  StudyBlock copyWithCompanion(StudyBlocksCompanion data) {
    return StudyBlock(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      actionType:
          data.actionType.present ? data.actionType.value : this.actionType,
      actionTargetId: data.actionTargetId.present
          ? data.actionTargetId.value
          : this.actionTargetId,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      isCompleted:
          data.isCompleted.present ? data.isCompleted.value : this.isCompleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyBlock(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('actionType: $actionType, ')
          ..write('actionTargetId: $actionTargetId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, actionType, actionTargetId,
      startAt, endAt, isCompleted, updatedAt, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyBlock &&
          other.id == this.id &&
          other.title == this.title &&
          other.actionType == this.actionType &&
          other.actionTargetId == this.actionTargetId &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.isCompleted == this.isCompleted &&
          other.updatedAt == this.updatedAt &&
          other.isSynced == this.isSynced);
}

class StudyBlocksCompanion extends UpdateCompanion<StudyBlock> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> actionType;
  final Value<String> actionTargetId;
  final Value<DateTime> startAt;
  final Value<DateTime> endAt;
  final Value<bool> isCompleted;
  final Value<DateTime> updatedAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const StudyBlocksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.actionType = const Value.absent(),
    this.actionTargetId = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyBlocksCompanion.insert({
    required String id,
    required String title,
    required String actionType,
    required String actionTargetId,
    required DateTime startAt,
    required DateTime endAt,
    this.isCompleted = const Value.absent(),
    required DateTime updatedAt,
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        actionType = Value(actionType),
        actionTargetId = Value(actionTargetId),
        startAt = Value(startAt),
        endAt = Value(endAt),
        updatedAt = Value(updatedAt);
  static Insertable<StudyBlock> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? actionType,
    Expression<String>? actionTargetId,
    Expression<DateTime>? startAt,
    Expression<DateTime>? endAt,
    Expression<bool>? isCompleted,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (actionType != null) 'action_type': actionType,
      if (actionTargetId != null) 'action_target_id': actionTargetId,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyBlocksCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? actionType,
      Value<String>? actionTargetId,
      Value<DateTime>? startAt,
      Value<DateTime>? endAt,
      Value<bool>? isCompleted,
      Value<DateTime>? updatedAt,
      Value<bool>? isSynced,
      Value<int>? rowid}) {
    return StudyBlocksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      actionType: actionType ?? this.actionType,
      actionTargetId: actionTargetId ?? this.actionTargetId,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      isCompleted: isCompleted ?? this.isCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (actionTargetId.present) {
      map['action_target_id'] = Variable<String>(actionTargetId.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<DateTime>(endAt.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyBlocksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('actionType: $actionType, ')
          ..write('actionTargetId: $actionTargetId, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueItemsTable extends SyncQueueItems
    with TableInfo<$SyncQueueItemsTable, SyncQueueItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueIdMeta =
      const VerificationMeta('queueId');
  @override
  late final GeneratedColumn<int> queueId = GeneratedColumn<int>(
      'queue_id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        queueId,
        entityType,
        entityId,
        operation,
        payloadJson,
        retryCount,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_items';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_id')) {
      context.handle(_queueIdMeta,
          queueId.isAcceptableOrUnknown(data['queue_id']!, _queueIdMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueId};
  @override
  SyncQueueItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueItem(
      queueId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}queue_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncQueueItemsTable createAlias(String alias) {
    return $SyncQueueItemsTable(attachedDatabase, alias);
  }
}

class SyncQueueItem extends DataClass implements Insertable<SyncQueueItem> {
  final int queueId;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;
  final int retryCount;
  final DateTime createdAt;
  const SyncQueueItem(
      {required this.queueId,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.payloadJson,
      required this.retryCount,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_id'] = Variable<int>(queueId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueItemsCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueItemsCompanion(
      queueId: Value(queueId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueItem(
      queueId: serializer.fromJson<int>(json['queueId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queueId': serializer.toJson<int>(queueId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueItem copyWith(
          {int? queueId,
          String? entityType,
          String? entityId,
          String? operation,
          String? payloadJson,
          int? retryCount,
          DateTime? createdAt}) =>
      SyncQueueItem(
        queueId: queueId ?? this.queueId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payloadJson: payloadJson ?? this.payloadJson,
        retryCount: retryCount ?? this.retryCount,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncQueueItem copyWithCompanion(SyncQueueItemsCompanion data) {
    return SyncQueueItem(
      queueId: data.queueId.present ? data.queueId.value : this.queueId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueItem(')
          ..write('queueId: $queueId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(queueId, entityType, entityId, operation,
      payloadJson, retryCount, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueItem &&
          other.queueId == this.queueId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt);
}

class SyncQueueItemsCompanion extends UpdateCompanion<SyncQueueItem> {
  final Value<int> queueId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<int> retryCount;
  final Value<DateTime> createdAt;
  const SyncQueueItemsCompanion({
    this.queueId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueItemsCompanion.insert({
    this.queueId = const Value.absent(),
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    this.retryCount = const Value.absent(),
    required DateTime createdAt,
  })  : entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payloadJson = Value(payloadJson),
        createdAt = Value(createdAt);
  static Insertable<SyncQueueItem> custom({
    Expression<int>? queueId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<int>? retryCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (queueId != null) 'queue_id': queueId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueItemsCompanion copyWith(
      {Value<int>? queueId,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? operation,
      Value<String>? payloadJson,
      Value<int>? retryCount,
      Value<DateTime>? createdAt}) {
    return SyncQueueItemsCompanion(
      queueId: queueId ?? this.queueId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueId.present) {
      map['queue_id'] = Variable<int>(queueId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueItemsCompanion(')
          ..write('queueId: $queueId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataEntriesTable extends SyncMetadataEntries
    with TableInfo<$SyncMetadataEntriesTable, SyncMetadataEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _channelMeta =
      const VerificationMeta('channel');
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
      'channel', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
      'cursor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [channel, lastSyncedAt, cursor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata_entries';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetadataEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('channel')) {
      context.handle(_channelMeta,
          channel.isAcceptableOrUnknown(data['channel']!, _channelMeta));
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('cursor')) {
      context.handle(_cursorMeta,
          cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {channel};
  @override
  SyncMetadataEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataEntry(
      channel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}channel'])!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
      cursor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cursor']),
    );
  }

  @override
  $SyncMetadataEntriesTable createAlias(String alias) {
    return $SyncMetadataEntriesTable(attachedDatabase, alias);
  }
}

class SyncMetadataEntry extends DataClass
    implements Insertable<SyncMetadataEntry> {
  final String channel;
  final DateTime? lastSyncedAt;
  final String? cursor;
  const SyncMetadataEntry(
      {required this.channel, this.lastSyncedAt, this.cursor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['channel'] = Variable<String>(channel);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<String>(cursor);
    }
    return map;
  }

  SyncMetadataEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataEntriesCompanion(
      channel: Value(channel),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      cursor:
          cursor == null && nullToAbsent ? const Value.absent() : Value(cursor),
    );
  }

  factory SyncMetadataEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataEntry(
      channel: serializer.fromJson<String>(json['channel']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      cursor: serializer.fromJson<String?>(json['cursor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'channel': serializer.toJson<String>(channel),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'cursor': serializer.toJson<String?>(cursor),
    };
  }

  SyncMetadataEntry copyWith(
          {String? channel,
          Value<DateTime?> lastSyncedAt = const Value.absent(),
          Value<String?> cursor = const Value.absent()}) =>
      SyncMetadataEntry(
        channel: channel ?? this.channel,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        cursor: cursor.present ? cursor.value : this.cursor,
      );
  SyncMetadataEntry copyWithCompanion(SyncMetadataEntriesCompanion data) {
    return SyncMetadataEntry(
      channel: data.channel.present ? data.channel.value : this.channel,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataEntry(')
          ..write('channel: $channel, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('cursor: $cursor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(channel, lastSyncedAt, cursor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataEntry &&
          other.channel == this.channel &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.cursor == this.cursor);
}

class SyncMetadataEntriesCompanion extends UpdateCompanion<SyncMetadataEntry> {
  final Value<String> channel;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> cursor;
  final Value<int> rowid;
  const SyncMetadataEntriesCompanion({
    this.channel = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.cursor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataEntriesCompanion.insert({
    required String channel,
    this.lastSyncedAt = const Value.absent(),
    this.cursor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : channel = Value(channel);
  static Insertable<SyncMetadataEntry> custom({
    Expression<String>? channel,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? cursor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (channel != null) 'channel': channel,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (cursor != null) 'cursor': cursor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataEntriesCompanion copyWith(
      {Value<String>? channel,
      Value<DateTime?>? lastSyncedAt,
      Value<String?>? cursor,
      Value<int>? rowid}) {
    return SyncMetadataEntriesCompanion(
      channel: channel ?? this.channel,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      cursor: cursor ?? this.cursor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataEntriesCompanion(')
          ..write('channel: $channel, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('cursor: $cursor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CurriculumNodesTable curriculumNodes =
      $CurriculumNodesTable(this);
  late final $QuestionsTable questions = $QuestionsTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $VideosTable videos = $VideosTable(this);
  late final $MistakeEntriesTable mistakeEntries = $MistakeEntriesTable(this);
  late final $CustomMcqsTable customMcqs = $CustomMcqsTable(this);
  late final $StudyBlocksTable studyBlocks = $StudyBlocksTable(this);
  late final $SyncQueueItemsTable syncQueueItems = $SyncQueueItemsTable(this);
  late final $SyncMetadataEntriesTable syncMetadataEntries =
      $SyncMetadataEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        curriculumNodes,
        questions,
        attempts,
        videos,
        mistakeEntries,
        customMcqs,
        studyBlocks,
        syncQueueItems,
        syncMetadataEntries
      ];
}

typedef $$CurriculumNodesTableCreateCompanionBuilder = CurriculumNodesCompanion
    Function({
  required String id,
  required String title,
  Value<String?> parentId,
  required String level,
  Value<int> orderIndex,
  Value<String> status,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$CurriculumNodesTableUpdateCompanionBuilder = CurriculumNodesCompanion
    Function({
  Value<String> id,
  Value<String> title,
  Value<String?> parentId,
  Value<String> level,
  Value<int> orderIndex,
  Value<String> status,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$CurriculumNodesTableFilterComposer
    extends Composer<_$AppDatabase, $CurriculumNodesTable> {
  $$CurriculumNodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));
}

class $$CurriculumNodesTableOrderingComposer
    extends Composer<_$AppDatabase, $CurriculumNodesTable> {
  $$CurriculumNodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get level => $composableBuilder(
      column: $table.level, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$CurriculumNodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CurriculumNodesTable> {
  $$CurriculumNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
      column: $table.orderIndex, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);
}

class $$CurriculumNodesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CurriculumNodesTable,
    CurriculumNode,
    $$CurriculumNodesTableFilterComposer,
    $$CurriculumNodesTableOrderingComposer,
    $$CurriculumNodesTableAnnotationComposer,
    $$CurriculumNodesTableCreateCompanionBuilder,
    $$CurriculumNodesTableUpdateCompanionBuilder,
    (
      CurriculumNode,
      BaseReferences<_$AppDatabase, $CurriculumNodesTable, CurriculumNode>
    ),
    CurriculumNode,
    PrefetchHooks Function()> {
  $$CurriculumNodesTableTableManager(
      _$AppDatabase db, $CurriculumNodesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CurriculumNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CurriculumNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CurriculumNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> parentId = const Value.absent(),
            Value<String> level = const Value.absent(),
            Value<int> orderIndex = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CurriculumNodesCompanion(
            id: id,
            title: title,
            parentId: parentId,
            level: level,
            orderIndex: orderIndex,
            status: status,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String?> parentId = const Value.absent(),
            required String level,
            Value<int> orderIndex = const Value.absent(),
            Value<String> status = const Value.absent(),
            required int updatedAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CurriculumNodesCompanion.insert(
            id: id,
            title: title,
            parentId: parentId,
            level: level,
            orderIndex: orderIndex,
            status: status,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CurriculumNodesTable, CurriculumNode>(table),
                    BaseReferences<_$AppDatabase, $CurriculumNodesTable,
                        CurriculumNode>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CurriculumNodesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CurriculumNodesTable,
    CurriculumNode,
    $$CurriculumNodesTableFilterComposer,
    $$CurriculumNodesTableOrderingComposer,
    $$CurriculumNodesTableAnnotationComposer,
    $$CurriculumNodesTableCreateCompanionBuilder,
    $$CurriculumNodesTableUpdateCompanionBuilder,
    (
      CurriculumNode,
      BaseReferences<_$AppDatabase, $CurriculumNodesTable, CurriculumNode>
    ),
    CurriculumNode,
    PrefetchHooks Function()>;
typedef $$QuestionsTableCreateCompanionBuilder = QuestionsCompanion Function({
  required String id,
  required String nodeId,
  required String nodeLevel,
  required String topicId,
  required String pathJson,
  required String difficulty,
  required String status,
  required String prompt,
  required String optionsJson,
  required int correctIndex,
  required String explanation,
  Value<int> version,
  Value<bool> isBookmarked,
  Value<String?> bookmarkFolder,
  required int createdAtMs,
  required int updatedAtMs,
  Value<int> rowid,
});
typedef $$QuestionsTableUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<String> id,
  Value<String> nodeId,
  Value<String> nodeLevel,
  Value<String> topicId,
  Value<String> pathJson,
  Value<String> difficulty,
  Value<String> status,
  Value<String> prompt,
  Value<String> optionsJson,
  Value<int> correctIndex,
  Value<String> explanation,
  Value<int> version,
  Value<bool> isBookmarked,
  Value<String?> bookmarkFolder,
  Value<int> createdAtMs,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

final class $$QuestionsTableReferences
    extends BaseReferences<_$AppDatabase, $QuestionsTable, Question> {
  $$QuestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AttemptsTable, List<Attempt>> _attemptsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.attempts,
          aliasName: 'questions__id__attempts__question_id');

  $$AttemptsTableProcessedTableManager get attemptsRefs {
    final manager = $$AttemptsTableTableManager($_db, $_db.attempts)
        .filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attemptsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MistakeEntriesTable, List<MistakeEntry>>
      _mistakeEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.mistakeEntries,
              aliasName: 'questions__id__mistake_entries__question_id');

  $$MistakeEntriesTableProcessedTableManager get mistakeEntriesRefs {
    final manager = $$MistakeEntriesTableTableManager($_db, $_db.mistakeEntries)
        .filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mistakeEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$QuestionsTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nodeLevel => $composableBuilder(
      column: $table.nodeLevel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topicId => $composableBuilder(
      column: $table.topicId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pathJson => $composableBuilder(
      column: $table.pathJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
      column: $table.isBookmarked, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bookmarkFolder => $composableBuilder(
      column: $table.bookmarkFolder,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));

  Expression<bool> attemptsRefs(
      Expression<bool> Function($$AttemptsTableFilterComposer f) f) {
    final $$AttemptsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attempts,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttemptsTableFilterComposer(
              $db: $db,
              $table: $db.attempts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> mistakeEntriesRefs(
      Expression<bool> Function($$MistakeEntriesTableFilterComposer f) f) {
    final $$MistakeEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mistakeEntries,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MistakeEntriesTableFilterComposer(
              $db: $db,
              $table: $db.mistakeEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nodeLevel => $composableBuilder(
      column: $table.nodeLevel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topicId => $composableBuilder(
      column: $table.topicId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pathJson => $composableBuilder(
      column: $table.pathJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
      column: $table.isBookmarked,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bookmarkFolder => $composableBuilder(
      column: $table.bookmarkFolder,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$QuestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsTable> {
  $$QuestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get nodeLevel =>
      $composableBuilder(column: $table.nodeLevel, builder: (column) => column);

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get pathJson =>
      $composableBuilder(column: $table.pathJson, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => column);

  GeneratedColumn<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
      column: $table.explanation, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
      column: $table.isBookmarked, builder: (column) => column);

  GeneratedColumn<String> get bookmarkFolder => $composableBuilder(
      column: $table.bookmarkFolder, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);

  Expression<T> attemptsRefs<T extends Object>(
      Expression<T> Function($$AttemptsTableAnnotationComposer a) f) {
    final $$AttemptsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attempts,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttemptsTableAnnotationComposer(
              $db: $db,
              $table: $db.attempts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> mistakeEntriesRefs<T extends Object>(
      Expression<T> Function($$MistakeEntriesTableAnnotationComposer a) f) {
    final $$MistakeEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.mistakeEntries,
        getReferencedColumn: (t) => t.questionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MistakeEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.mistakeEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$QuestionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QuestionsTable,
    Question,
    $$QuestionsTableFilterComposer,
    $$QuestionsTableOrderingComposer,
    $$QuestionsTableAnnotationComposer,
    $$QuestionsTableCreateCompanionBuilder,
    $$QuestionsTableUpdateCompanionBuilder,
    (Question, $$QuestionsTableReferences),
    Question,
    PrefetchHooks Function({bool attemptsRefs, bool mistakeEntriesRefs})> {
  $$QuestionsTableTableManager(_$AppDatabase db, $QuestionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nodeId = const Value.absent(),
            Value<String> nodeLevel = const Value.absent(),
            Value<String> topicId = const Value.absent(),
            Value<String> pathJson = const Value.absent(),
            Value<String> difficulty = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> prompt = const Value.absent(),
            Value<String> optionsJson = const Value.absent(),
            Value<int> correctIndex = const Value.absent(),
            Value<String> explanation = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<bool> isBookmarked = const Value.absent(),
            Value<String?> bookmarkFolder = const Value.absent(),
            Value<int> createdAtMs = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QuestionsCompanion(
            id: id,
            nodeId: nodeId,
            nodeLevel: nodeLevel,
            topicId: topicId,
            pathJson: pathJson,
            difficulty: difficulty,
            status: status,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            explanation: explanation,
            version: version,
            isBookmarked: isBookmarked,
            bookmarkFolder: bookmarkFolder,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nodeId,
            required String nodeLevel,
            required String topicId,
            required String pathJson,
            required String difficulty,
            required String status,
            required String prompt,
            required String optionsJson,
            required int correctIndex,
            required String explanation,
            Value<int> version = const Value.absent(),
            Value<bool> isBookmarked = const Value.absent(),
            Value<String?> bookmarkFolder = const Value.absent(),
            required int createdAtMs,
            required int updatedAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              QuestionsCompanion.insert(
            id: id,
            nodeId: nodeId,
            nodeLevel: nodeLevel,
            topicId: topicId,
            pathJson: pathJson,
            difficulty: difficulty,
            status: status,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            explanation: explanation,
            version: version,
            isBookmarked: isBookmarked,
            bookmarkFolder: bookmarkFolder,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$QuestionsTable, Question>(table),
                    $$QuestionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {attemptsRefs = false, mistakeEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (attemptsRefs) db.attempts,
                if (mistakeEntriesRefs) db.mistakeEntries
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (attemptsRefs)
                    await $_getPrefetchedDataByColumns<Question,
                            $QuestionsTable, Attempt, $AttemptsTable>(
                        currentTable: table,
                        referencedTable:
                            $$QuestionsTableReferences._attemptsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$QuestionsTableReferences(db, table, p0)
                                .attemptsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'question_id',
                        typedResults: items),
                  if (mistakeEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                            Question,
                            $QuestionsTable,
                            MistakeEntry,
                            $MistakeEntriesTable>(
                        currentTable: table,
                        referencedTable: $$QuestionsTableReferences
                            ._mistakeEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$QuestionsTableReferences(db, table, p0)
                                .mistakeEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'question_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$QuestionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QuestionsTable,
    Question,
    $$QuestionsTableFilterComposer,
    $$QuestionsTableOrderingComposer,
    $$QuestionsTableAnnotationComposer,
    $$QuestionsTableCreateCompanionBuilder,
    $$QuestionsTableUpdateCompanionBuilder,
    (Question, $$QuestionsTableReferences),
    Question,
    PrefetchHooks Function({bool attemptsRefs, bool mistakeEntriesRefs})>;
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  required String id,
  required String questionId,
  required int selectedIndex,
  required bool isCorrect,
  required String mode,
  Value<int> timeTakenSec,
  required DateTime attemptedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<String> id,
  Value<String> questionId,
  Value<int> selectedIndex,
  Value<bool> isCorrect,
  Value<String> mode,
  Value<int> timeTakenSec,
  Value<DateTime> attemptedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});

final class $$AttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $AttemptsTable, Attempt> {
  $$AttemptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('attempts__question_id__questions__id');

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsTableTableManager($_db, $_db.questions)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get selectedIndex => $composableBuilder(
      column: $table.selectedIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCorrect => $composableBuilder(
      column: $table.isCorrect, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timeTakenSec => $composableBuilder(
      column: $table.timeTakenSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableFilterComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get selectedIndex => $composableBuilder(
      column: $table.selectedIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
      column: $table.isCorrect, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timeTakenSec => $composableBuilder(
      column: $table.timeTakenSec,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableOrderingComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get selectedIndex => $composableBuilder(
      column: $table.selectedIndex, builder: (column) => column);

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get timeTakenSec => $composableBuilder(
      column: $table.timeTakenSec, builder: (column) => column);

  GeneratedColumn<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableAnnotationComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttemptsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttemptsTable,
    Attempt,
    $$AttemptsTableFilterComposer,
    $$AttemptsTableOrderingComposer,
    $$AttemptsTableAnnotationComposer,
    $$AttemptsTableCreateCompanionBuilder,
    $$AttemptsTableUpdateCompanionBuilder,
    (Attempt, $$AttemptsTableReferences),
    Attempt,
    PrefetchHooks Function({bool questionId})> {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> questionId = const Value.absent(),
            Value<int> selectedIndex = const Value.absent(),
            Value<bool> isCorrect = const Value.absent(),
            Value<String> mode = const Value.absent(),
            Value<int> timeTakenSec = const Value.absent(),
            Value<DateTime> attemptedAt = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttemptsCompanion(
            id: id,
            questionId: questionId,
            selectedIndex: selectedIndex,
            isCorrect: isCorrect,
            mode: mode,
            timeTakenSec: timeTakenSec,
            attemptedAt: attemptedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String questionId,
            required int selectedIndex,
            required bool isCorrect,
            required String mode,
            Value<int> timeTakenSec = const Value.absent(),
            required DateTime attemptedAt,
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttemptsCompanion.insert(
            id: id,
            questionId: questionId,
            selectedIndex: selectedIndex,
            isCorrect: isCorrect,
            mode: mode,
            timeTakenSec: timeTakenSec,
            attemptedAt: attemptedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AttemptsTable, Attempt>(table),
                    $$AttemptsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (questionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.questionId,
                    referencedTable:
                        $$AttemptsTableReferences._questionIdTable(db),
                    referencedColumn:
                        $$AttemptsTableReferences._questionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AttemptsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttemptsTable,
    Attempt,
    $$AttemptsTableFilterComposer,
    $$AttemptsTableOrderingComposer,
    $$AttemptsTableAnnotationComposer,
    $$AttemptsTableCreateCompanionBuilder,
    $$AttemptsTableUpdateCompanionBuilder,
    (Attempt, $$AttemptsTableReferences),
    Attempt,
    PrefetchHooks Function({bool questionId})>;
typedef $$VideosTableCreateCompanionBuilder = VideosCompanion Function({
  required String id,
  required String title,
  required String nodeId,
  required String videoUrl,
  Value<int> durationSec,
  Value<int> lastPositionSec,
  Value<String> notesJson,
  Value<int> updatedAtMs,
  Value<int> rowid,
});
typedef $$VideosTableUpdateCompanionBuilder = VideosCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> nodeId,
  Value<String> videoUrl,
  Value<int> durationSec,
  Value<int> lastPositionSec,
  Value<String> notesJson,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$VideosTableFilterComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get videoUrl => $composableBuilder(
      column: $table.videoUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationSec => $composableBuilder(
      column: $table.durationSec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastPositionSec => $composableBuilder(
      column: $table.lastPositionSec,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notesJson => $composableBuilder(
      column: $table.notesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));
}

class $$VideosTableOrderingComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nodeId => $composableBuilder(
      column: $table.nodeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get videoUrl => $composableBuilder(
      column: $table.videoUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationSec => $composableBuilder(
      column: $table.durationSec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastPositionSec => $composableBuilder(
      column: $table.lastPositionSec,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notesJson => $composableBuilder(
      column: $table.notesJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$VideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $VideosTable> {
  $$VideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get nodeId =>
      $composableBuilder(column: $table.nodeId, builder: (column) => column);

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
      column: $table.durationSec, builder: (column) => column);

  GeneratedColumn<int> get lastPositionSec => $composableBuilder(
      column: $table.lastPositionSec, builder: (column) => column);

  GeneratedColumn<String> get notesJson =>
      $composableBuilder(column: $table.notesJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);
}

class $$VideosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VideosTable,
    Video,
    $$VideosTableFilterComposer,
    $$VideosTableOrderingComposer,
    $$VideosTableAnnotationComposer,
    $$VideosTableCreateCompanionBuilder,
    $$VideosTableUpdateCompanionBuilder,
    (Video, BaseReferences<_$AppDatabase, $VideosTable, Video>),
    Video,
    PrefetchHooks Function()> {
  $$VideosTableTableManager(_$AppDatabase db, $VideosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> nodeId = const Value.absent(),
            Value<String> videoUrl = const Value.absent(),
            Value<int> durationSec = const Value.absent(),
            Value<int> lastPositionSec = const Value.absent(),
            Value<String> notesJson = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VideosCompanion(
            id: id,
            title: title,
            nodeId: nodeId,
            videoUrl: videoUrl,
            durationSec: durationSec,
            lastPositionSec: lastPositionSec,
            notesJson: notesJson,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String nodeId,
            required String videoUrl,
            Value<int> durationSec = const Value.absent(),
            Value<int> lastPositionSec = const Value.absent(),
            Value<String> notesJson = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VideosCompanion.insert(
            id: id,
            title: title,
            nodeId: nodeId,
            videoUrl: videoUrl,
            durationSec: durationSec,
            lastPositionSec: lastPositionSec,
            notesJson: notesJson,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$VideosTable, Video>(table),
                    BaseReferences<_$AppDatabase, $VideosTable, Video>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VideosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VideosTable,
    Video,
    $$VideosTableFilterComposer,
    $$VideosTableOrderingComposer,
    $$VideosTableAnnotationComposer,
    $$VideosTableCreateCompanionBuilder,
    $$VideosTableUpdateCompanionBuilder,
    (Video, BaseReferences<_$AppDatabase, $VideosTable, Video>),
    Video,
    PrefetchHooks Function()>;
typedef $$MistakeEntriesTableCreateCompanionBuilder = MistakeEntriesCompanion
    Function({
  required String questionId,
  Value<int> wrongCount,
  Value<int> consecutiveCorrect,
  Value<int> intervalDays,
  required DateTime nextReviewAt,
  Value<bool> resolved,
  Value<int> rowid,
});
typedef $$MistakeEntriesTableUpdateCompanionBuilder = MistakeEntriesCompanion
    Function({
  Value<String> questionId,
  Value<int> wrongCount,
  Value<int> consecutiveCorrect,
  Value<int> intervalDays,
  Value<DateTime> nextReviewAt,
  Value<bool> resolved,
  Value<int> rowid,
});

final class $$MistakeEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $MistakeEntriesTable, MistakeEntry> {
  $$MistakeEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $QuestionsTable _questionIdTable(_$AppDatabase db) =>
      db.questions.createAlias('mistake_entries__question_id__questions__id');

  $$QuestionsTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsTableTableManager($_db, $_db.questions)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MistakeEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MistakeEntriesTable> {
  $$MistakeEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get wrongCount => $composableBuilder(
      column: $table.wrongCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveCorrect => $composableBuilder(
      column: $table.consecutiveCorrect,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get resolved => $composableBuilder(
      column: $table.resolved, builder: (column) => ColumnFilters(column));

  $$QuestionsTableFilterComposer get questionId {
    final $$QuestionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableFilterComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MistakeEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MistakeEntriesTable> {
  $$MistakeEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get wrongCount => $composableBuilder(
      column: $table.wrongCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveCorrect => $composableBuilder(
      column: $table.consecutiveCorrect,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get resolved => $composableBuilder(
      column: $table.resolved, builder: (column) => ColumnOrderings(column));

  $$QuestionsTableOrderingComposer get questionId {
    final $$QuestionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableOrderingComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MistakeEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MistakeEntriesTable> {
  $$MistakeEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get wrongCount => $composableBuilder(
      column: $table.wrongCount, builder: (column) => column);

  GeneratedColumn<int> get consecutiveCorrect => $composableBuilder(
      column: $table.consecutiveCorrect, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
      column: $table.intervalDays, builder: (column) => column);

  GeneratedColumn<DateTime> get nextReviewAt => $composableBuilder(
      column: $table.nextReviewAt, builder: (column) => column);

  GeneratedColumn<bool> get resolved =>
      $composableBuilder(column: $table.resolved, builder: (column) => column);

  $$QuestionsTableAnnotationComposer get questionId {
    final $$QuestionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.questionId,
        referencedTable: $db.questions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$QuestionsTableAnnotationComposer(
              $db: $db,
              $table: $db.questions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MistakeEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MistakeEntriesTable,
    MistakeEntry,
    $$MistakeEntriesTableFilterComposer,
    $$MistakeEntriesTableOrderingComposer,
    $$MistakeEntriesTableAnnotationComposer,
    $$MistakeEntriesTableCreateCompanionBuilder,
    $$MistakeEntriesTableUpdateCompanionBuilder,
    (MistakeEntry, $$MistakeEntriesTableReferences),
    MistakeEntry,
    PrefetchHooks Function({bool questionId})> {
  $$MistakeEntriesTableTableManager(
      _$AppDatabase db, $MistakeEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MistakeEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MistakeEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MistakeEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> questionId = const Value.absent(),
            Value<int> wrongCount = const Value.absent(),
            Value<int> consecutiveCorrect = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            Value<DateTime> nextReviewAt = const Value.absent(),
            Value<bool> resolved = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MistakeEntriesCompanion(
            questionId: questionId,
            wrongCount: wrongCount,
            consecutiveCorrect: consecutiveCorrect,
            intervalDays: intervalDays,
            nextReviewAt: nextReviewAt,
            resolved: resolved,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String questionId,
            Value<int> wrongCount = const Value.absent(),
            Value<int> consecutiveCorrect = const Value.absent(),
            Value<int> intervalDays = const Value.absent(),
            required DateTime nextReviewAt,
            Value<bool> resolved = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MistakeEntriesCompanion.insert(
            questionId: questionId,
            wrongCount: wrongCount,
            consecutiveCorrect: consecutiveCorrect,
            intervalDays: intervalDays,
            nextReviewAt: nextReviewAt,
            resolved: resolved,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MistakeEntriesTable, MistakeEntry>(table),
                    $$MistakeEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (questionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.questionId,
                    referencedTable:
                        $$MistakeEntriesTableReferences._questionIdTable(db),
                    referencedColumn:
                        $$MistakeEntriesTableReferences._questionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MistakeEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MistakeEntriesTable,
    MistakeEntry,
    $$MistakeEntriesTableFilterComposer,
    $$MistakeEntriesTableOrderingComposer,
    $$MistakeEntriesTableAnnotationComposer,
    $$MistakeEntriesTableCreateCompanionBuilder,
    $$MistakeEntriesTableUpdateCompanionBuilder,
    (MistakeEntry, $$MistakeEntriesTableReferences),
    MistakeEntry,
    PrefetchHooks Function({bool questionId})>;
typedef $$CustomMcqsTableCreateCompanionBuilder = CustomMcqsCompanion Function({
  required String id,
  required String deckName,
  required String subject,
  required String prompt,
  required String optionsJson,
  required int correctIndex,
  Value<String?> memoryTrick,
  Value<String?> localPhotoPath,
  Value<String?> remotePhotoUrl,
  required DateTime updatedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});
typedef $$CustomMcqsTableUpdateCompanionBuilder = CustomMcqsCompanion Function({
  Value<String> id,
  Value<String> deckName,
  Value<String> subject,
  Value<String> prompt,
  Value<String> optionsJson,
  Value<int> correctIndex,
  Value<String?> memoryTrick,
  Value<String?> localPhotoPath,
  Value<String?> remotePhotoUrl,
  Value<DateTime> updatedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});

class $$CustomMcqsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomMcqsTable> {
  $$CustomMcqsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deckName => $composableBuilder(
      column: $table.deckName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memoryTrick => $composableBuilder(
      column: $table.memoryTrick, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPhotoPath => $composableBuilder(
      column: $table.localPhotoPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remotePhotoUrl => $composableBuilder(
      column: $table.remotePhotoUrl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));
}

class $$CustomMcqsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomMcqsTable> {
  $$CustomMcqsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deckName => $composableBuilder(
      column: $table.deckName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subject => $composableBuilder(
      column: $table.subject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prompt => $composableBuilder(
      column: $table.prompt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memoryTrick => $composableBuilder(
      column: $table.memoryTrick, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPhotoPath => $composableBuilder(
      column: $table.localPhotoPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remotePhotoUrl => $composableBuilder(
      column: $table.remotePhotoUrl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));
}

class $$CustomMcqsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomMcqsTable> {
  $$CustomMcqsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deckName =>
      $composableBuilder(column: $table.deckName, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
      column: $table.optionsJson, builder: (column) => column);

  GeneratedColumn<int> get correctIndex => $composableBuilder(
      column: $table.correctIndex, builder: (column) => column);

  GeneratedColumn<String> get memoryTrick => $composableBuilder(
      column: $table.memoryTrick, builder: (column) => column);

  GeneratedColumn<String> get localPhotoPath => $composableBuilder(
      column: $table.localPhotoPath, builder: (column) => column);

  GeneratedColumn<String> get remotePhotoUrl => $composableBuilder(
      column: $table.remotePhotoUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$CustomMcqsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomMcqsTable,
    CustomMcq,
    $$CustomMcqsTableFilterComposer,
    $$CustomMcqsTableOrderingComposer,
    $$CustomMcqsTableAnnotationComposer,
    $$CustomMcqsTableCreateCompanionBuilder,
    $$CustomMcqsTableUpdateCompanionBuilder,
    (CustomMcq, BaseReferences<_$AppDatabase, $CustomMcqsTable, CustomMcq>),
    CustomMcq,
    PrefetchHooks Function()> {
  $$CustomMcqsTableTableManager(_$AppDatabase db, $CustomMcqsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomMcqsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomMcqsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomMcqsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> deckName = const Value.absent(),
            Value<String> subject = const Value.absent(),
            Value<String> prompt = const Value.absent(),
            Value<String> optionsJson = const Value.absent(),
            Value<int> correctIndex = const Value.absent(),
            Value<String?> memoryTrick = const Value.absent(),
            Value<String?> localPhotoPath = const Value.absent(),
            Value<String?> remotePhotoUrl = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomMcqsCompanion(
            id: id,
            deckName: deckName,
            subject: subject,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            memoryTrick: memoryTrick,
            localPhotoPath: localPhotoPath,
            remotePhotoUrl: remotePhotoUrl,
            updatedAt: updatedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String deckName,
            required String subject,
            required String prompt,
            required String optionsJson,
            required int correctIndex,
            Value<String?> memoryTrick = const Value.absent(),
            Value<String?> localPhotoPath = const Value.absent(),
            Value<String?> remotePhotoUrl = const Value.absent(),
            required DateTime updatedAt,
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomMcqsCompanion.insert(
            id: id,
            deckName: deckName,
            subject: subject,
            prompt: prompt,
            optionsJson: optionsJson,
            correctIndex: correctIndex,
            memoryTrick: memoryTrick,
            localPhotoPath: localPhotoPath,
            remotePhotoUrl: remotePhotoUrl,
            updatedAt: updatedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CustomMcqsTable, CustomMcq>(table),
                    BaseReferences<_$AppDatabase, $CustomMcqsTable, CustomMcq>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomMcqsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomMcqsTable,
    CustomMcq,
    $$CustomMcqsTableFilterComposer,
    $$CustomMcqsTableOrderingComposer,
    $$CustomMcqsTableAnnotationComposer,
    $$CustomMcqsTableCreateCompanionBuilder,
    $$CustomMcqsTableUpdateCompanionBuilder,
    (CustomMcq, BaseReferences<_$AppDatabase, $CustomMcqsTable, CustomMcq>),
    CustomMcq,
    PrefetchHooks Function()>;
typedef $$StudyBlocksTableCreateCompanionBuilder = StudyBlocksCompanion
    Function({
  required String id,
  required String title,
  required String actionType,
  required String actionTargetId,
  required DateTime startAt,
  required DateTime endAt,
  Value<bool> isCompleted,
  required DateTime updatedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});
typedef $$StudyBlocksTableUpdateCompanionBuilder = StudyBlocksCompanion
    Function({
  Value<String> id,
  Value<String> title,
  Value<String> actionType,
  Value<String> actionTargetId,
  Value<DateTime> startAt,
  Value<DateTime> endAt,
  Value<bool> isCompleted,
  Value<DateTime> updatedAt,
  Value<bool> isSynced,
  Value<int> rowid,
});

class $$StudyBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $StudyBlocksTable> {
  $$StudyBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionTargetId => $composableBuilder(
      column: $table.actionTargetId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startAt => $composableBuilder(
      column: $table.startAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endAt => $composableBuilder(
      column: $table.endAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnFilters(column));
}

class $$StudyBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyBlocksTable> {
  $$StudyBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionTargetId => $composableBuilder(
      column: $table.actionTargetId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
      column: $table.startAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endAt => $composableBuilder(
      column: $table.endAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSynced => $composableBuilder(
      column: $table.isSynced, builder: (column) => ColumnOrderings(column));
}

class $$StudyBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyBlocksTable> {
  $$StudyBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => column);

  GeneratedColumn<String> get actionTargetId => $composableBuilder(
      column: $table.actionTargetId, builder: (column) => column);

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
      column: $table.isCompleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$StudyBlocksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StudyBlocksTable,
    StudyBlock,
    $$StudyBlocksTableFilterComposer,
    $$StudyBlocksTableOrderingComposer,
    $$StudyBlocksTableAnnotationComposer,
    $$StudyBlocksTableCreateCompanionBuilder,
    $$StudyBlocksTableUpdateCompanionBuilder,
    (StudyBlock, BaseReferences<_$AppDatabase, $StudyBlocksTable, StudyBlock>),
    StudyBlock,
    PrefetchHooks Function()> {
  $$StudyBlocksTableTableManager(_$AppDatabase db, $StudyBlocksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> actionType = const Value.absent(),
            Value<String> actionTargetId = const Value.absent(),
            Value<DateTime> startAt = const Value.absent(),
            Value<DateTime> endAt = const Value.absent(),
            Value<bool> isCompleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyBlocksCompanion(
            id: id,
            title: title,
            actionType: actionType,
            actionTargetId: actionTargetId,
            startAt: startAt,
            endAt: endAt,
            isCompleted: isCompleted,
            updatedAt: updatedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String actionType,
            required String actionTargetId,
            required DateTime startAt,
            required DateTime endAt,
            Value<bool> isCompleted = const Value.absent(),
            required DateTime updatedAt,
            Value<bool> isSynced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyBlocksCompanion.insert(
            id: id,
            title: title,
            actionType: actionType,
            actionTargetId: actionTargetId,
            startAt: startAt,
            endAt: endAt,
            isCompleted: isCompleted,
            updatedAt: updatedAt,
            isSynced: isSynced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$StudyBlocksTable, StudyBlock>(table),
                    BaseReferences<_$AppDatabase, $StudyBlocksTable,
                        StudyBlock>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StudyBlocksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StudyBlocksTable,
    StudyBlock,
    $$StudyBlocksTableFilterComposer,
    $$StudyBlocksTableOrderingComposer,
    $$StudyBlocksTableAnnotationComposer,
    $$StudyBlocksTableCreateCompanionBuilder,
    $$StudyBlocksTableUpdateCompanionBuilder,
    (StudyBlock, BaseReferences<_$AppDatabase, $StudyBlocksTable, StudyBlock>),
    StudyBlock,
    PrefetchHooks Function()>;
typedef $$SyncQueueItemsTableCreateCompanionBuilder = SyncQueueItemsCompanion
    Function({
  Value<int> queueId,
  required String entityType,
  required String entityId,
  required String operation,
  required String payloadJson,
  Value<int> retryCount,
  required DateTime createdAt,
});
typedef $$SyncQueueItemsTableUpdateCompanionBuilder = SyncQueueItemsCompanion
    Function({
  Value<int> queueId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operation,
  Value<String> payloadJson,
  Value<int> retryCount,
  Value<DateTime> createdAt,
});

class $$SyncQueueItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueItemsTable> {
  $$SyncQueueItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get queueId => $composableBuilder(
      column: $table.queueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueItemsTable> {
  $$SyncQueueItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get queueId => $composableBuilder(
      column: $table.queueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueItemsTable> {
  $$SyncQueueItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get queueId =>
      $composableBuilder(column: $table.queueId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncQueueItemsTable,
    SyncQueueItem,
    $$SyncQueueItemsTableFilterComposer,
    $$SyncQueueItemsTableOrderingComposer,
    $$SyncQueueItemsTableAnnotationComposer,
    $$SyncQueueItemsTableCreateCompanionBuilder,
    $$SyncQueueItemsTableUpdateCompanionBuilder,
    (
      SyncQueueItem,
      BaseReferences<_$AppDatabase, $SyncQueueItemsTable, SyncQueueItem>
    ),
    SyncQueueItem,
    PrefetchHooks Function()> {
  $$SyncQueueItemsTableTableManager(
      _$AppDatabase db, $SyncQueueItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> queueId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              SyncQueueItemsCompanion(
            queueId: queueId,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            retryCount: retryCount,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> queueId = const Value.absent(),
            required String entityType,
            required String entityId,
            required String operation,
            required String payloadJson,
            Value<int> retryCount = const Value.absent(),
            required DateTime createdAt,
          }) =>
              SyncQueueItemsCompanion.insert(
            queueId: queueId,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payloadJson: payloadJson,
            retryCount: retryCount,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncQueueItemsTable, SyncQueueItem>(table),
                    BaseReferences<_$AppDatabase, $SyncQueueItemsTable,
                        SyncQueueItem>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncQueueItemsTable,
    SyncQueueItem,
    $$SyncQueueItemsTableFilterComposer,
    $$SyncQueueItemsTableOrderingComposer,
    $$SyncQueueItemsTableAnnotationComposer,
    $$SyncQueueItemsTableCreateCompanionBuilder,
    $$SyncQueueItemsTableUpdateCompanionBuilder,
    (
      SyncQueueItem,
      BaseReferences<_$AppDatabase, $SyncQueueItemsTable, SyncQueueItem>
    ),
    SyncQueueItem,
    PrefetchHooks Function()>;
typedef $$SyncMetadataEntriesTableCreateCompanionBuilder
    = SyncMetadataEntriesCompanion Function({
  required String channel,
  Value<DateTime?> lastSyncedAt,
  Value<String?> cursor,
  Value<int> rowid,
});
typedef $$SyncMetadataEntriesTableUpdateCompanionBuilder
    = SyncMetadataEntriesCompanion Function({
  Value<String> channel,
  Value<DateTime?> lastSyncedAt,
  Value<String?> cursor,
  Value<int> rowid,
});

class $$SyncMetadataEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get channel => $composableBuilder(
      column: $table.channel, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cursor => $composableBuilder(
      column: $table.cursor, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get channel => $composableBuilder(
      column: $table.channel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cursor => $composableBuilder(
      column: $table.cursor, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataEntriesTable> {
  $$SyncMetadataEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);
}

class $$SyncMetadataEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetadataEntriesTable,
    SyncMetadataEntry,
    $$SyncMetadataEntriesTableFilterComposer,
    $$SyncMetadataEntriesTableOrderingComposer,
    $$SyncMetadataEntriesTableAnnotationComposer,
    $$SyncMetadataEntriesTableCreateCompanionBuilder,
    $$SyncMetadataEntriesTableUpdateCompanionBuilder,
    (
      SyncMetadataEntry,
      BaseReferences<_$AppDatabase, $SyncMetadataEntriesTable,
          SyncMetadataEntry>
    ),
    SyncMetadataEntry,
    PrefetchHooks Function()> {
  $$SyncMetadataEntriesTableTableManager(
      _$AppDatabase db, $SyncMetadataEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> channel = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<String?> cursor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataEntriesCompanion(
            channel: channel,
            lastSyncedAt: lastSyncedAt,
            cursor: cursor,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String channel,
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<String?> cursor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataEntriesCompanion.insert(
            channel: channel,
            lastSyncedAt: lastSyncedAt,
            cursor: cursor,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncMetadataEntriesTable, SyncMetadataEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $SyncMetadataEntriesTable,
                        SyncMetadataEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetadataEntriesTable,
    SyncMetadataEntry,
    $$SyncMetadataEntriesTableFilterComposer,
    $$SyncMetadataEntriesTableOrderingComposer,
    $$SyncMetadataEntriesTableAnnotationComposer,
    $$SyncMetadataEntriesTableCreateCompanionBuilder,
    $$SyncMetadataEntriesTableUpdateCompanionBuilder,
    (
      SyncMetadataEntry,
      BaseReferences<_$AppDatabase, $SyncMetadataEntriesTable,
          SyncMetadataEntry>
    ),
    SyncMetadataEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CurriculumNodesTableTableManager get curriculumNodes =>
      $$CurriculumNodesTableTableManager(_db, _db.curriculumNodes);
  $$QuestionsTableTableManager get questions =>
      $$QuestionsTableTableManager(_db, _db.questions);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$VideosTableTableManager get videos =>
      $$VideosTableTableManager(_db, _db.videos);
  $$MistakeEntriesTableTableManager get mistakeEntries =>
      $$MistakeEntriesTableTableManager(_db, _db.mistakeEntries);
  $$CustomMcqsTableTableManager get customMcqs =>
      $$CustomMcqsTableTableManager(_db, _db.customMcqs);
  $$StudyBlocksTableTableManager get studyBlocks =>
      $$StudyBlocksTableTableManager(_db, _db.studyBlocks);
  $$SyncQueueItemsTableTableManager get syncQueueItems =>
      $$SyncQueueItemsTableTableManager(_db, _db.syncQueueItems);
  $$SyncMetadataEntriesTableTableManager get syncMetadataEntries =>
      $$SyncMetadataEntriesTableTableManager(_db, _db.syncMetadataEntries);
}
