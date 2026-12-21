import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/models/saved_outfit_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../data/repositories/outfit_repository.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/rename_outfit_dialog.dart';

class OutfitDetailScreen extends ConsumerWidget {
  const OutfitDetailScreen({super.key, required this.outfitId});

  final String outfitId;

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    SavedOutfitModel outfit,
  ) async {
    final newName = await showRenameOutfitDialog(
      context,
      currentName: outfit.name,
    );

    if (newName != null && newName.isNotEmpty) {
      await ref.read(outfitRepositoryProvider).renameOutfit(outfit.id, newName);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavedOutfitModel outfit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Outfit?'),
        content: Text('Remove "${outfit.name}" from your saved outfits?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(outfitRepositoryProvider).deleteOutfit(outfit.id);
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.closetteColors;
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);

    return outfitsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(body: Center(child: Text('Error: $err'))),
      data: (list) {
        final match = list.where((e) => e.outfit.id == outfitId).firstOrNull;
        if (match == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Outfit not found.')),
          );
        }

        final outfit = match.outfit;
        final lastWorn = outfit.lastWornAt != null
            ? DateFormat.MMMd().format(outfit.lastWornAt!)
            : 'Never';

        return Scaffold(
          appBar: AppBar(
            title: Text(outfit.name),
            actions: [
              IconButton(
                tooltip: 'Favorite',
                onPressed: () => ref
                    .read(outfitRepositoryProvider)
                    .toggleFavorite(outfit.id, !outfit.isFavorite),
                icon: Icon(
                  outfit.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: outfit.isFavorite ? colors.cherryRed : colors.softBrown,
                ),
              ),
              IconButton(
                tooltip: 'Rename',
                onPressed: () => _rename(context, ref, outfit),
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () => _delete(context, ref, outfit),
                icon: Icon(Icons.delete_outline_rounded, color: colors.cherryRed),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(ClosetteSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClosetteCard(
                  padding: const EdgeInsets.all(ClosetteSpacing.md),
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1.15,
                        child: ClosetteImage(
                          imagePath: match.top?.imagePath,
                          borderRadius: ClosetteRadii.md,
                        ),
                      ),
                      const SizedBox(height: ClosetteSpacing.sm),
                      AspectRatio(
                        aspectRatio: 1.15,
                        child: ClosetteImage(
                          imagePath: match.bottom?.imagePath,
                          borderRadius: ClosetteRadii.md,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 240.ms),
                const SizedBox(height: ClosetteSpacing.lg),
                Wrap(
                  spacing: ClosetteSpacing.sm,
                  runSpacing: ClosetteSpacing.sm,
                  children: [
                    Chip(
                      avatar: Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: colors.cobaltBlue,
                      ),
                      label: Text(outfit.occasion),
                    ),
                    Chip(
                      avatar: Icon(
                        Icons.checkroom_rounded,
                        size: 16,
                        color: colors.cherryRed,
                      ),
                      label: Text('Worn ${outfit.wornCount} times'),
                    ),
                    Chip(
                      label: Text('Last worn: $lastWorn'),
                    ),
                  ],
                ),
                const SizedBox(height: ClosetteSpacing.xl),
                Builder(
                  builder: (context) {
                    final alreadyWornToday = OutfitRepository.isWornOnDate(
                      outfit.lastWornAt,
                      DateTime.now(),
                    );
                    return ElevatedButton.icon(
                      onPressed: alreadyWornToday
                          ? null
                          : () async {
                              final logged = await ref
                                  .read(outfitRepositoryProvider)
                                  .markAsWorn(outfit.id);
                              await ref
                                  .read(plannerRepositoryProvider)
                                  .assignOutfitToDate(
                                    date: DateTime.now(),
                                    outfitId: outfit.id,
                                  );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    logged
                                        ? 'Logged! Added to today\'s calendar.'
                                        : 'Already marked as worn today.',
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.check_circle_rounded),
                      label: Text(
                        alreadyWornToday
                            ? 'Already Worn Today'
                            : 'Mark as Worn Today',
                      ),
                    );
                  },
                ),
                const SizedBox(height: ClosetteSpacing.md),
                OutlinedButton.icon(
                  onPressed: (match.top != null && match.bottom != null)
                      ? () {
                          ref.read(builderTargetProvider.notifier).setTarget(
                                BuilderTargetOutfit(
                                  topId: match.top!.id,
                                  bottomId: match.bottom!.id,
                                ),
                              );
                          context.go(ClosetteRoutes.builder);
                        }
                      : null,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Edit in Builder'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
