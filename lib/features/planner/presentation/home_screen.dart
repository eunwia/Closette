import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
import '../../../data/models/clothing_item_model.dart';
import '../../../data/models/planned_outfit_model.dart';
import '../../../data/models/saved_outfit_model.dart';
import '../../../data/providers/database_providers.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  List<DateTime> _currentWeekDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sunday = today.subtract(Duration(days: today.weekday % 7));
    return List.generate(7, (i) => sunday.add(Duration(days: i)));
  }

  Future<void> _pickOutfitForDate(
    DateTime date,
    List<OutfitWithItems> outfits,
    String? currentOutfitId,
  ) async {
    if (outfits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Save an outfit in the Builder first to plan it!'),
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(ClosetteSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Plan for ${DateFormat.MMMEd().format(date)}',
                style: ctx.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClosetteSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 340),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: outfits.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: ClosetteSpacing.sm),
                  itemBuilder: (ctx, index) {
                    final entry = outfits[index];
                    final isCurrent = entry.outfit.id == currentOutfitId;
                    return ClosetteCard(
                      padding: const EdgeInsets.all(ClosetteSpacing.sm),
                      backgroundColor: isCurrent
                          ? ctx.closetteColors.powderBlue.withValues(alpha: 0.35)
                          : ctx.closetteColors.cardCream,
                      onTap: () async {
                        await ref
                            .read(plannerRepositoryProvider)
                            .assignOutfitToDate(
                              date: date,
                              outfitId: entry.outfit.id,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            height: 56,
                            child: Column(
                              children: [
                                Expanded(
                                  child: ClosetteImage(
                                    imagePath: entry.top?.imagePath,
                                    borderRadius: 6,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Expanded(
                                  child: ClosetteImage(
                                    imagePath: entry.bottom?.imagePath,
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
                                  entry.outfit.name,
                                  style: ctx.textTheme.titleSmall,
                                ),
                                Text(
                                  entry.outfit.occasion,
                                  style: ctx.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isCurrent)
                            Icon(
                              Icons.check_circle_rounded,
                              color: ctx.closetteColors.cobaltBlue,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (currentOutfitId != null) ...[
                const SizedBox(height: ClosetteSpacing.md),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(plannerRepositoryProvider).clearDate(date);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.clear_rounded),
                  label: const Text('Clear planned outfit'),
                ),
              ],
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
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);
    final plansAsync = ref.watch(plannedOutfitsStreamProvider);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = PlannedOutfitModel.formatDateKey(today);
    final selectedKey = PlannedOutfitModel.formatDateKey(_selectedDate);
    final weekDays = _currentWeekDays();

    final items = itemsAsync.asData?.value ?? const <ClothingItemModel>[];
    final outfits = outfitsAsync.asData?.value ?? const <OutfitWithItems>[];
    final plans = plansAsync.asData?.value ?? const <PlannedOutfitModel>[];

    final plansByDate = {for (final p in plans) p.dateKey: p};
    final outfitsById = {for (final o in outfits) o.outfit.id: o};

    final todayPlan = plansByDate[todayKey];
    final todayOutfit =
        todayPlan != null ? outfitsById[todayPlan.outfitId] : null;

    final selectedPlan = plansByDate[selectedKey];
    final selectedOutfit =
        selectedPlan != null ? outfitsById[selectedPlan.outfitId] : null;

    final totalWorn = outfits.fold<int>(0, (sum, o) => sum + o.outfit.wornCount);

    return Scaffold(
      backgroundColor: colors.cardCream,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ClosetteSpacing.lg,
            ClosetteSpacing.md,
            ClosetteSpacing.lg,
            116,
          ),
          children: [
            // Crisp iOS top bar (inspired by Clucky + Jamie references)
            Row(
              children: [
                const MascotIllustration(size: 36),
                const SizedBox(width: ClosetteSpacing.sm),
                Text(
                  'Closette',
                  style: context.textTheme.displayMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClosetteSpacing.md,
                    vertical: ClosetteSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.creamBackground,
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: colors.cobaltBlue,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$totalWorn worn',
                        style: context.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ).animate().fadeIn(duration: 220.ms),
            const SizedBox(height: ClosetteSpacing.lg),

            // Clucky-inspired 7-day interactive week strip
            Row(
              children: weekDays.map((day) {
                final key = PlannedOutfitModel.formatDateKey(day);
                final isSelected = key == selectedKey;
                final isToday = key == todayKey;
                final hasPlan = plansByDate.containsKey(key);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = day),
                    child: Column(
                      children: [
                        Text(
                          DateFormat.E().format(day).substring(0, 2),
                          style: context.textTheme.bodySmall?.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? colors.inkBlack
                                : colors.softBrownMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 42,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors.inkBlack
                                : (hasPlan
                                    ? colors.powderBlue
                                    : colors.creamBackground),
                            borderRadius:
                                BorderRadius.circular(ClosetteRadii.md),
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: context.textTheme.titleSmall?.copyWith(
                                color: isSelected
                                    ? colors.creamBackground
                                    : colors.inkBlack,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isToday
                                ? colors.mintGreen
                                : (hasPlan
                                    ? colors.cobaltBlue
                                    : Colors.transparent),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: ClosetteSpacing.lg),

            // Hero "Today's Outfit" iOS Widget Card
            Text(
              _selectedDate == today
                  ? 'Today\'s Look'
                  : DateFormat.MMMMEEEEd().format(_selectedDate),
              style: context.textTheme.titleLarge,
            ),
            const SizedBox(height: ClosetteSpacing.sm),
            _buildHeroOutfitCard(
              context,
              date: _selectedDate,
              planned: _selectedDate == today ? todayOutfit : selectedOutfit,
              allOutfits: outfits,
            ),
            const SizedBox(height: ClosetteSpacing.md),

            // 2-up compact iOS bento stat tiles
            Row(
              children: [
                Expanded(
                  child: ClosetteCard(
                    backgroundColor: colors.creamBackground,
                    onTap: () => context.go(ClosetteRoutes.closet),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('closet pieces', style: context.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          '${items.length}',
                          style: context.textTheme.displayMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: ClosetteSpacing.md),
                Expanded(
                  child: ClosetteCard(
                    backgroundColor: colors.creamBackground,
                    onTap: () => context.go(ClosetteRoutes.outfits),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('saved outfits', style: context.textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          '${outfits.length}',
                          style: context.textTheme.displayMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ClosetteSpacing.md),

            // Split feature card (Clucky "Your little farm" style)
            ClosetteCard(
              backgroundColor: colors.creamBackground,
              onTap: () => context.push(ClosetteRoutes.addItem),
              child: Row(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: colors.powderBlue.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(ClosetteRadii.md),
                    ),
                    child: const Center(
                      child: MascotIllustration(size: 76),
                    ),
                  ),
                  const SizedBox(width: ClosetteSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Grow your closet',
                          style: context.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Snap a new top or bottom to unlock more combos',
                          style: context.textTheme.bodySmall,
                        ),
                        const SizedBox(height: ClosetteSpacing.sm),
                        ElevatedButton(
                          onPressed: () => context.push(ClosetteRoutes.addItem),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.cobaltBlue,
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClosetteSpacing.lg,
                              vertical: ClosetteSpacing.xs,
                            ),
                          ),
                          child: const Text('Add piece'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroOutfitCard(
    BuildContext context, {
    required DateTime date,
    required OutfitWithItems? planned,
    required List<OutfitWithItems> allOutfits,
  }) {
    final colors = context.closetteColors;

    return ClosetteCard(
      backgroundColor: colors.creamBackground,
      borderRadius: ClosetteRadii.xl,
      padding: const EdgeInsets.all(ClosetteSpacing.lg),
      child: Column(
        children: [
          if (planned == null) ...[
            const MascotIllustration(size: 88),
            const SizedBox(height: ClosetteSpacing.sm),
            Text(
              'No outfit planned yet',
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Pick a saved look or mix a fresh combo',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: ClosetteSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _pickOutfitForDate(date, allOutfits, null),
                    child: const Text('Choose look'),
                  ),
                ),
                const SizedBox(width: ClosetteSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.go(ClosetteRoutes.builder),
                    child: const Text('Open builder'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 92,
                  child: Column(
                    children: [
                      Expanded(
                        child: ClosetteImage(
                          imagePath: planned.top?.imagePath,
                          borderRadius: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: ClosetteImage(
                          imagePath: planned.bottom?.imagePath,
                          borderRadius: 12,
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
                          planned.outfit.occasion,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.inkBlack,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        planned.outfit.name,
                        style: context.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Worn ${planned.outfit.wornCount} times',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: ClosetteSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(outfitRepositoryProvider)
                          .markAsWorn(planned.outfit.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logged as worn today!')),
                      );
                    },
                    child: const Text('Mark worn'),
                  ),
                ),
                const SizedBox(width: ClosetteSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickOutfitForDate(
                      date,
                      allOutfits,
                      planned.outfit.id,
                    ),
                    child: const Text('Change'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 240.ms);
  }
}
