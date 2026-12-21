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
import '../../../data/repositories/outfit_repository.dart';
import '../../../shared/widgets/closette_card.dart';
import '../../../shared/widgets/closette_image.dart';
import '../../../shared/widgets/mascot_illustration.dart';
import 'widgets/monthly_sticker_calendar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selectedDate;
  late DateTime _focusedMonth;
  bool _showMonthView = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month, 1);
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
      useRootNavigator: true,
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

            // Calendar header + Minimize / Maximize button
            Row(
              children: [
                Text(
                  'Outfit Calendar',
                  style: context.textTheme.titleMedium,
                ),
                const Spacer(),
                _CalendarExpandButton(
                  isMaximized: _showMonthView,
                  onPressed: () =>
                      setState(() => _showMonthView = !_showMonthView),
                ),
              ],
            ),
            const SizedBox(height: ClosetteSpacing.sm),

            if (_showMonthView)
              MonthlyStickerCalendar(
                focusedMonth: _focusedMonth,
                selectedDate: _selectedDate,
                today: today,
                plansByDate: plansByDate,
                outfitsById: outfitsById,
                onPreviousMonth: () => setState(() {
                  _focusedMonth = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month - 1,
                    1,
                  );
                }),
                onNextMonth: () => setState(() {
                  _focusedMonth = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month + 1,
                    1,
                  );
                }),
                onSelectDate: (day) {
                  final alreadySelected =
                      PlannedOutfitModel.formatDateKey(day) == selectedKey;
                  setState(() => _selectedDate = day);
                  if (alreadySelected) {
                    final plan = plansByDate[PlannedOutfitModel.formatDateKey(day)];
                    _pickOutfitForDate(day, outfits, plan?.outfitId);
                  }
                },
              )
            else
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

            // Monthly chronological outfit log (when in Month view)
            if (_showMonthView)
              _buildMonthlyLog(
                context,
                focusedMonth: _focusedMonth,
                plans: plans,
                outfitsById: outfitsById,
                allOutfits: outfits,
              ),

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
            Builder(
              builder: (context) {
                final alreadyWornToday = OutfitRepository.isWornOnDate(
                  planned.outfit.lastWornAt,
                  DateTime.now(),
                );
                return Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: alreadyWornToday
                            ? null
                            : () async {
                                final logged = await ref
                                    .read(outfitRepositoryProvider)
                                    .markAsWorn(planned.outfit.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      logged
                                          ? 'Logged as worn today!'
                                          : 'Already marked as worn today.',
                                    ),
                                  ),
                                );
                              },
                        icon: Icon(
                          alreadyWornToday
                              ? Icons.check_circle_rounded
                              : Icons.check_rounded,
                        ),
                        label: Text(
                          alreadyWornToday ? 'Worn today' : 'Mark worn',
                        ),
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
                );
              },
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 240.ms);
  }

  Widget _buildMonthlyLog(
    BuildContext context, {
    required DateTime focusedMonth,
    required List<PlannedOutfitModel> plans,
    required Map<String, OutfitWithItems> outfitsById,
    required List<OutfitWithItems> allOutfits,
  }) {
    final colors = context.closetteColors;
    final monthPrefix =
        '${focusedMonth.year.toString().padLeft(4, '0')}-${focusedMonth.month.toString().padLeft(2, '0')}-';

    final monthEntries = plans
        .where((p) => p.dateKey.startsWith(monthPrefix))
        .where((p) => outfitsById.containsKey(p.outfitId))
        .toList()
      ..sort((a, b) => b.dateKey.compareTo(a.dateKey));

    if (monthEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${DateFormat.MMMM().format(focusedMonth)} Log',
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: ClosetteSpacing.sm),
        ...monthEntries.map((plan) {
          final entry = outfitsById[plan.outfitId]!;
          final parsedDate = DateTime.tryParse(plan.dateKey);
          final dateLabel = parsedDate != null
              ? DateFormat.MMMd().format(parsedDate)
              : plan.dateKey;

          return Padding(
            padding: const EdgeInsets.only(bottom: ClosetteSpacing.sm),
            child: ClosetteCard(
              backgroundColor: colors.creamBackground,
              padding: const EdgeInsets.all(ClosetteSpacing.sm),
              onTap: parsedDate != null
                  ? () {
                      setState(() => _selectedDate = parsedDate);
                      _pickOutfitForDate(
                        parsedDate,
                        allOutfits,
                        entry.outfit.id,
                      );
                    }
                  : null,
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 54,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall,
                        ),
                        Text(
                          '$dateLabel • ${entry.outfit.occasion}',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.softBrownMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${entry.outfit.wornCount}',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: colors.cobaltBlue,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'worn',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.softBrownMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: ClosetteSpacing.sm),
      ],
    );
  }
}

class _CalendarExpandButton extends StatelessWidget {
  const _CalendarExpandButton({
    required this.isMaximized,
    required this.onPressed,
  });

  final bool isMaximized;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Tooltip(
      message: isMaximized ? 'Minimize calendar' : 'Maximize calendar',
      child: Material(
        color: colors.creamBackground,
        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          onTap: onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ClosetteRadii.pill),
              border: Border.all(color: colors.hairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isMaximized
                      ? Icons.unfold_less_rounded
                      : Icons.unfold_more_rounded,
                  size: 16,
                  color: colors.inkBlack,
                ),
                const SizedBox(width: 4),
                Text(
                  isMaximized ? 'Minimize' : 'Maximize',
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: colors.inkBlack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
