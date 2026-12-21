import 'dart:io';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants.dart';
import '../../../../core/theme.dart';
import '../../../../data/models/planned_outfit_model.dart';
import '../../../../data/models/saved_outfit_model.dart';

/// Visual sticker-style monthly calendar where each planned day displays
/// the outfit's top + bottom cutouts inside a soft rounded tile.
class MonthlyStickerCalendar extends StatelessWidget {
  const MonthlyStickerCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.today,
    required this.plansByDate,
    required this.outfitsById,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final DateTime today;
  final Map<String, PlannedOutfitModel> plansByDate;
  final Map<String, OutfitWithItems> outfitsById;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(focusedMonth.year, focusedMonth.month);
    // Sunday = 0, Monday = 1, ..., Saturday = 6
    final leadingEmpty = firstOfMonth.weekday % 7;
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final todayKey = PlannedOutfitModel.formatDateKey(today);
    final selectedKey = PlannedOutfitModel.formatDateKey(selectedDate);

    const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Container(
      padding: const EdgeInsets.all(ClosetteSpacing.md),
      decoration: BoxDecoration(
        color: colors.creamBackground,
        borderRadius: BorderRadius.circular(ClosetteRadii.xl),
        border: Border.all(color: colors.hairline),
      ),
      child: Column(
        children: [
          // Month header: < Month Year >
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onPreviousMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Previous month',
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: ClosetteSpacing.sm),
              Text(
                DateFormat.yMMMM().format(focusedMonth),
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: ClosetteSpacing.sm),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Next month',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: ClosetteSpacing.sm),

          // Weekday headers
          Row(
            children: weekdays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.softBrownMuted,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: ClosetteSpacing.sm),

          // 7-column sticker grid
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rowCount * 7,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leadingEmpty + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }

              final day =
                  DateTime(focusedMonth.year, focusedMonth.month, dayNumber);
              final key = PlannedOutfitModel.formatDateKey(day);
              final plan = plansByDate[key];
              final outfit =
                  plan != null ? outfitsById[plan.outfitId] : null;
              final isSelected = key == selectedKey;
              final isToday = key == todayKey;

              return _StickerDayTile(
                dayNumber: dayNumber,
                outfit: outfit,
                isSelected: isSelected,
                isToday: isToday,
                onTap: () => onSelectDate(day),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StickerDayTile extends StatelessWidget {
  const _StickerDayTile({
    required this.dayNumber,
    required this.outfit,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final int dayNumber;
  final OutfitWithItems? outfit;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final hasOutfit = outfit != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: hasOutfit
              ? colors.sageTint.withValues(alpha: 0.55)
              : colors.cardCream,
          borderRadius: BorderRadius.circular(ClosetteRadii.sm),
          border: Border.all(
            color: isSelected
                ? colors.inkBlack
                : (isToday ? colors.cobaltBlue : Colors.transparent),
            width: isSelected ? 2 : 1.4,
          ),
        ),
        child: hasOutfit
            ? Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        Expanded(
                          child: _StickerPiece(
                            imagePath: outfit!.top?.imagePath,
                          ),
                        ),
                        Expanded(
                          child: _StickerPiece(
                            imagePath: outfit!.bottom?.imagePath,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 1,
                    left: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 0.5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.creamBackground.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$dayNumber',
                        style: context.textTheme.bodySmall?.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: colors.inkBlack,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Text(
                  '$dayNumber',
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    color: isToday ? colors.cobaltBlue : colors.inkBlack,
                  ),
                ),
              ),
      ),
    );
  }
}

class _StickerPiece extends StatelessWidget {
  const _StickerPiece({required this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null || path.isEmpty || !File(path).existsSync()) {
      return Icon(
        Icons.checkroom_rounded,
        size: 13,
        color: context.closetteColors.softBrownMuted,
      );
    }
    return Image.file(
      File(path),
      fit: BoxFit.contain,
    );
  }
}
