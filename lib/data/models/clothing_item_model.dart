import 'dart:convert';
import '../../core/constants.dart';
import '../db/app_database.dart';

class ClothingItemModel {
  const ClothingItemModel({
    required this.id,
    required this.imagePath,
    required this.category,
    required this.subtype,
    required this.colorTags,
    required this.styleTags,
    this.brand,
    this.notes,
    this.isFavorite = false,
    required this.createdAt,
  });

  final String id;
  final String imagePath;
  final ClothingCategory category;
  final String subtype;
  final List<String> colorTags;
  final List<String> styleTags;
  final String? brand;
  final String? notes;
  final bool isFavorite;
  final DateTime createdAt;

  factory ClothingItemModel.fromRow(ClothingItem row) {
    return ClothingItemModel(
      id: row.id,
      imagePath: row.imagePath,
      category: ClothingCategory.fromId(row.category),
      subtype: row.subtype,
      colorTags: _decodeList(row.colorTagsJson),
      styleTags: _decodeList(row.styleTagsJson),
      brand: row.brand,
      notes: row.notes,
      isFavorite: row.isFavorite,
      createdAt: row.createdAt,
    );
  }

  ClothingItemModel copyWith({
    String? id,
    String? imagePath,
    ClothingCategory? category,
    String? subtype,
    List<String>? colorTags,
    List<String>? styleTags,
    String? brand,
    bool clearBrand = false,
    String? notes,
    bool clearNotes = false,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return ClothingItemModel(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      subtype: subtype ?? this.subtype,
      colorTags: colorTags ?? this.colorTags,
      styleTags: styleTags ?? this.styleTags,
      brand: clearBrand ? null : (brand ?? this.brand),
      notes: clearNotes ? null : (notes ?? this.notes),
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static List<String> _decodeList(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }
}
