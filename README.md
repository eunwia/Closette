# Closette

A cozy, café-inspired digital closet and outfit-matching Flutter app.

## Features
- **Digital Closet**: Photograph or import tops and bottoms with a crop & confirm step, optional on-device background removal (`google_mlkit_subject_segmentation` with graceful fallback), search, category tabs (All / Tops / Bottoms), style & favorite filters, and edit/delete management.
- **Outfit Builder**: Independent horizontal `PageView` carousels for Tops and Bottoms, Shuffle with smooth animations, Lock Top / Lock Bottom, haptic feedback, and a Save Outfit bottom sheet with occasion tags.
- **Saved Outfits**: Browse saved outfits with top + bottom composites, filter by favorites or occasion, rename, delete, mark as worn, and jump back into the builder with **Edit in Builder**.
- **Home & Week Planner**: Friendly greeting, "Today's outfit" and "Add new item" café banner cards, and a 7-day week view to assign outfits to dates.
- **Wardrobe Insights & Settings**: Track total pieces, most worn outfit, pieces never used in any outfit, favorite colors, 3-screen onboarding, and data reset.

## Architecture
- `lib/core/` — Theme (`ClosetteTheme`, `ClosetteColors`), constants, GoRouter setup, image compression/background-removal and permission helpers
- `lib/data/` — Drift SQLite schema (`AppDatabase`), domain models, repositories (`ClosetRepository`, `OutfitRepository`, `PlannerRepository`), and Riverpod providers
- `lib/features/` — `closet`, `outfit_builder`, `saved_outfits`, `planner`, `profile`
- `lib/shared/widgets/` — Café cards, floating powder-blue pill bottom navigation bar, safe local image widget, and mascot illustration

## Setup & Running
1. Install Flutter (stable) and ensure Android/iOS toolchains are configured.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. (If modifying Drift tables) regenerate database code:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Run static analysis and tests:
   ```bash
   flutter analyze
   flutter test
   ```
5. Run on a connected device or emulator:
   ```bash
   flutter run
   ```
