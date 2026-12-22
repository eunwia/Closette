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
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';

/// Full-screen page for choosing or changing the planned outfit for [date].
class PlanOutfitScreen extends ConsumerStatefulWidget {
  const PlanOutfitScreen({
    super.key,
    required this.date,
    this.currentOutfitId,
  });

  final DateTime date;
  final String? currentOutfitId;

  @override
  ConsumerState<PlanOutfitScreen> createState() => _PlanOutfitScreenState();
}

class _PlanOutfitScreenState extends ConsumerState<PlanOutfitScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _favoritesOnly = false;
  String? _selectedOccasion;
  bool _isLargeView = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isToday {
    final now = DateTime.now();
    return widget.date.year == now.year &&
        widget.date.month == now.month &&
        widget.date.day == now.day;
  }

  Future<void> _selectOutfit(OutfitWithItems entry) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(plannerRepositoryProvider).assignOutfitToDate(
            date: widget.date,
            outfitId: entry.outfit.id,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _clearPlannedOutfit() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(plannerRepositoryProvider).clearDate(widget.date);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  List<OutfitWithItems> _filterOutfits(List<OutfitWithItems> allOutfits) {
    final query = _searchQuery.trim().toLowerCase();
    return allOutfits.where((entry) {
      if (_favoritesOnly && !entry.outfit.isFavorite) return false;
      if (_selectedOccasion != null &&
          entry.outfit.occasion != _selectedOccasion) {
        return false;
      }
      if (query.isNotEmpty) {
        final haystack = [
          entry.outfit.name,
          entry.outfit.occasion,
          entry.top?.subtype ?? '',
          entry.bottom?.subtype ?? '',
          ...(entry.top?.colorTags ?? const <String>[]),
          ...(entry.bottom?.colorTags ?? const <String>[]),
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);
    final dateLabel = DateFormat.MMMEd().format(widget.date);

    return Scaffold(
      backgroundColor: colors.creamBackground,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Plan for $dateLabel',
              style: context.textTheme.titleLarge,
            ),
            if (_isToday)
              Text(
                "Today's Look",
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.cobaltBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isLargeView ? '2-column grid' : 'Large cards',
            icon: Icon(
              _isLargeView
                  ? Icons.grid_view_rounded
                  : Icons.view_agenda_outlined,
            ),
            onPressed: () => setState(() => _isLargeView = !_isLargeView),
          ),
          if (widget.currentOutfitId != null)
            TextButton.icon(
              onPressed: _isSaving ? null : _clearPlannedOutfit,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: colors.cherryRed,
              ),
              label: Text(
                'Clear',
                style: TextStyle(
                  color: colors.cherryRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: outfitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading outfits: $err')),
        data: (allOutfits) {
          if (allOutfits.isEmpty) {
            return ClosetteEmptyState(
              title: 'No saved outfits yet',
              message:
                  'Build and save an outfit first, then come back to plan it for $dateLabel.',
              actionLabel: 'Open Builder',
              onAction: () {
                Navigator.of(context).pop();
                final router = GoRouter.maybeOf(context);
                router?.go(ClosetteRoutes.builder);
              },
            );
          }

          final filtered = _filterOutfits(allOutfits);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ClosetteSpacing.lg,
                  ClosetteSpacing.xs,
                  ClosetteSpacing.lg,
                  ClosetteSpacing.sm,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search outfits, pieces, or colors...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colors.cardCream,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: ClosetteSpacing.md,
                      vertical: ClosetteSpacing.sm,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClosetteSpacing.lg,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: ClosetteSpacing.sm),
                      child: FilterChip(
                        avatar: Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: _favoritesOnly
                              ? colors.cherryRed
                              : colors.deepBlue,
                        ),
                        label: const Text('Favorites'),
                        selected: _favoritesOnly,
                        onSelected: (v) => setState(() => _favoritesOnly = v),
                      ),
                    ),
                    ...ClosetteOccasions.all.map((occ) {
                      return Padding(
                        padding:
                            const EdgeInsets.only(right: ClosetteSpacing.sm),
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
                child: filtered.isEmpty
                    ? ClosetteEmptyState(
                        title: 'No matching looks',
                        message:
                            'Try clearing your search or occasion filter.',
                        actionLabel: 'Show All',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _favoritesOnly = false;
                            _selectedOccasion = null;
                          });
                        },
                      )
                    : _isLargeView
                        ? ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              ClosetteSpacing.lg,
                              ClosetteSpacing.xs,
                              ClosetteSpacing.lg,
                              ClosetteSpacing.xxl,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: ClosetteSpacing.md),
                            itemBuilder: (context, index) {
                              final entry = filtered[index];
                              final isCurrent =
                                  entry.outfit.id == widget.currentOutfitId;
                              return _LargePlanOutfitCard(
                                entry: entry,
                                isCurrent: isCurrent,
                                onTap: () => _selectOutfit(entry),
                              ).animate().fadeIn(
                                    duration: 200.ms,
                                    delay: (index.clamp(0, 6) * 25).ms,
                                  );
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              ClosetteSpacing.lg,
                              ClosetteSpacing.xs,
                              ClosetteSpacing.lg,
                              ClosetteSpacing.xxl,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: ClosetteSpacing.md,
                              crossAxisSpacing: ClosetteSpacing.md,
                              childAspectRatio: 0.60,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final entry = filtered[index];
                              final isCurrent =
                                  entry.outfit.id == widget.currentOutfitId;
                              return _GridPlanOutfitCard(
                                entry: entry,
                                isCurrent: isCurrent,
                                onTap: () => _selectOutfit(entry),
                              ).animate().fadeIn(
                                    duration: 200.ms,
                                    delay: (index.clamp(0, 8) * 25).ms,
                                  );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GridPlanOutfitCard extends StatelessWidget {
  const _GridPlanOutfitCard({
    required this.entry,
    required this.isCurrent,
    required this.onTap,
  });

  final OutfitWithItems entry;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final outfit = entry.outfit;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ClosetteRadii.lg),
        border: Border.all(
          color: isCurrent ? colors.cobaltBlue : colors.hairline,
          width: isCurrent ? 2.2 : 1,
        ),
      ),
      child: ClosetteCard(
        padding: const EdgeInsets.all(ClosetteSpacing.sm),
        backgroundColor: isCurrent
            ? colors.powderBlue.withValues(alpha: 0.16)
            : colors.cardCream,
        borderRadius: ClosetteRadii.lg - 1,
        onTap: onTap,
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
                        const SizedBox(height: 4),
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
                    if (isCurrent)
                      Positioned(
                        top: 2,
                        left: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.cobaltBlue,
                            borderRadius:
                                BorderRadius.circular(ClosetteRadii.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: 12,
                                color: colors.creamBackground,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Planned',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.creamBackground,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (outfit.isFavorite)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color:
                                colors.creamBackground.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.favorite_rounded,
                            size: 14,
                            color: colors.cherryRed,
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
      ),
    );
  }
}

class _LargePlanOutfitCard extends StatelessWidget {
  const _LargePlanOutfitCard({
    required this.entry,
    required this.isCurrent,
    required this.onTap,
  });

  final OutfitWithItems entry;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final outfit = entry.outfit;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ClosetteRadii.xl),
        border: Border.all(
          color: isCurrent ? colors.cobaltBlue : colors.hairline,
          width: isCurrent ? 2.2 : 1,
        ),
      ),
      child: ClosetteCard(
        padding: const EdgeInsets.all(ClosetteSpacing.md),
        backgroundColor: isCurrent
            ? colors.powderBlue.withValues(alpha: 0.16)
            : colors.cardCream,
        borderRadius: ClosetteRadii.xl - 1,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 260,
              padding: const EdgeInsets.all(ClosetteSpacing.md),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.creamBackground,
                    colors.cardCream,
                  ],
                ),
                borderRadius: BorderRadius.circular(ClosetteRadii.lg),
                border: Border.all(color: colors.hairline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ClosetteImage(
                              imagePath: entry.top?.imagePath,
                              fit: BoxFit.contain,
                              borderRadius: ClosetteRadii.md,
                            ),
                          ),
                        ),
                        const SizedBox(height: ClosetteSpacing.xs),
                        Text(
                          entry.top?.subtype ?? 'Top',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.softBrownMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ClosetteSpacing.md),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ClosetteImage(
                              imagePath: entry.bottom?.imagePath,
                              fit: BoxFit.contain,
                              borderRadius: ClosetteRadii.md,
                            ),
                          ),
                        ),
                        const SizedBox(height: ClosetteSpacing.xs),
                        Text(
                          entry.bottom?.subtype ?? 'Bottom',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.softBrownMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ClosetteSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        outfit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClosetteSpacing.sm,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.powderBlue.withValues(alpha: 0.4),
                              borderRadius:
                                  BorderRadius.circular(ClosetteRadii.pill),
                            ),
                            child: Text(
                              outfit.occasion,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.deepBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (outfit.wornCount > 0) ...[
                            const SizedBox(width: ClosetteSpacing.xs),
                            Text(
                              '· Worn ${outfit.wornCount}x',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.softBrownMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ClosetteSpacing.sm),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClosetteSpacing.md,
                      vertical: ClosetteSpacing.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.cobaltBlue,
                      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: colors.creamBackground,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Planned',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.creamBackground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClosetteSpacing.md,
                      vertical: ClosetteSpacing.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.inkBlack,
                      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                    ),
                    child: Text(
                      'Select',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.creamBackground,
                        fontWeight: FontWeight.w700,
                      ),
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
