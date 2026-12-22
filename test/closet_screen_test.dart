import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:closette/core/constants.dart';
import 'package:closette/core/theme.dart';
import 'package:closette/data/db/app_database.dart';
import 'package:closette/data/models/clothing_item_model.dart';
import 'package:closette/data/providers/database_providers.dart';
import 'package:closette/data/repositories/closet_repository.dart';
import 'package:closette/features/closet/presentation/closet_screen.dart';

class _SpyClosetRepository extends ClosetRepository {
  _SpyClosetRepository()
      : super(AppDatabase.forTesting(NativeDatabase.memory()));

  final List<String> deletedIds = [];
  final List<List<String>> bulkDeletedBatches = [];

  @override
  Future<void> deleteItem(String id, {bool deleteFile = true}) async {
    deletedIds.add(id);
  }

  @override
  Future<void> deleteItems(
    Iterable<String> ids, {
    bool deleteFiles = true,
  }) async {
    bulkDeletedBatches.add(ids.toList());
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ClosetScreen supports single-card delete and long-press bulk delete',
      (tester) async {
    final spyRepo = _SpyClosetRepository();
    final now = DateTime(2026, 12, 21);
    final items = [
      ClothingItemModel(
        id: 'item-1',
        imagePath: '',
        category: ClothingCategory.top,
        subtype: 'Cardigan',
        colorTags: const ['Cream'],
        styleTags: const ['Cozy'],
        createdAt: now,
      ),
      ClothingItemModel(
        id: 'item-2',
        imagePath: '',
        category: ClothingCategory.bottom,
        subtype: 'Jeans',
        colorTags: const ['Denim'],
        styleTags: const ['Casual'],
        createdAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clothingItemsStreamProvider.overrideWith(
            (ref) => Stream.value(items),
          ),
          closetRepositoryProvider.overrideWithValue(spyRepo),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const ClosetScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Single-card delete button
    await tester.tap(find.bySemanticsLabel('Delete Cardigan'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from Closet?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(spyRepo.deletedIds, equals(['item-1']));

    // 2. Long-press enters bulk selection mode
    await tester.ensureVisible(find.text('Cardigan'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Cardigan'));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);

    // Tap second card to select it too
    await tester.ensureVisible(find.text('Jeans'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jeans'));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.text('Delete (2)'), findsOneWidget);

    // Confirm bulk delete
    await tester.tap(find.text('Delete (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Delete 2 Pieces?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(spyRepo.bulkDeletedBatches.length, 1);
    expect(spyRepo.bulkDeletedBatches.first, containsAll(['item-1', 'item-2']));
  });

  testWidgets('Selected FilterChip has high-contrast text and background',
      (tester) async {
    final now = DateTime(2026, 12, 21);
    final items = [
      ClothingItemModel(
        id: 'item-1',
        imagePath: '',
        category: ClothingCategory.top,
        subtype: 'Cardigan',
        colorTags: const ['Cream'],
        styleTags: const ['Casual'],
        isFavorite: true,
        createdAt: now,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clothingItemsStreamProvider.overrideWith((ref) => Stream.value(items)),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const ClosetScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Casual'));
    await tester.pumpAndSettle();

    final casualChipLabel = find.descendant(
      of: find.widgetWithText(FilterChip, 'Casual'),
      matching: find.text('Casual'),
    );
    final defaultStyle = DefaultTextStyle.of(
      tester.element(casualChipLabel),
    ).style;
    final chipTheme = ClosetteTheme.light().chipTheme;
    expect(chipTheme.selectedColor, ClosetteColors.light.powderBlue);
    expect(chipTheme.checkmarkColor, ClosetteColors.light.inkBlack);
    expect(defaultStyle.color, ClosetteColors.light.inkBlack);
    expect(defaultStyle.color, isNot(chipTheme.selectedColor));

    // Selecting Favorites should not show a checkmark icon
    await tester.tap(find.widgetWithText(FilterChip, 'Favorites'));
    await tester.pumpAndSettle();
    final favChip = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Favorites'),
    );
    expect(favChip.showCheckmark, isFalse);
  });
}
