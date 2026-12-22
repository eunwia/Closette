import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:closette/core/constants.dart';
import 'package:closette/core/theme.dart';
import 'package:closette/data/models/clothing_item_model.dart';
import 'package:closette/data/models/planned_outfit_model.dart';
import 'package:closette/data/models/saved_outfit_model.dart';
import 'package:closette/data/providers/database_providers.dart';
import 'package:closette/features/planner/presentation/home_screen.dart';
import 'package:closette/features/planner/presentation/plan_outfit_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'HomeScreen displays monthly sticker calendar, month log, and Week/Month toggle',
      (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = PlannedOutfitModel.formatDateKey(today);

    final top = ClothingItemModel(
      id: 'top-1',
      imagePath: '',
      category: ClothingCategory.top,
      subtype: 'Sweater',
      colorTags: const ['Cream'],
      styleTags: const ['Cozy'],
      createdAt: today,
    );
    final bottom = ClothingItemModel(
      id: 'bottom-1',
      imagePath: '',
      category: ClothingCategory.bottom,
      subtype: 'Jeans',
      colorTags: const ['Denim'],
      styleTags: const ['Casual'],
      createdAt: today,
    );
    final outfit = SavedOutfitModel(
      id: 'outfit-1',
      name: 'Cozy Coffee Run',
      topId: top.id,
      bottomId: bottom.id,
      occasion: 'Coffee Run',
      wornCount: 3,
      createdAt: today,
    );
    final plan = PlannedOutfitModel(
      id: 'plan-1',
      dateKey: todayKey,
      outfitId: outfit.id,
      createdAt: today,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clothingItemsStreamProvider.overrideWith(
            (ref) => Stream.value([top, bottom]),
          ),
          hydratedOutfitsProvider.overrideWithValue(
            AsyncValue.data([
              OutfitWithItems(outfit: outfit, top: top, bottom: bottom),
            ]),
          ),
          plannedOutfitsStreamProvider.overrideWith(
            (ref) => Stream.value([plan]),
          ),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(DateFormat.yMMMM().format(today)), findsOneWidget);

    // Scroll down to verify the Hero card & Monthly Log
    final logFinder = find.text('${DateFormat.MMMM().format(today)} Log');
    await tester.scrollUntilVisible(
      logFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Cozy Coffee Run'), findsWidgets);
    expect(logFinder, findsOneWidget);

    // Scroll back up and toggle Minimize / Maximize
    await tester.scrollUntilVisible(
      find.text('Minimize'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minimize'));
    await tester.pumpAndSettle();
    expect(find.text(DateFormat.yMMMM().format(today)), findsNothing);
    expect(find.text('Maximize'), findsOneWidget);

    await tester.tap(find.text('Maximize'));
    await tester.pumpAndSettle();
    expect(find.text(DateFormat.yMMMM().format(today)), findsOneWidget);
  });

  testWidgets(
      'Tapping Change opens full-screen PlanOutfitScreen with search, filters, and view toggle',
      (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = PlannedOutfitModel.formatDateKey(today);

    final top = ClothingItemModel(
      id: 'top-1',
      imagePath: '',
      category: ClothingCategory.top,
      subtype: 'Sweater',
      colorTags: const ['Cream'],
      styleTags: const ['Cozy'],
      createdAt: today,
    );
    final bottom = ClothingItemModel(
      id: 'bottom-1',
      imagePath: '',
      category: ClothingCategory.bottom,
      subtype: 'Jeans',
      colorTags: const ['Denim'],
      styleTags: const ['Casual'],
      createdAt: today,
    );
    final outfit1 = SavedOutfitModel(
      id: 'outfit-1',
      name: 'Cozy Coffee Run',
      topId: top.id,
      bottomId: bottom.id,
      occasion: 'Coffee Run',
      isFavorite: true,
      wornCount: 3,
      createdAt: today,
    );
    final outfit2 = SavedOutfitModel(
      id: 'outfit-2',
      name: 'Office Chic',
      topId: top.id,
      bottomId: bottom.id,
      occasion: 'Work',
      wornCount: 1,
      createdAt: today,
    );
    final plan = PlannedOutfitModel(
      id: 'plan-1',
      dateKey: todayKey,
      outfitId: outfit1.id,
      createdAt: today,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clothingItemsStreamProvider.overrideWith(
            (ref) => Stream.value([top, bottom]),
          ),
          hydratedOutfitsProvider.overrideWithValue(
            AsyncValue.data([
              OutfitWithItems(outfit: outfit1, top: top, bottom: bottom),
              OutfitWithItems(outfit: outfit2, top: top, bottom: bottom),
            ]),
          ),
          plannedOutfitsStreamProvider.overrideWith(
            (ref) => Stream.value([plan]),
          ),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final changeButton = find.text('Change');
    await tester.scrollUntilVisible(
      changeButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(changeButton);
    await tester.pumpAndSettle();

    expect(find.byType(PlanOutfitScreen), findsOneWidget);
    expect(
      find.text('Plan for ${DateFormat.MMMEd().format(today)}'),
      findsOneWidget,
    );
    expect(find.text('Cozy Coffee Run'), findsOneWidget);
    expect(find.text('Office Chic'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);

    // Filter by Work occasion
    await tester.tap(find.widgetWithText(FilterChip, 'Work'));
    await tester.pumpAndSettle();
    expect(find.text('Cozy Coffee Run'), findsNothing);
    expect(find.text('Office Chic'), findsOneWidget);

    // Switch to large card view
    await tester.tap(find.byTooltip('Large cards'));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
  });
}
