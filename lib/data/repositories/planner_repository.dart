import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';
import '../models/planned_outfit_model.dart';

class PlannerRepository {
  PlannerRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<PlannedOutfitModel>> watchAllPlans() {
    final query = _db.select(_db.plannedOutfits)
      ..orderBy([(t) => OrderingTerm.asc(t.dateKey)]);
    return query.watch().map(
          (rows) => rows.map(PlannedOutfitModel.fromRow).toList(),
        );
  }

  Future<PlannedOutfitModel?> getPlanForDate(DateTime date) async {
    final key = PlannedOutfitModel.formatDateKey(date);
    final query = _db.select(_db.plannedOutfits)
      ..where((t) => t.dateKey.equals(key));
    final row = await query.getSingleOrNull();
    return row == null ? null : PlannedOutfitModel.fromRow(row);
  }

  Future<void> assignOutfitToDate({
    required DateTime date,
    required String outfitId,
  }) async {
    final key = PlannedOutfitModel.formatDateKey(date);
    final existing = await getPlanForDate(date);
    if (existing != null) {
      await (_db.update(_db.plannedOutfits)
            ..where((t) => t.dateKey.equals(key)))
          .write(
        PlannedOutfitsCompanion(
          outfitId: Value(outfitId),
        ),
      );
    } else {
      await _db.into(_db.plannedOutfits).insert(
            PlannedOutfitsCompanion.insert(
              id: _uuid.v4(),
              dateKey: key,
              outfitId: outfitId,
              createdAt: DateTime.now(),
            ),
          );
    }
  }

  Future<void> clearDate(DateTime date) async {
    final key = PlannedOutfitModel.formatDateKey(date);
    await (_db.delete(_db.plannedOutfits)..where((t) => t.dateKey.equals(key)))
        .go();
  }
}
