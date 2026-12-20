import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../db/app_database.dart';
import '../models/clothing_item_model.dart';
import '../models/planned_outfit_model.dart';
import '../models/saved_outfit_model.dart';
import '../repositories/closet_repository.dart';
import '../repositories/outfit_repository.dart';
import '../repositories/planner_repository.dart';

/// Overridden in main() with the initialized SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final closetRepositoryProvider = Provider<ClosetRepository>((ref) {
  return ClosetRepository(ref.watch(appDatabaseProvider));
});

final outfitRepositoryProvider = Provider<OutfitRepository>((ref) {
  return OutfitRepository(ref.watch(appDatabaseProvider));
});

final plannerRepositoryProvider = Provider<PlannerRepository>((ref) {
  return PlannerRepository(ref.watch(appDatabaseProvider));
});

/// Live stream of all clothing items, newest first.
final clothingItemsStreamProvider =
    StreamProvider<List<ClothingItemModel>>((ref) {
  return ref.watch(closetRepositoryProvider).watchAllItems();
});

/// Live stream of all saved outfits, newest first.
final savedOutfitsStreamProvider =
    StreamProvider<List<SavedOutfitModel>>((ref) {
  return ref.watch(outfitRepositoryProvider).watchAllOutfits();
});

/// Live hydrated outfits combining outfits with their top & bottom items.
final hydratedOutfitsProvider = Provider<AsyncValue<List<OutfitWithItems>>>((ref) {
  final outfitsAsync = ref.watch(savedOutfitsStreamProvider);
  final itemsAsync = ref.watch(clothingItemsStreamProvider);

  return outfitsAsync.when(
    loading: () => const AsyncValue.loading(),
    error: AsyncValue.error,
    data: (outfits) => itemsAsync.when(
      loading: () => const AsyncValue.loading(),
      error: AsyncValue.error,
      data: (items) => AsyncValue.data(
        OutfitRepository.hydrateOutfits(outfits, items),
      ),
    ),
  );
});

/// Live stream of all planned outfits by date.
final plannedOutfitsStreamProvider =
    StreamProvider<List<PlannedOutfitModel>>((ref) {
  return ref.watch(plannerRepositoryProvider).watchAllPlans();
});

/// Toggle for optional ML Kit background removal.
class BgRemovalToggleNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(ClosettePrefsKeys.bgRemovalEnabled) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(ClosettePrefsKeys.bgRemovalEnabled, enabled);
  }
}

final bgRemovalEnabledProvider =
    NotifierProvider<BgRemovalToggleNotifier, bool>(
  BgRemovalToggleNotifier.new,
);

/// Tracks whether onboarding has been completed.
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(ClosettePrefsKeys.onboardingCompleted) ?? false;
  }

  Future<void> completeOnboarding() async {
    state = true;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(ClosettePrefsKeys.onboardingCompleted, true);
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

/// Optional target outfit when user taps "Edit in builder" from Saved Outfits.
class BuilderTargetOutfit {
  const BuilderTargetOutfit({
    required this.topId,
    required this.bottomId,
  });

  final String topId;
  final String bottomId;
}

class BuilderTargetNotifier extends Notifier<BuilderTargetOutfit?> {
  @override
  BuilderTargetOutfit? build() => null;

  void setTarget(BuilderTargetOutfit? target) {
    state = target;
  }

  void clear() {
    state = null;
  }
}

final builderTargetProvider =
    NotifierProvider<BuilderTargetNotifier, BuilderTargetOutfit?>(
  BuilderTargetNotifier.new,
);
