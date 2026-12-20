import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/models/clothing_item_model.dart';
import '../../../data/models/saved_outfit_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.closetteColors;
    final itemsAsync = ref.watch(clothingItemsStreamProvider);
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);

    final items = itemsAsync.asData?.value ?? const <ClothingItemModel>[];
    final outfits = outfitsAsync.asData?.value ?? const <OutfitWithItems>[];

    final topsCount =
        items.where((i) => i.category == ClothingCategory.top).length;
    final bottomsCount =
        items.where((i) => i.category == ClothingCategory.bottom).length;

    // Most worn outfit
    OutfitWithItems? mostWorn;
    for (final o in outfits) {
      if (o.outfit.wornCount > 0 &&
          (mostWorn == null || o.outfit.wornCount > mostWorn.outfit.wornCount)) {
        mostWorn = o;
      }
    }

    // Items never used in any saved outfit
    final usedItemIds = <String>{
      for (final o in outfits) o.outfit.topId,
      for (final o in outfits) o.outfit.bottomId,
    };
    final unusedItems =
        items.where((i) => !usedItemIds.contains(i.id)).toList();

    // Favorite / top colors
    final colorCounts = <String, int>{};
    for (final item in items) {
      for (final c in item.colorTags) {
        colorCounts[c] = (colorCounts[c] ?? 0) + 1;
      }
    }
    final topColors = colorCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wardrobe Insights'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(ClosetteRoutes.settings),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          ClosetteSpacing.lg,
          ClosetteSpacing.sm,
          ClosetteSpacing.lg,
          116,
        ),
        children: [
          ClosetteCard(
            backgroundColor: colors.powderBlue.withValues(alpha: 0.35),
            child: Row(
              children: [
                const MascotIllustration(size: 72),
                const SizedBox(width: ClosetteSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Style Summary',
                        style: context.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$topsCount tops • $bottomsCount bottoms • ${outfits.length} saved outfits',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.deepBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 240.ms),
          const SizedBox(height: ClosetteSpacing.lg),

          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Total Pieces',
                  value: '${items.length}',
                  icon: Icons.checkroom_rounded,
                  tint: colors.butterTint,
                ),
              ),
              const SizedBox(width: ClosetteSpacing.md),
              Expanded(
                child: _StatCard(
                  label: 'Never Styled',
                  value: '${unusedItems.length}',
                  icon: Icons.auto_awesome_outlined,
                  tint: colors.blushTint,
                ),
              ),
            ],
          ),
          const SizedBox(height: ClosetteSpacing.md),

          ClosetteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Most Worn Outfit', style: context.textTheme.titleMedium),
                const SizedBox(height: ClosetteSpacing.sm),
                if (mostWorn == null)
                  Text(
                    'Mark an outfit as worn on Home or Saved Outfits to see your favorite go-to look!',
                    style: context.textTheme.bodySmall,
                  )
                else
                  InkWell(
                    onTap: () =>
                        context.push('/outfits/${mostWorn!.outfit.id}'),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          height: 60,
                          child: Column(
                            children: [
                              Expanded(
                                child: ClosetteImage(
                                  imagePath: mostWorn.top?.imagePath,
                                  borderRadius: 6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Expanded(
                                child: ClosetteImage(
                                  imagePath: mostWorn.bottom?.imagePath,
                                  borderRadius: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: ClosetteSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mostWorn.outfit.name,
                                style: context.textTheme.titleSmall,
                              ),
                              Text(
                                'Worn ${mostWorn.outfit.wornCount} times • ${mostWorn.outfit.occasion}',
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.softBrown,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ClosetteSpacing.md),

          ClosetteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favorite Colors', style: context.textTheme.titleMedium),
                const SizedBox(height: ClosetteSpacing.sm),
                if (topColors.isEmpty)
                  Text(
                    'Tag your clothes with colors to see your palette here.',
                    style: context.textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: ClosetteSpacing.sm,
                    runSpacing: ClosetteSpacing.sm,
                    children: topColors.take(6).map((entry) {
                      return Chip(
                        avatar: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: ClosetteColorTags.swatchFor(entry.key),
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.softBrown),
                          ),
                        ),
                        label: Text('${entry.key} (${entry.value})'),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),

          if (unusedItems.isNotEmpty) ...[
            const SizedBox(height: ClosetteSpacing.lg),
            Text(
              'Pieces Waiting to Be Styled',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: ClosetteSpacing.sm),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: unusedItems.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: ClosetteSpacing.sm),
                itemBuilder: (context, index) {
                  final item = unusedItems[index];
                  return SizedBox(
                    width: 88,
                    child: ClosetteCard(
                      padding: const EdgeInsets.all(6),
                      onTap: () => context.push('/closet/edit/${item.id}'),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClosetteImage(
                              imagePath: item.imagePath,
                              borderRadius: ClosetteRadii.sm,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subtype,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return ClosetteCard(
      backgroundColor: tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.cherryRed, size: 24),
          const SizedBox(height: ClosetteSpacing.sm),
          Text(value, style: context.textTheme.displayMedium),
          Text(label, style: context.textTheme.bodySmall),
        ],
      ),
    );
  }
}
