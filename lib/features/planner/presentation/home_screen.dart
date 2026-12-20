import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants.dart';
import '../../../core/router.dart';
import '../../../core/theme.dart';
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning!';
    if (hour < 17) return 'Good afternoon!';
    return 'Good evening!';
  }

  List<DateTime> _currentWeekDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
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
                              color: ctx.closetteColors.cherryRed,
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
    final outfitsAsync = ref.watch(hydratedOutfitsProvider);
    final plansAsync = ref.watch(plannedOutfitsStreamProvider);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = PlannedOutfitModel.formatDateKey(today);
    final selectedKey = PlannedOutfitModel.formatDateKey(_selectedDate);
    final weekDays = _currentWeekDays();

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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ClosetteSpacing.lg,
            ClosetteSpacing.lg,
            ClosetteSpacing.lg,
            116,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Closette Café',
                        style: ClosetteTheme.handwrittenStyle(
                          context,
                          fontSize: 22,
                          color: colors.deepBlue,
                        ),
                      ),
                      Text(
                        _greeting(),
                        style: context.textTheme.displayMedium,
                      ),
                    ],
                  ),
                ),
                const MascotIllustration(size: 64),
              ],
            ).animate().fadeIn(duration: 240.ms),
            const SizedBox(height: ClosetteSpacing.lg),

            // Banner 1: Today's outfit
            _buildTodaysOutfitBanner(today, todayOutfit, outfits),
            const SizedBox(height: ClosetteSpacing.md),

            // Banner 2: Add new item
            ClosetteBannerCard(
              eyebrow: 'Fresh in your wardrobe?',
              title: 'Add New Piece',
              subtitle: 'Snap a top or bottom to grow your digital closet',
              icon: Icons.add_a_photo_rounded,
              accentBackground: colors.powderBlue.withValues(alpha: 0.45),
              onTap: () => context.push(ClosetteRoutes.addItem),
            ).animate().fadeIn(duration: 260.ms, delay: 60.ms),
            const SizedBox(height: ClosetteSpacing.xl),

            // Week view outfit planner
            Row(
              children: [
                Text(
                  'This Week\'s Looks',
                  style: context.textTheme.headlineSmall,
                ),
                const Spacer(),
                Text(
                  DateFormat.MMMM().format(_selectedDate),
                  style: ClosetteTheme.handwrittenStyle(
                    context,
                    fontSize: 19,
                    color: colors.deepBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: ClosetteSpacing.md),
            SizedBox(
              height: 80,
              child: Row(
                children: weekDays.map((day) {
                  final key = PlannedOutfitModel.formatDateKey(day);
                  final isSelected = key == selectedKey;
                  final isToday = key == todayKey;
                  final hasPlan = plansByDate.containsKey(key);

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(ClosetteRadii.md),
                        onTap: () => setState(() => _selectedDate = day),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors.powderBlue
                                : colors.cardCream,
                            borderRadius:
                                BorderRadius.circular(ClosetteRadii.md),
                            border: Border.all(
                              color: isToday
                                  ? colors.cherryRed
                                  : colors.softBrown,
                              width: isToday ? 1.8 : 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                DateFormat.E().format(day).substring(0, 2),
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: isSelected
                                      ? colors.deepBlue
                                      : colors.softBrownMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${day.day}',
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: isSelected
                                      ? colors.deepBlue
                                      : colors.softBrown,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasPlan
                                      ? colors.cherryRed
                                      : Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: ClosetteSpacing.md),
            ClosetteCard(
              onTap: () => _pickOutfitForDate(
                _selectedDate,
                outfits,
                selectedOutfit?.outfit.id,
              ),
              child: selectedOutfit == null
                  ? Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          color: colors.deepBlue,
                        ),
                        const SizedBox(width: ClosetteSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat.MMMMEEEEd().format(_selectedDate),
                                style: context.textTheme.titleSmall,
                              ),
                              Text(
                                'No outfit planned — tap to assign one',
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.add_rounded, color: colors.cherryRed),
                      ],
                    )
                  : Row(
                      children: [
                        SizedBox(
                          width: 52,
                          height: 68,
                          child: Column(
                            children: [
                              Expanded(
                                child: ClosetteImage(
                                  imagePath: selectedOutfit.top?.imagePath,
                                  borderRadius: 8,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Expanded(
                                child: ClosetteImage(
                                  imagePath: selectedOutfit.bottom?.imagePath,
                                  borderRadius: 8,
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
                                DateFormat.MMMMEEEEd().format(_selectedDate),
                                style: context.textTheme.bodySmall,
                              ),
                              Text(
                                selectedOutfit.outfit.name,
                                style: context.textTheme.titleMedium,
                              ),
                              Text(
                                selectedOutfit.outfit.occasion,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.deepBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _pickOutfitForDate(
                            _selectedDate,
                            outfits,
                            selectedOutfit.outfit.id,
                          ),
                          child: const Text('Change'),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysOutfitBanner(
    DateTime today,
    OutfitWithItems? todayOutfit,
    List<OutfitWithItems> outfits,
  ) {
    final colors = context.closetteColors;

    if (todayOutfit == null) {
      return ClosetteBannerCard(
        eyebrow: 'Today\'s outfit',
        title: 'Nothing picked yet',
        subtitle: 'Tap to choose a saved look for today',
        icon: Icons.wb_sunny_rounded,
        accentBackground: colors.butterTint,
        onTap: () => _pickOutfitForDate(today, outfits, null),
      );
    }

    return ClosetteCard(
      backgroundColor: colors.butterTint,
      borderRadius: ClosetteRadii.xl,
      onTap: () => context.push('/outfits/${todayOutfit.outfit.id}'),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 76,
            child: Column(
              children: [
                Expanded(
                  child: ClosetteImage(
                    imagePath: todayOutfit.top?.imagePath,
                    borderRadius: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: ClosetteImage(
                    imagePath: todayOutfit.bottom?.imagePath,
                    borderRadius: 10,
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
                  'Today\'s outfit',
                  style: ClosetteTheme.handwrittenStyle(
                    context,
                    fontSize: 18,
                    color: colors.deepBlue,
                  ),
                ),
                Text(
                  todayOutfit.outfit.name,
                  style: context.textTheme.titleLarge,
                ),
                Text(
                  '${todayOutfit.outfit.occasion} • Worn ${todayOutfit.outfit.wornCount}x',
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Mark as worn',
            onPressed: () async {
              await ref
                  .read(outfitRepositoryProvider)
                  .markAsWorn(todayOutfit.outfit.id);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Marked today\'s outfit as worn!')),
              );
            },
            icon: Icon(
              Icons.check_circle_rounded,
              color: colors.cherryRed,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
