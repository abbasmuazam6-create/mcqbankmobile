import 'package:drift/drift.dart';

part 'app_database.g.dart';

class Questions extends Table {
  TextColumn get id => text()();
  TextColumn get nodeId => text()();
  TextColumn get nodeLevel => text()();
  TextColumn get topicId => text()();
  TextColumn get pathJson => text()(); // JSON list of ancestor/topic node IDs
  TextColumn get difficulty => text()(); // easy | medium | hard
  TextColumn get status => text()(); // active | draft | archived
  TextColumn get prompt => text()(); // Firestore `text`
  TextColumn get optionsJson => text()(); // JSON list of option strings
  IntColumn get correctIndex => integer()(); // Firestore `correct`
  TextColumn get explanation => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();
  TextColumn get bookmarkFolder => text().nullable()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Attempts extends Table {
  TextColumn get id => text()();
  TextColumn get questionId => text().references(Questions, #id)();
  IntColumn get selectedIndex => integer()();
  BoolColumn get isCorrect => boolean()();
  TextColumn get mode => text()(); // practice | exam | sprint | qotd
  IntColumn get timeTakenSec => integer().withDefault(const Constant(0))();
  DateTimeColumn get attemptedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class MistakeEntries extends Table {
  TextColumn get questionId => text().references(Questions, #id)();
  IntColumn get wrongCount => integer().withDefault(const Constant(1))();
  IntColumn get consecutiveCorrect => integer().withDefault(const Constant(0))();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  DateTimeColumn get nextReviewAt => dateTime()();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {questionId};
}

class CustomMcqs extends Table {
  TextColumn get id => text()();
  TextColumn get deckName => text()();
  TextColumn get subject => text()();
  TextColumn get prompt => text()();
  TextColumn get optionsJson => text()();
  IntColumn get correctIndex => integer()();
  TextColumn get memoryTrick => text().nullable()();
  TextColumn get localPhotoPath => text().nullable()();
  TextColumn get remotePhotoUrl => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class StudyBlocks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get actionType => text()(); // mcq_chapter | video | mistake_bank | pdf
  TextColumn get actionTargetId => text()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Videos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get nodeId => text()();
  TextColumn get videoUrl => text()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  IntColumn get lastPositionSec => integer().withDefault(const Constant(0))();
  TextColumn get notesJson => text().withDefault(const Constant('[]'))(); // JSON list of {sec, text}
  IntColumn get updatedAtMs => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
class CurriculumNodes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get level => text()(); // subject | unit | chapter | topic
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('active'))();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
class SyncQueueItems extends Table {
  IntColumn get queueId => integer().autoIncrement()();
  TextColumn get entityType => text()(); // attempt | custom_mcq | study_block | bookmark
  TextColumn get entityId => text()();
  TextColumn get operation => text()(); // upsert | delete
  TextColumn get payloadJson => text()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

class SyncMetadataEntries extends Table {
  TextColumn get channel => text()(); // questions_pack | daily_trio | planner | analytics
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get cursor => text().nullable()();

  @override
  Set<Column> get primaryKey => {channel};
}

@DriftDatabase(
  tables: [
    CurriculumNodes,
    Questions,
    Attempts,
    Videos,
    MistakeEntries,
    CustomMcqs,
    StudyBlocks,
    SyncQueueItems,
    SyncMetadataEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 1;
}