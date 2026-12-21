import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:closette/core/constants.dart';
import 'package:closette/core/theme.dart';
import 'package:closette/data/db/app_database.dart';
import 'package:closette/data/models/clothing_item_model.dart';
import 'package:closette/data/models/saved_outfit_model.dart';
import 'package:closette/data/providers/database_providers.dart';
import 'package:closette/data/repositories/outfit_repository.dart';
import 'package:closette/features/outfit_builder/presentation/outfit_builder_screen.dart';

class _SpyOutfitRepository extends OutfitRepository {
  _SpyOutfitRepository()
      : super(AppDatabase.forTesting(NativeDatabase.memory()));

  final List<SavedOutfitModel> saved = [];

  @override
  Future<SavedOutfitModel> saveOutfit({
    required String name,
    required String topId,
    required String bottomId,
    required String occasion,
    bool isFavorite = false,
  }) async {
    final model = SavedOutfitModel(
      id: 'outfit-${saved.length + 1}',
      name: name,
      topId: topId,
      bottomId: bottomId,
      occasion: occasion,
      isFavorite: isFavorite,
      createdAt: DateTime.now(),
    );
    saved.add(model);
    return model;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('OutfitBuilderScreen shows empty state when closet is empty',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clothingItemsStreamProvider.overrideWith(
            (ref) => Stream.value(const <ClothingItemModel>[]),
          ),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const OutfitBuilderScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Ready to mix & match?'), findsOneWidget);
  });

  testWidgets(
      'OutfitBuilderScreen displays tops & bottoms, locks top, and saves outfit',
      (tester) async {
    final spyRepo = _SpyOutfitRepository();
    final now = DateTime(2026, 12, 20);
    final items = [
      ClothingItemModel(
        id: 'top-1',
        imagePath: '',
        category: ClothingCategory.top,
        subtype: 'Cardigan',
        colorTags: const ['Cream'],
        styleTags: const ['Cozy'],
        createdAt: now,
      ),
      ClothingItemModel(
        id: 'bottom-1',
        imagePath: '',
        category: ClothingCategory.bottom,
        subtype: 'Pleated Skirt',
        colorTags: const ['Powder Blue'],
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
          outfitRepositoryProvider.overrideWithValue(spyRepo),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const OutfitBuilderScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Cardigan'), findsOneWidget);
    expect(find.text('Pleated Skirt'), findsOneWidget);
    expect(find.text('Save Outfit'), findsOneWidget);

    // Toggle Lock on Tops
    await tester.tap(find.text('Lock').first);
    await tester.pumpAndSettle();
    expect(find.text('Locked'), findsOneWidget);

    // Open Save Outfit bottom sheet and save
    await tester.tap(find.text('Save Outfit'));
    await tester.pumpAndSettle();
    expect(find.text('Save This Outfit'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Outfit').last);
    await tester.pumpAndSettle();

    expect(spyRepo.saved.length, 1);
    expect(spyRepo.saved.first.name, 'Cardigan & Pleated Skirt');
  });

  testWidgets('OutfitBuilderScreen switches to Model try-on view and swaps preset',
      (tester) async {
    final now = DateTime(2026, 12, 20);
    final items = [
      ClothingItemModel(
        id: 'top-1',
        imagePath: '',
        category: ClothingCategory.top,
        subtype: 'Blouse',
        colorTags: const ['Cream'],
        styleTags: const ['Chic'],
        createdAt: now,
      ),
      ClothingItemModel(
        id: 'bottom-1',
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
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const OutfitBuilderScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Switch to Model view
    await tester.tap(find.text('Model'));
    await tester.pumpAndSettle();

    expect(find.text('Drag or pinch clothes to adjust fit'), findsOneWidget);
    expect(find.text('Mei'), findsOneWidget);
    expect(find.text('Top Front'), findsOneWidget);

    // Toggle layer order to bring Bottom in front
    await tester.tap(find.text('Top Front'));
    await tester.pumpAndSettle();
    expect(find.text('Bottom Front'), findsOneWidget);

    // Open model picker and choose Sora
    await tester.tap(find.text('Mei'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Model'), findsOneWidget);

    await tester.tap(find.text('Sora'));
    await tester.pumpAndSettle();
    expect(find.text('Sora'), findsOneWidget);
  });
}
