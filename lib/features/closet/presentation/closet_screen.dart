import 'package:flutter/services.dart';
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
  final Set<String> _selectedIds = {};

  bool get _isSelecting => _selectedIds.isNotEmpty;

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

  void _enterSelection(ClothingItemModel item) {
    HapticFeedback.mediumImpact();
    setState(() => _selectedIds.add(item.id));
  }

  void _toggleSelection(ClothingItemModel item) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(item.id)) {
        _selectedIds.remove(item.id);
      } else {
        _selectedIds.add(item.id);
      }
    });
  }

  void _exitSelection() {
    setState(() => _selectedIds.clear());
  }

  Future<void> _confirmBulkDelete() async {
    final count = _selectedIds.length;
    if (count == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $count ${count == 1 ? 'Piece' : 'Pieces'}?'),
        content: Text(
          'Delete $count selected ${count == 1 ? 'item' : 'items'}? Any saved outfits using them will also be removed.',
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
      final idsToDelete = _selectedIds.toList();
      await ref.read(closetRepositoryProvider).deleteItems(idsToDelete);
      if (!mounted) return;
      setState(() => _selectedIds.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Removed $count ${count == 1 ? 'piece' : 'pieces'} from closet',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final itemsAsync = ref.watch(clothingItemsStreamProvider);

    final allItems = itemsAsync.value ?? const <ClothingItemModel>[];
    final filteredForBar = _applyFilters(allItems);
    final allFilteredSelected = filteredForBar.isNotEmpty &&
        filteredForBar.every((i) => _selectedIds.contains(i.id));

    return Scaffold(
      appBar: AppBar(
        leading: _isSelecting
            ? IconButton(
                onPressed: _exitSelection,
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Cancel selection',
              )
            : null,
        title: Text(
          _isSelecting ? '${_selectedIds.length} selected' : 'Closet',
        ),
        actions: [
          if (_isSelecting && filteredForBar.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  if (allFilteredSelected) {
                    for (final item in filteredForBar) {
                      _selectedIds.remove(item.id);
                    }
                  } else {
                    for (final item in filteredForBar) {
                      _selectedIds.add(item.id);
                    }
                  }
                });
              },
              child: Text(allFilteredSelected ? 'Deselect All' : 'Select All'),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
            child: Container(
              height: 42,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.cardCream,
                borderRadius: BorderRadius.circular(ClosetteRadii.pill),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: colors.inkBlack,
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                ),
                labelColor: colors.creamBackground,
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
        child: _isSelecting
            ? FloatingActionButton.extended(
                heroTag: 'closet_bulk_delete_fab',
                onPressed: _confirmBulkDelete,
                backgroundColor: colors.cherryRed,
                foregroundColor: colors.creamBackground,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                ),
                icon: const Icon(Icons.delete_rounded),
                label: Text('Delete (${_selectedIds.length})'),
              )
            : FloatingActionButton.extended(
                heroTag: 'closet_add_fab',
                onPressed: () => context.push(ClosetteRoutes.addItem),
                backgroundColor: colors.inkBlack,
                foregroundColor: colors.creamBackground,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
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
                    final isSelected = _selectedIds.contains(item.id);
                    return _ClosetGridCard(
                      item: item,
                      isSelecting: _isSelecting,
                      isSelected: isSelected,
                      onTap: () {
                        if (_isSelecting) {
                          _toggleSelection(item);
                        } else {
                          context.push('/closet/edit/${item.id}');
                        }
                      },
                      onLongPress: () {
                        if (_isSelecting) {
                          _toggleSelection(item);
                        } else {
                          _enterSelection(item);
                        }
                      },
                      onDelete: () => _confirmDelete(item),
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
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onDelete,
    required this.onToggleFavorite,
  });

  final ClothingItemModel item;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ClosetteRadii.lg),
        border: isSelected
            ? Border.all(color: colors.cobaltBlue, width: 2.5)
            : null,
      ),
      child: ClosetteCard(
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
                  if (isSelecting)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.cobaltBlue
                              : colors.creamBackground.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? colors.cobaltBlue
                                : colors.softBrownMuted,
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: colors.creamBackground,
                              )
                            : null,
                      ),
                    )
                  else ...[
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Semantics(
                        button: true,
                        label: 'Delete ${item.subtype}',
                        child: Material(
                          color: colors.cardCream.withValues(alpha: 0.9),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onDelete,
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: colors.cherryRed,
                              ),
                            ),
                          ),
                        ),
                      ),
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
                            width: 40,
                            height: 40,
                            child: Icon(
                              item.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 19,
                              color: item.isFavorite
                                  ? colors.cherryRed
                                  : colors.softBrown,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClosetteSpacing.sm,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.creamBackground.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                      ),
                      child: Text(
                        item.category.label,
                        style: context.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: colors.inkBlack,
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
      ),
    );
  }
}
