import '../db/app_database.dart';
import 'clothing_item_model.dart';

class SavedOutfitModel {
  const SavedOutfitModel({
    required this.id,
    required this.name,
    required this.topId,
    required this.bottomId,
    required this.occasion,
    this.isFavorite = false,
    this.wornCount = 0,
    this.lastWornAt,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String topId;
  final String bottomId;
  final String occasion;
  final bool isFavorite;
  final int wornCount;
  final DateTime? lastWornAt;
  final DateTime createdAt;

  factory SavedOutfitModel.fromRow(SavedOutfit row) {
    return SavedOutfitModel(
      id: row.id,
      name: row.name,
      topId: row.topId,
      bottomId: row.bottomId,
      occasion: row.occasion,
      isFavorite: row.isFavorite,
      wornCount: row.wornCount,
      lastWornAt: row.lastWornAt,
      createdAt: row.createdAt,
    );
  }

  SavedOutfitModel copyWith({
    String? id,
    String? name,
    String? topId,
    String? bottomId,
    String? occasion,
    bool? isFavorite,
    int? wornCount,
    DateTime? lastWornAt,
    DateTime? createdAt,
  }) {
    return SavedOutfitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      topId: topId ?? this.topId,
      bottomId: bottomId ?? this.bottomId,
      occasion: occasion ?? this.occasion,
      isFavorite: isFavorite ?? this.isFavorite,
      wornCount: wornCount ?? this.wornCount,
      lastWornAt: lastWornAt ?? this.lastWornAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Outfit paired with its resolved top and bottom items (if still present).
class OutfitWithItems {
  const OutfitWithItems({
    required this.outfit,
    this.top,
    this.bottom,
  });

  final SavedOutfitModel outfit;
  final ClothingItemModel? top;
  final ClothingItemModel? bottom;
}
