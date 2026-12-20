import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/providers/database_providers.dart';
import '../features/closet/presentation/closet_item_form_screen.dart';
import '../features/closet/presentation/closet_screen.dart';
import '../features/outfit_builder/presentation/outfit_builder_screen.dart';
import '../features/planner/presentation/home_screen.dart';
import '../features/profile/presentation/onboarding_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/settings_screen.dart';
import '../features/saved_outfits/presentation/outfit_detail_screen.dart';
import '../features/saved_outfits/presentation/saved_outfits_screen.dart';
import '../shared/widgets/closette_shell.dart';

abstract final class ClosetteRoutes {
  static const String home = '/';
  static const String closet = '/closet';
  static const String builder = '/builder';
  static const String outfits = '/outfits';
  static const String profile = '/profile';
  static const String onboarding = '/onboarding';
  static const String addItem = '/closet/add';
  static const String editItem = '/closet/edit/:id';
  static const String outfitDetail = '/outfits/:id';
  static const String settings = '/settings';
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<bool>(
    ref.read(onboardingCompletedProvider),
  );

  ref.listen<bool>(onboardingCompletedProvider, (_, next) {
    refreshNotifier.value = next;
  });

  final router = GoRouter(
    initialLocation: refreshNotifier.value
        ? ClosetteRoutes.home
        : ClosetteRoutes.onboarding,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final onboardingDone = ref.read(onboardingCompletedProvider);
      final isOnboarding = state.matchedLocation == ClosetteRoutes.onboarding;
      if (!onboardingDone && !isOnboarding) {
        return ClosetteRoutes.onboarding;
      }
      if (onboardingDone && isOnboarding) {
        return ClosetteRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: ClosetteRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ClosetteShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ClosetteRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ClosetteRoutes.closet,
                builder: (context, state) => const ClosetScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ClosetteRoutes.builder,
                builder: (context, state) => const OutfitBuilderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ClosetteRoutes.outfits,
                builder: (context, state) => const SavedOutfitsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ClosetteRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: ClosetteRoutes.addItem,
        builder: (context, state) => const ClosetItemFormScreen(),
      ),
      GoRoute(
        path: ClosetteRoutes.editItem,
        builder: (context, state) => ClosetItemFormScreen(
          itemId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: ClosetteRoutes.outfitDetail,
        builder: (context, state) => OutfitDetailScreen(
          outfitId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: ClosetteRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
