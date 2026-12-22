import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/models/saved_outfit_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';
import '../../../shared/widgets/rename_outfit_dialog.dart';

class SavedOutfitsScreen extends ConsumerStatefulWidget {
  const SavedOutfitsScreen({super.key});

  @override
  ConsumerState<SavedOutfitsScreen> createState() => _SavedOutfitsScreenState();
}

class _SavedOutfitsScreenState extends ConsumerState<SavedOutfitsScreen> {
  bool _favoritesOnly = false;
  String? _selectedOccasion;

  Future<void> _renameOutfit(SavedOutfitModel outfit) async {
    final newName = await showRenameOutfitDialog(
      context,
      currentName: outfit.name,
    );

    if (newName != null && newName.isNotEmpty && mounted) {
      await ref.read(outfitRepositoryProvider).renameOutfit(outfit.id, newName);
    }
  }

  Future<void> _deleteOutfit(SavedOutfitModel outfit) async {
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

    if (confirmed == true && mounted) {
      await ref.read(outfitRepositoryProvider).deleteOutfit(outfit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Outfits'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: ClosetteSpacing.sm),
                  child: FilterChip(
                    showCheckmark: false,
                    avatar: Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color:
                          _favoritesOnly ? colors.cherryRed : colors.deepBlue,
                    ),
                    label: const Text('Favorites'),
                    selected: _favoritesOnly,
                    onSelected: (v) => setState(() => _favoritesOnly = v),
                  ),
                ),
                ...ClosetteOccasions.all.map((occ) {
                  return Padding(
                    padding: const EdgeInsets.only(right: ClosetteSpacing.sm),
                    child: FilterChip(
                      label: Text(occ),
                      selected: _selectedOccasion == occ,
                      onSelected: (v) => setState(
                        () => _selectedOccasion = v ? occ : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: ClosetteSpacing.sm),
          Expanded(
            child: outfitsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (allOutfits) {
                if (allOutfits.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: ClosetteEmptyState(
                      title: 'No saved outfits yet',
                      message:
                          'Head to the Outfit Builder to swipe, shuffle, and save your favorite combos!',
                      actionLabel: 'Open Builder',
                      onAction: () => context.go(ClosetteRoutes.builder),
                    ),
                  );
                }

                final filtered = allOutfits.where((entry) {
                  if (_favoritesOnly && !entry.outfit.isFavorite) return false;
                  if (_selectedOccasion != null &&
                      entry.outfit.occasion != _selectedOccasion) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: ClosetteEmptyState(
                      title: 'No outfits match',
                      message: 'Try clearing your occasion or favorite filter.',
                      actionLabel: 'Show All',
                      onAction: () => setState(() {
                        _favoritesOnly = false;
                        _selectedOccasion = null;
                      }),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    ClosetteSpacing.lg,
                    ClosetteSpacing.sm,
                    ClosetteSpacing.lg,
                    116,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: ClosetteSpacing.md,
                    crossAxisSpacing: ClosetteSpacing.md,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    return _OutfitGridCard(
                      entry: entry,
                      onTap: () => context.push('/outfits/${entry.outfit.id}'),
                      onToggleFavorite: () => ref
                          .read(outfitRepositoryProvider)
                          .toggleFavorite(
                            entry.outfit.id,
                            !entry.outfit.isFavorite,
                          ),
                      onRename: () => _renameOutfit(entry.outfit),
                      onDelete: () => _deleteOutfit(entry.outfit),
                    ).animate().fadeIn(
                          duration: 220.ms,
                          delay: (index.clamp(0, 8) * 30).ms,
                        );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OutfitGridCard extends StatelessWidget {
  const _OutfitGridCard({
    required this.entry,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onRename,
    required this.onDelete,
  });

  final OutfitWithItems entry;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final outfit = entry.outfit;

    return ClosetteCard(
      padding: const EdgeInsets.all(ClosetteSpacing.sm),
      onTap: onTap,
      onLongPress: () {
        showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.drive_file_rename_outline_rounded),
                  title: const Text('Rename'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onRename();
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.cherryRed,
                  ),
                  title: const Text('Delete'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onDelete();
                  },
                ),
              ],
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(ClosetteSpacing.sm),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.creamBackground,
                    colors.cardCream,
                  ],
                ),
                borderRadius: BorderRadius.circular(ClosetteRadii.md),
                border: Border.all(color: colors.hairline),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 48,
                        child: Center(
                          child: ClosetteImage(
                            imagePath: entry.top?.imagePath,
                            fit: BoxFit.contain,
                            borderRadius: ClosetteRadii.sm,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        flex: 52,
                        child: Center(
                          child: ClosetteImage(
                            imagePath: entry.bottom?.imagePath,
                            fit: BoxFit.contain,
                            borderRadius: ClosetteRadii.sm,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Material(
                      color: colors.creamBackground.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      elevation: 1,
                      shadowColor: colors.warmShadow,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onToggleFavorite,
                        child: SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(
                            outfit.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 18,
                            color: outfit.isFavorite
                                ? colors.cherryRed
                                : colors.softBrownMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ClosetteSpacing.sm),
          Text(
            outfit.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (entry.top != null || entry.bottom != null) ...[
            const SizedBox(height: 2),
            Text(
              [
                if (entry.top != null) entry.top!.subtype,
                if (entry.bottom != null) entry.bottom!.subtype,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.softBrownMuted,
                fontSize: 11,
              ),
            ),
          ],
          const SizedBox(height: ClosetteSpacing.xs + 2),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClosetteSpacing.sm,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.powderBlue.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  ),
                  child: Text(
                    outfit.occasion,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.deepBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
              if (outfit.wornCount > 0) ...[
                const SizedBox(width: ClosetteSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.creamBackground,
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                    border: Border.all(color: colors.hairline),
                  ),
                  child: Text(
                    '${outfit.wornCount}x',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.inkBlack,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
