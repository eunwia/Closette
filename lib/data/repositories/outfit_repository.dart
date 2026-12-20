import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';
import '../models/clothing_item_model.dart';
import '../models/saved_outfit_model.dart';

class OutfitRepository {
  OutfitRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<SavedOutfitModel>> watchAllOutfits() {
    final query = _db.select(_db.savedOutfits)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map(
          (rows) => rows.map(SavedOutfitModel.fromRow).toList(),
        );
  }

  Future<List<SavedOutfitModel>> getAllOutfits() async {
    final query = _db.select(_db.savedOutfits)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(SavedOutfitModel.fromRow).toList();
  }

  Future<SavedOutfitModel?> getOutfitById(String id) async {
    final query = _db.select(_db.savedOutfits)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : SavedOutfitModel.fromRow(row);
  }

  Future<SavedOutfitModel> saveOutfit({
    required String name,
    required String topId,
    required String bottomId,
    required String occasion,
    bool isFavorite = false,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final trimmedName = name.trim().isEmpty ? 'Untitled Outfit' : name.trim();
    await _db.into(_db.savedOutfits).insert(
          SavedOutfitsCompanion.insert(
            id: id,
            name: trimmedName,
            topId: topId,
            bottomId: bottomId,
            occasion: occasion,
            isFavorite: Value(isFavorite),
            wornCount: const Value(0),
            createdAt: now,
          ),
        );
    return SavedOutfitModel(
      id: id,
      name: trimmedName,
      topId: topId,
      bottomId: bottomId,
      occasion: occasion,
      isFavorite: isFavorite,
      wornCount: 0,
      createdAt: now,
    );
  }

  Future<void> renameOutfit(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.savedOutfits)..where((t) => t.id.equals(id))).write(
      SavedOutfitsCompanion(name: Value(trimmed)),
    );
  }

  Future<void> updateOutfit(SavedOutfitModel outfit) async {
    await (_db.update(_db.savedOutfits)..where((t) => t.id.equals(outfit.id)))
        .write(
      SavedOutfitsCompanion(
        name: Value(outfit.name.trim()),
        occasion: Value(outfit.occasion),
        isFavorite: Value(outfit.isFavorite),
        topId: Value(outfit.topId),
        bottomId: Value(outfit.bottomId),
      ),
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await (_db.update(_db.savedOutfits)..where((t) => t.id.equals(id))).write(
      SavedOutfitsCompanion(isFavorite: Value(isFavorite)),
    );
  }

  Future<void> markAsWorn(String id) async {
    final existing = await getOutfitById(id);
    if (existing == null) return;
    await (_db.update(_db.savedOutfits)..where((t) => t.id.equals(id))).write(
      SavedOutfitsCompanion(
        wornCount: Value(existing.wornCount + 1),
        lastWornAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteOutfit(String id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.plannedOutfits)
            ..where((p) => p.outfitId.equals(id)))
          .go();
      await (_db.delete(_db.savedOutfits)..where((o) => o.id.equals(id))).go();
    });
  }

  /// Combines saved outfits with the current list of clothing items.
  static List<OutfitWithItems> hydrateOutfits(
    List<SavedOutfitModel> outfits,
    List<ClothingItemModel> items,
  ) {
    final byId = {for (final item in items) item.id: item};
    return outfits
        .map(
          (o) => OutfitWithItems(
            outfit: o,
            top: byId[o.topId],
            bottom: byId[o.bottomId],
          ),
        )
        .toList();
  }
}
