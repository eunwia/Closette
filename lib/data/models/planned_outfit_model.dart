import 'package:intl/intl.dart';
import '../db/app_database.dart';
import 'saved_outfit_model.dart';

class PlannedOutfitModel {
  const PlannedOutfitModel({
    required this.id,
    required this.dateKey,
    required this.outfitId,
    required this.createdAt,
  });

  final String id;
  final String dateKey;
  final String outfitId;
  final DateTime createdAt;

  static final DateFormat _keyFormat = DateFormat('yyyy-MM-dd');

  static String formatDateKey(DateTime date) =>
      _keyFormat.format(DateTime(date.year, date.month, date.day));

  factory PlannedOutfitModel.fromRow(PlannedOutfit row) {
    return PlannedOutfitModel(
      id: row.id,
      dateKey: row.dateKey,
      outfitId: row.outfitId,
      createdAt: row.createdAt,
    );
  }
}

class PlannedOutfitDetail {
  const PlannedOutfitDetail({
    required this.plan,
    this.outfitWithItems,
  });

  final PlannedOutfitModel plan;
  final OutfitWithItems? outfitWithItems;
}
