import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

class ClosetteShell extends StatelessWidget {
  const ClosetteShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const List<_NavTab> _tabs = [
    _NavTab(label: 'Home', icon: Icons.home_rounded),
    _NavTab(label: 'Closet', icon: Icons.checkroom_rounded),
    _NavTab(label: 'Builder', icon: Icons.auto_awesome_rounded),
    _NavTab(label: 'Outfits', icon: Icons.favorite_rounded),
    _NavTab(label: 'Profile', icon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          ClosetteSpacing.lg,
          0,
          ClosetteSpacing.lg,
          ClosetteSpacing.md,
        ),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            boxShadow: [
              BoxShadow(
                color: colors.warmShadow,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: ClosetteSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.creamBackground.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  border: Border.all(color: colors.hairline, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(_tabs.length, (index) {
                    final tab = _tabs[index];
                    final isSelected = index == currentIndex;
                    return Expanded(
                      child: Semantics(
                        selected: isSelected,
                        button: true,
                        label: tab.label,
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(ClosetteRadii.pill),
                          onTap: () => navigationShell.goBranch(
                            index,
                            initialLocation: index == currentIndex,
                          ),
                          child: SizedBox(
                            height: 52,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.cardCream
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  ClosetteRadii.pill,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    tab.icon,
                                    size: 22,
                                    color: isSelected
                                        ? colors.inkBlack
                                        : colors.softBrownMuted,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    tab.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall?.copyWith(
                                      fontSize: 10.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? colors.inkBlack
                                          : colors.softBrownMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  const _NavTab({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
