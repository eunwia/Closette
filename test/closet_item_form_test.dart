import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:closette/core/theme.dart';
import 'package:closette/data/providers/database_providers.dart';
import 'package:closette/features/closet/presentation/closet_item_form_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ClosetItemFormScreen renders sticky CTA and updates category/tags',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: ClosetteTheme.light(),
          home: const ClosetItemFormScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Sticky bottom CTA is immediately visible without scrolling
    expect(find.text('Add Photo & Save'), findsOneWidget);
    expect(find.text('T-Shirt'), findsOneWidget);

    // Switch Category from Top to Bottom updates subtypes
    await tester.ensureVisible(find.text('Bottom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bottom'));
    await tester.pumpAndSettle();
    expect(find.text('Jeans'), findsOneWidget);
    expect(find.text('T-Shirt'), findsNothing);
  });
}
