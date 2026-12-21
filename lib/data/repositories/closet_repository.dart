import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants.dart';
import '../../core/utils/image_helper.dart';
import '../db/app_database.dart';
import '../models/clothing_item_model.dart';

class ClosetRepository {
  ClosetRepository(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<ClothingItemModel>> watchAllItems() {
    final query = _db.select(_db.clothingItems)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map(
          (rows) => rows.map(ClothingItemModel.fromRow).toList(),
        );
  }

  Future<List<ClothingItemModel>> getAllItems() async {
    final query = _db.select(_db.clothingItems)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(ClothingItemModel.fromRow).toList();
  }

  Future<ClothingItemModel?> getItemById(String id) async {
    final query = _db.select(_db.clothingItems)
      ..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : ClothingItemModel.fromRow(row);
  }

  Future<ClothingItemModel> addItem({
    required String imagePath,
    required ClothingCategory category,
    required String subtype,
    List<String> colorTags = const [],
    List<String> styleTags = const [],
    String? brand,
    String? notes,
    bool isFavorite = false,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.clothingItems).insert(
          ClothingItemsCompanion.insert(
            id: id,
            imagePath: imagePath,
            category: category.id,
            subtype: subtype,
            colorTagsJson: Value(jsonEncode(colorTags)),
            styleTagsJson: Value(jsonEncode(styleTags)),
            brand: Value(brand?.trim().isEmpty == true ? null : brand?.trim()),
            notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
            isFavorite: Value(isFavorite),
            createdAt: now,
          ),
        );
    return ClothingItemModel(
      id: id,
      imagePath: imagePath,
      category: category,
      subtype: subtype,
      colorTags: colorTags,
      styleTags: styleTags,
      brand: brand?.trim().isEmpty == true ? null : brand?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      isFavorite: isFavorite,
      createdAt: now,
    );
  }

  Future<void> updateItem(ClothingItemModel item) async {
    await (_db.update(_db.clothingItems)..where((t) => t.id.equals(item.id)))
        .write(
      ClothingItemsCompanion(
        imagePath: Value(item.imagePath),
        category: Value(item.category.id),
        subtype: Value(item.subtype),
        colorTagsJson: Value(jsonEncode(item.colorTags)),
        styleTagsJson: Value(jsonEncode(item.styleTags)),
        brand: Value(
          item.brand?.trim().isEmpty == true ? null : item.brand?.trim(),
        ),
        notes: Value(
          item.notes?.trim().isEmpty == true ? null : item.notes?.trim(),
        ),
        isFavorite: Value(item.isFavorite),
      ),
    );
  }

  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await (_db.update(_db.clothingItems)..where((t) => t.id.equals(id))).write(
      ClothingItemsCompanion(isFavorite: Value(isFavorite)),
    );
  }

  Future<void> deleteItem(
    String id, {
    bool deleteFile = true,
  }) async {
    final existing = await getItemById(id);
    await _db.transaction(() async {
      // Find outfits referencing this item so planned outfits stay consistent.
      final affectedOutfits = await (_db.select(_db.savedOutfits)
            ..where((o) => o.topId.equals(id) | o.bottomId.equals(id)))
          .get();
      for (final outfit in affectedOutfits) {
        await (_db.delete(_db.plannedOutfits)
              ..where((p) => p.outfitId.equals(outfit.id)))
            .go();
      }
      await (_db.delete(_db.savedOutfits)
            ..where((o) => o.topId.equals(id) | o.bottomId.equals(id)))
          .go();
      await (_db.delete(_db.clothingItems)..where((t) => t.id.equals(id))).go();
    });

    if (deleteFile && existing != null) {
      await ImageHelper.deleteImageFile(existing.imagePath);
    }
  }

  /// Deletes multiple clothing items and any saved/planned outfits referencing them.
  Future<void> deleteItems(
    Iterable<String> ids, {
    bool deleteFiles = true,
  }) async {
    final idList = ids.toSet().toList();
    if (idList.isEmpty) return;

    final existingItems = await (_db.select(_db.clothingItems)
          ..where((t) => t.id.isIn(idList)))
        .get();

    await _db.transaction(() async {
      final affectedOutfits = await (_db.select(_db.savedOutfits)
            ..where((o) => o.topId.isIn(idList) | o.bottomId.isIn(idList)))
          .get();
      final affectedOutfitIds = affectedOutfits.map((o) => o.id).toList();
      if (affectedOutfitIds.isNotEmpty) {
        await (_db.delete(_db.plannedOutfits)
              ..where((p) => p.outfitId.isIn(affectedOutfitIds)))
            .go();
        await (_db.delete(_db.savedOutfits)
              ..where((o) => o.id.isIn(affectedOutfitIds)))
            .go();
      }
      await (_db.delete(_db.clothingItems)..where((t) => t.id.isIn(idList)))
          .go();
    });

    if (deleteFiles) {
      for (final item in existingItems) {
        await ImageHelper.deleteImageFile(item.imagePath);
      }
    }
  }
}
