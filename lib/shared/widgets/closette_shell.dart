import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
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
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: ClosetteSpacing.sm),
          decoration: BoxDecoration(
            color: colors.powderBlue,
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            border: Border.all(color: colors.softBrown, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: colors.warmShadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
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
                    borderRadius: BorderRadius.circular(ClosetteRadii.pill),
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
                          borderRadius:
                              BorderRadius.circular(ClosetteRadii.pill),
                          border: isSelected
                              ? Border.all(color: colors.softBrown, width: 1.2)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tab.icon,
                              size: 22,
                              color: isSelected
                                  ? colors.cherryRed
                                  : colors.deepBlue,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              tab.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                color: isSelected
                                    ? colors.softBrown
                                    : colors.deepBlue,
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
    );
  }
}

class _NavTab {
  const _NavTab({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
