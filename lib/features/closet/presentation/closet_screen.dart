import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/models/clothing_item_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';

class ClosetScreen extends ConsumerStatefulWidget {
  const ClosetScreen({super.key});

  @override
  ConsumerState<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends ConsumerState<ClosetScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();

  String _searchQuery = '';
  bool _favoritesOnly = false;
  String? _selectedStyle;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ClothingItemModel> _applyFilters(List<ClothingItemModel> items) {
    return items.where((item) {
      if (_tabController.index == 1 && item.category != ClothingCategory.top) {
        return false;
      }
      if (_tabController.index == 2 &&
          item.category != ClothingCategory.bottom) {
        return false;
      }
      if (_favoritesOnly && !item.isFavorite) {
        return false;
      }
      if (_selectedStyle != null &&
          !item.styleTags.contains(_selectedStyle)) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchesSubtype = item.subtype.toLowerCase().contains(q);
        final matchesBrand = item.brand?.toLowerCase().contains(q) ?? false;
        final matchesNotes = item.notes?.toLowerCase().contains(q) ?? false;
        final matchesColors =
            item.colorTags.any((c) => c.toLowerCase().contains(q));
        final matchesStyles =
            item.styleTags.any((s) => s.toLowerCase().contains(q));
        if (!matchesSubtype &&
            !matchesBrand &&
            !matchesNotes &&
            !matchesColors &&
            !matchesStyles) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> _confirmDelete(ClothingItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from Closet?'),
        content: Text(
          'Delete this ${item.subtype}? Any saved outfits using it will also be removed.',
        ),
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
      await ref.read(closetRepositoryProvider).deleteItem(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${item.subtype} from closet')),
      );
    }
  }

  void _showItemActions(ClothingItemModel item) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ClosetteSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: const Text('Edit details'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  context.push('/closet/edit/${item.id}');
                },
              ),
              ListTile(
                leading: Icon(
                  item.isFavorite
                      ? Icons.favorite_border_rounded
                      : Icons.favorite_rounded,
                  color: context.closetteColors.cherryRed,
                ),
                title: Text(
                  item.isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  ref
                      .read(closetRepositoryProvider)
                      .toggleFavorite(item.id, !item.isFavorite);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline_rounded,
                  color: context.closetteColors.cherryRed,
                ),
                title: const Text('Delete item'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _confirmDelete(item);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final itemsAsync = ref.watch(clothingItemsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Closet'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: colors.cardCream,
                borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                border: Border.all(color: colors.softBrown, width: 1.2),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: colors.powderBlue,
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                ),
                labelColor: colors.deepBlue,
                unselectedLabelColor: colors.softBrownMuted,
                labelStyle: context.textTheme.labelLarge,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Tops'),
                  Tab(text: 'Bottoms'),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84),
        child: FloatingActionButton.extended(
          heroTag: 'closet_add_fab',
          onPressed: () => context.push(ClosetteRoutes.addItem),
          backgroundColor: colors.cherryRed,
          foregroundColor: colors.cardCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            side: BorderSide(color: colors.softBrown, width: 1.4),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Piece'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ClosetteSpacing.lg,
              ClosetteSpacing.md,
              ClosetteSpacing.lg,
              ClosetteSpacing.sm,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search t-shirt, denim, cozy, brand...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: ClosetteSpacing.sm),
                  child: FilterChip(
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
                ...ClosetteStyles.all.map((style) {
                  final selected = _selectedStyle == style;
                  return Padding(
                    padding: const EdgeInsets.only(right: ClosetteSpacing.sm),
                    child: FilterChip(
                      label: Text(style),
                      selected: selected,
                      onSelected: (v) => setState(
                        () => _selectedStyle = v ? style : null,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: ClosetteSpacing.sm),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (allItems) {
                if (allItems.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: ClosetteEmptyState(
                      title: 'Your closet is waiting!',
                      message:
                          'Snap a few tops and bottoms to start mixing and matching cozy outfits.',
                      actionLabel: 'Add First Piece',
                      onAction: () => context.push(ClosetteRoutes.addItem),
                    ),
                  );
                }

                final filtered = _applyFilters(allItems);
                if (filtered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: ClosetteEmptyState(
                      title: 'No matching pieces',
                      message:
                          'Try clearing a filter or searching for another style or color.',
                      actionLabel: 'Clear Filters',
                      onAction: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _favoritesOnly = false;
                          _selectedStyle = null;
                        });
                      },
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    ClosetteSpacing.lg,
                    ClosetteSpacing.sm,
                    ClosetteSpacing.lg,
                    120,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: ClosetteSpacing.md,
                    crossAxisSpacing: ClosetteSpacing.md,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return _ClosetGridCard(
                      item: item,
                      onTap: () => context.push('/closet/edit/${item.id}'),
                      onLongPress: () => _showItemActions(item),
                      onToggleFavorite: () => ref
                          .read(closetRepositoryProvider)
                          .toggleFavorite(item.id, !item.isFavorite),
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

class _ClosetGridCard extends StatelessWidget {
  const _ClosetGridCard({
    required this.item,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleFavorite,
  });

  final ClothingItemModel item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;

    return ClosetteCard(
      padding: const EdgeInsets.all(ClosetteSpacing.sm),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClosetteImage(
                  imagePath: item.imagePath,
                  borderRadius: ClosetteRadii.md,
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    color: colors.cardCream.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggleFavorite,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          item.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 20,
                          color: item.isFavorite
                              ? colors.cherryRed
                              : colors.softBrown,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClosetteSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.powderBlue,
                      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                      border: Border.all(color: colors.softBrown, width: 1),
                    ),
                    child: Text(
                      item.category.label,
                      style: context.textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: colors.deepBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClosetteSpacing.sm),
          Text(
            item.subtype,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              ...item.colorTags.take(3).map(
                    (c) => Container(
                      width: 11,
                      height: 11,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: ClosetteColorTags.swatchFor(c),
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.softBrown, width: 0.9),
                      ),
                    ),
                  ),
              Expanded(
                child: Text(
                  item.brand ??
                      (item.styleTags.isNotEmpty
                          ? item.styleTags.first
                          : ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
