import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class ClothingItems extends Table {
  TextColumn get id => text()();
  TextColumn get imagePath => text()();
  TextColumn get category => text()();
  TextColumn get subtype => text()();
  TextColumn get colorTagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get styleTagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get brand => text().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SavedOutfits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get topId => text()();
  TextColumn get bottomId => text()();
  TextColumn get occasion => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get wornCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastWornAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class PlannedOutfits extends Table {
  TextColumn get id => text()();
  TextColumn get dateKey => text().unique()();
  TextColumn get outfitId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [ClothingItems, SavedOutfits, PlannedOutfits])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for unit tests (e.g., NativeDatabase.memory()).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  /// Deletes all rows across all tables (used in Settings > Clear Data).
  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(plannedOutfits).go();
      await delete(savedOutfits).go();
      await delete(clothingItems).go();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'closette.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
