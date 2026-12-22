import 'dart:math';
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
import 'widgets/model_try_on_canvas.dart';

class OutfitBuilderScreen extends ConsumerStatefulWidget {
  const OutfitBuilderScreen({super.key});

  @override
  ConsumerState<OutfitBuilderScreen> createState() =>
      _OutfitBuilderScreenState();
}

class _OutfitBuilderScreenState extends ConsumerState<OutfitBuilderScreen> {
  final _random = Random();
  late final PageController _topController;
  late final PageController _bottomController;

  int _topIndex = 0;
  int _bottomIndex = 0;
  bool _lockTop = false;
  bool _lockBottom = false;
  bool _showModelView = false;
  int _saveBounceKey = 0;

  @override
  void initState() {
    super.initState();
    _topController = PageController(viewportFraction: 0.72);
    _bottomController = PageController(viewportFraction: 0.72);
  }

  @override
  void dispose() {
    _topController.dispose();
    _bottomController.dispose();
    super.dispose();
  }

  void _applyTargetIfNeeded(
    List<ClothingItemModel> tops,
    List<ClothingItemModel> bottoms,
  ) {
    final target = ref.read(builderTargetProvider);
    if (target == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tIdx = tops.indexWhere((t) => t.id == target.topId);
      final bIdx = bottoms.indexWhere((b) => b.id == target.bottomId);
      if (tIdx >= 0 && _topController.hasClients) {
        _topController.jumpToPage(tIdx);
        setState(() => _topIndex = tIdx);
      }
      if (bIdx >= 0 && _bottomController.hasClients) {
        _bottomController.jumpToPage(bIdx);
        setState(() => _bottomIndex = bIdx);
      }
      ref.read(builderTargetProvider.notifier).clear();
    });
  }

  int _pickOtherIndex(int length, int current) {
    if (length <= 1) return 0;
    var next = _random.nextInt(length);
    if (next == current) {
      next = (current + 1 + _random.nextInt(length - 1)) % length;
    }
    return next;
  }

  void _shuffle(
    List<ClothingItemModel> tops,
    List<ClothingItemModel> bottoms,
  ) {
    HapticFeedback.lightImpact();

    if (!_lockTop && tops.length > 1) {
      final nextTop = _pickOtherIndex(tops.length, _topIndex);
      if (_topController.hasClients) {
        _topController.animateToPage(
          nextTop,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutBack,
        );
      } else {
        setState(() => _topIndex = nextTop);
      }
    }
    if (!_lockBottom && bottoms.length > 1) {
      final nextBottom = _pickOtherIndex(bottoms.length, _bottomIndex);
      if (_bottomController.hasClients) {
        _bottomController.animateToPage(
          nextBottom,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutBack,
        );
      } else {
        setState(() => _bottomIndex = nextBottom);
      }
    }
  }

  void _cycleTop(int delta, int length) {
    if (length <= 1) return;
    HapticFeedback.selectionClick();
    final next = (_topIndex + delta + length) % length;
    if (_topController.hasClients) {
      _topController.animateToPage(
        next,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() => _topIndex = next);
  }

  void _cycleBottom(int delta, int length) {
    if (length <= 1) return;
    HapticFeedback.selectionClick();
    final next = (_bottomIndex + delta + length) % length;
    if (_bottomController.hasClients) {
      _bottomController.animateToPage(
        next,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() => _bottomIndex = next);
  }

  Future<void> _openSaveSheet(
    ClothingItemModel top,
    ClothingItemModel bottom,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _SaveOutfitSheet(
        initialName: '${top.subtype} & ${bottom.subtype}',
        onSave: (name, occasion) => ref.read(outfitRepositoryProvider).saveOutfit(
              name: name,
              topId: top.id,
              bottomId: bottom.id,
              occasion: occasion,
            ),
      ),
    );

    if (saved == true && mounted) {
      HapticFeedback.mediumImpact();
      setState(() => _saveBounceKey++);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Outfit saved to your lookbook!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final itemsAsync = ref.watch(clothingItemsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Outfit Studio'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: ClosetteSpacing.md),
            child: Center(
              child: _ViewModeToggle(
                showModelView: _showModelView,
                onChanged: (showModel) {
                  HapticFeedback.selectionClick();
                  setState(() => _showModelView = showModel);
                },
              ),
            ),
          ),
        ],
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (allItems) {
          final tops = allItems
              .where((i) => i.category == ClothingCategory.top)
              .toList();
          final bottoms = allItems
              .where((i) => i.category == ClothingCategory.bottom)
              .toList();

          if (tops.isEmpty && bottoms.isEmpty) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 96),
              child: ClosetteEmptyState(
                title: 'Ready to mix & match?',
                message:
                    'Add at least one top and one bottom to your closet to start building outfits!',
                actionLabel: 'Add Clothes',
                onAction: () => context.push(ClosetteRoutes.addItem),
              ),
            );
          }

          _applyTargetIfNeeded(tops, bottoms);

          if (_topIndex >= tops.length && tops.isNotEmpty) {
            _topIndex = tops.length - 1;
          }
          if (_bottomIndex >= bottoms.length && bottoms.isNotEmpty) {
            _bottomIndex = bottoms.length - 1;
          }

          final currentTop = tops.isNotEmpty ? tops[_topIndex] : null;
          final currentBottom =
              bottoms.isNotEmpty ? bottoms[_bottomIndex] : null;
          final canSave = currentTop != null && currentBottom != null;

          return SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 96),
              child: Column(
                children: [
                  if (tops.length == 1 || bottoms.length == 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClosetteSpacing.lg,
                        vertical: ClosetteSpacing.xs,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClosetteSpacing.md,
                          vertical: ClosetteSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colors.butterTint,
                          borderRadius:
                              BorderRadius.circular(ClosetteRadii.pill),
                        ),
                        child: Text(
                          'Tip: Add more pieces to unlock more combinations!',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.softBrown,
                          ),
                        ),
                      ),
                    ),
                  // Stacked live outfit preview or 100% offline Model Try-On
                  Expanded(
                    child: IndexedStack(
                      index: _showModelView ? 1 : 0,
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: _buildCategoryCarousel(
                                label: 'Tops',
                                items: tops,
                                controller: _topController,
                                currentIndex: _topIndex,
                                isLocked: _lockTop,
                                emptyTitle: 'No tops yet',
                                onPageChanged: (i) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _topIndex = i);
                                },
                                onToggleLock: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _lockTop = !_lockTop);
                                },
                                onAddTap: () =>
                                    context.push(ClosetteRoutes.addItem),
                              ),
                            ),
                            const SizedBox(height: ClosetteSpacing.sm),
                            Expanded(
                              child: _buildCategoryCarousel(
                                label: 'Bottoms',
                                items: bottoms,
                                controller: _bottomController,
                                currentIndex: _bottomIndex,
                                isLocked: _lockBottom,
                                emptyTitle: 'No bottoms yet',
                                onPageChanged: (i) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _bottomIndex = i);
                                },
                                onToggleLock: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _lockBottom = !_lockBottom);
                                },
                                onAddTap: () =>
                                    context.push(ClosetteRoutes.addItem),
                              ),
                            ),
                          ],
                        ),
                        ModelTryOnCanvas(
                          topItem: currentTop,
                          bottomItem: currentBottom,
                          topCount: tops.length,
                          bottomCount: bottoms.length,
                          topLocked: _lockTop,
                          bottomLocked: _lockBottom,
                          onPrevTop: () => _cycleTop(-1, tops.length),
                          onNextTop: () => _cycleTop(1, tops.length),
                          onPrevBottom: () => _cycleBottom(-1, bottoms.length),
                          onNextBottom: () => _cycleBottom(1, bottoms.length),
                          onToggleLockTop: () {
                            HapticFeedback.selectionClick();
                            setState(() => _lockTop = !_lockTop);
                          },
                          onToggleLockBottom: () {
                            HapticFeedback.selectionClick();
                            setState(() => _lockBottom = !_lockBottom);
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      ClosetteSpacing.lg,
                      ClosetteSpacing.sm,
                      ClosetteSpacing.lg,
                      ClosetteSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: (tops.length > 1 || bottoms.length > 1)
                                ? () => _shuffle(tops, bottoms)
                                : null,
                            icon: const Icon(Icons.shuffle_rounded),
                            label: const Text('Shuffle'),
                          ),
                        ),
                        const SizedBox(width: ClosetteSpacing.md),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: ValueKey(_saveBounceKey),
                            onPressed: canSave
                                ? () => _openSaveSheet(
                                      currentTop,
                                      currentBottom,
                                    )
                                : null,
                            icon: const Icon(Icons.favorite_rounded),
                            label: const Text('Save Outfit'),
                          )
                              .animate(
                                key: ValueKey('anim_$_saveBounceKey'),
                              )
                              .scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                                duration: 260.ms,
                                curve: Curves.easeOutBack,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryCarousel({
    required String label,
    required List<ClothingItemModel> items,
    required PageController controller,
    required int currentIndex,
    required bool isLocked,
    required String emptyTitle,
    required ValueChanged<int> onPageChanged,
    required VoidCallback onToggleLock,
    required VoidCallback onAddTap,
  }) {
    final colors = context.closetteColors;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
          child: Row(
            children: [
              Text(label, style: context.textTheme.titleMedium),
              const SizedBox(width: ClosetteSpacing.sm),
              if (items.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClosetteSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.cardCream,
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  ),
                  child: Text(
                    '${currentIndex + 1} / ${items.length}',
                    style: context.textTheme.bodySmall,
                  ),
                ),
              const Spacer(),
              if (items.isNotEmpty)
                Semantics(
                  button: true,
                  label: isLocked ? 'Unlock $label' : 'Lock $label',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                    onTap: onToggleLock,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClosetteSpacing.md,
                      ),
                      decoration: BoxDecoration(
                        color: isLocked ? colors.inkBlack : colors.cardCream,
                        borderRadius:
                            BorderRadius.circular(ClosetteRadii.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isLocked
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 16,
                            color: isLocked
                                ? colors.creamBackground
                                : colors.softBrownMuted,
                          ),
                          const SizedBox(width: ClosetteSpacing.xs),
                          Text(
                            isLocked ? 'Locked' : 'Lock',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: isLocked
                                  ? colors.creamBackground
                                  : colors.inkBlack,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: ClosetteSpacing.xs),
        Expanded(
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClosetteSpacing.xl,
                  ),
                  child: ClosetteCard(
                    onTap: onAddTap,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline_rounded,
                            size: 32,
                            color: colors.cherryRed,
                          ),
                          const SizedBox(height: ClosetteSpacing.xs),
                          Text(emptyTitle, style: context.textTheme.titleSmall),
                          Text(
                            'Tap to add one',
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : PageView.builder(
                  controller: controller,
                  physics: isLocked
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  itemCount: items.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isCurrent = index == currentIndex;
                    return AnimatedScale(
                      scale: isCurrent ? 1.0 : 0.90,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClosetteSpacing.xs,
                          vertical: ClosetteSpacing.xs,
                        ),
                        child: ClosetteCard(
                          padding: const EdgeInsets.all(ClosetteSpacing.sm),
                          backgroundColor: isCurrent
                              ? colors.cardCream
                              : colors.creamBackground,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colors.creamBackground
                                        .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(
                                      ClosetteRadii.md,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(
                                    ClosetteSpacing.xs,
                                  ),
                                  child: ClosetteImage(
                                    imagePath: item.imagePath,
                                    fit: BoxFit.contain,
                                    borderRadius: ClosetteRadii.md,
                                  ),
                                ),
                              ),
                              const SizedBox(height: ClosetteSpacing.xs),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.subtype,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.titleSmall,
                                    ),
                                  ),
                                  if (item.brand != null)
                                    Text(
                                      item.brand!,
                                      style: context.textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.showModelView,
    required this.onChanged,
  });

  final bool showModelView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.cardCream,
        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegment(
            context: context,
            label: 'Cards',
            icon: Icons.view_agenda_outlined,
            selected: !showModelView,
            onTap: () => onChanged(false),
          ),
          _buildSegment(
            context: context,
            label: 'Mannequin',
            icon: Icons.accessibility_new_rounded,
            selected: showModelView,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.closetteColors;
    return InkWell(
      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.inkBlack : Colors.transparent,
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? colors.creamBackground : colors.softBrownMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: selected ? colors.creamBackground : colors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveOutfitSheet extends StatefulWidget {
  const _SaveOutfitSheet({
    required this.initialName,
    required this.onSave,
  });

  final String initialName;
  final Future<void> Function(String name, String occasion) onSave;

  @override
  State<_SaveOutfitSheet> createState() => _SaveOutfitSheetState();
}

class _SaveOutfitSheetState extends State<_SaveOutfitSheet> {
  late final TextEditingController _nameController;
  String _selectedOccasion = ClosetteOccasions.all.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ClosetteSpacing.xl,
          ClosetteSpacing.xl,
          ClosetteSpacing.xl,
          ClosetteSpacing.xl + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Save This Outfit',
                style: context.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClosetteSpacing.md),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Outfit Name',
                  hintText: 'e.g. Cozy Coffee Run',
                ),
              ),
              const SizedBox(height: ClosetteSpacing.lg),
              Text(
                'Occasion',
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: ClosetteSpacing.sm),
              Wrap(
                spacing: ClosetteSpacing.sm,
                runSpacing: ClosetteSpacing.xs,
                children: ClosetteOccasions.all.map((occ) {
                  return ChoiceChip(
                    label: Text(occ),
                    selected: _selectedOccasion == occ,
                    onSelected: (_) => setState(() => _selectedOccasion = occ),
                  );
                }).toList(),
              ),
              const SizedBox(height: ClosetteSpacing.xl),
              ElevatedButton.icon(
                onPressed: _saving
                    ? null
                    : () async {
                        setState(() => _saving = true);
                        await widget.onSave(
                          _nameController.text,
                          _selectedOccasion,
                        );
                        if (context.mounted) Navigator.of(context).pop(true);
                      },
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('Save Outfit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
