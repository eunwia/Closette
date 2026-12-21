import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:closette/core/constants.dart';
import 'package:closette/data/db/app_database.dart';
import 'package:closette/data/repositories/closet_repository.dart';
import 'package:closette/data/repositories/outfit_repository.dart';
import 'package:closette/data/repositories/planner_repository.dart';

void main() {
  late AppDatabase db;
  late ClosetRepository closetRepo;
  late OutfitRepository outfitRepo;
  late PlannerRepository plannerRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    closetRepo = ClosetRepository(db);
    outfitRepo = OutfitRepository(db);
    plannerRepo = PlannerRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('ClosetRepository', () {
    test('adds, updates, favorites, and deletes clothing items', () async {
      final top = await closetRepo.addItem(
        imagePath: '/tmp/top.jpg',
        category: ClothingCategory.top,
        subtype: 'T-Shirt',
        colorTags: const ['Cream', 'Powder Blue'],
        styleTags: const ['Casual'],
        brand: 'Uniqlo',
      );

      var items = await closetRepo.getAllItems();
      expect(items.length, 1);
      expect(items.first.subtype, 'T-Shirt');
      expect(items.first.isFavorite, isFalse);

      await closetRepo.toggleFavorite(top.id, true);
      final updated = await closetRepo.getItemById(top.id);
      expect(updated?.isFavorite, isTrue);

      await closetRepo.updateItem(updated!.copyWith(subtype: 'Blouse'));
      final renamed = await closetRepo.getItemById(top.id);
      expect(renamed?.subtype, 'Blouse');

      await closetRepo.deleteItem(top.id, deleteFile: false);
      items = await closetRepo.getAllItems();
      expect(items, isEmpty);
    });
  });

  group('OutfitRepository & PlannerRepository', () {
    test('saves outfit, marks worn, plans date, and cascades on item delete',
        () async {
      final top = await closetRepo.addItem(
        imagePath: '/tmp/top.jpg',
        category: ClothingCategory.top,
        subtype: 'Hoodie',
      );
      final bottom = await closetRepo.addItem(
        imagePath: '/tmp/bottom.jpg',
        category: ClothingCategory.bottom,
        subtype: 'Jeans',
      );

      final outfit = await outfitRepo.saveOutfit(
        name: 'Coffee Run',
        topId: top.id,
        bottomId: bottom.id,
        occasion: 'Coffee Run',
      );

      expect(outfit.wornCount, 0);
      final day1 = DateTime(2026, 12, 21, 9, 0);
      final firstLog = await outfitRepo.markAsWorn(outfit.id, date: day1);
      expect(firstLog, isTrue);

      // Calling markAsWorn again on the same day should be ignored.
      final duplicateLog = await outfitRepo.markAsWorn(
        outfit.id,
        date: DateTime(2026, 12, 21, 20, 0),
      );
      expect(duplicateLog, isFalse);

      final wornOutfit = await outfitRepo.getOutfitById(outfit.id);
      expect(wornOutfit?.wornCount, 1);
      expect(wornOutfit?.lastWornAt, isNotNull);

      // Calling markAsWorn on a subsequent day increments wornCount.
      final nextDayLog = await outfitRepo.markAsWorn(
        outfit.id,
        date: DateTime(2026, 12, 22, 9, 0),
      );
      expect(nextDayLog, isTrue);
      expect((await outfitRepo.getOutfitById(outfit.id))?.wornCount, 2);

      await outfitRepo.renameOutfit(outfit.id, 'Morning Matcha');
      final renamed = await outfitRepo.getOutfitById(outfit.id);
      expect(renamed?.name, 'Morning Matcha');

      final date = DateTime(2026, 12, 20);
      await plannerRepo.assignOutfitToDate(date: date, outfitId: outfit.id);
      final plan = await plannerRepo.getPlanForDate(date);
      expect(plan?.outfitId, outfit.id);

      // Deleting an item cascades to outfits & planned outfits referencing it.
      await closetRepo.deleteItem(top.id, deleteFile: false);
      expect(await outfitRepo.getAllOutfits(), isEmpty);
      expect(await plannerRepo.getPlanForDate(date), isNull);
    });
  });
}
