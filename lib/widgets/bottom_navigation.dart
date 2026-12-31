import 'package:material_ui/material_ui.dart';

import '../app/router.dart';
import '../app/theme.dart';

/// Cozy floating pill bottom navigation bar with 5 primary game destinations.
class GardenBottomNavigation extends StatelessWidget {
  const GardenBottomNavigation({
    super.key,
    required this.currentTab,
    required this.onSelectTab,
  });

  final GardenTab currentTab;
  final ValueChanged<GardenTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: GardenColors.creamSurface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: GardenColors.warmBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: GardenColors.woodDark.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: GardenTab.values.map((tab) {
              final isSelected = tab == currentTab;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelectTab(tab),
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? GardenColors.leafGreen.withValues(alpha: 0.34)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? tab.activeIcon : tab.icon,
                          size: 22,
                          color: isSelected
                              ? GardenColors.forestGreen
                              : GardenColors.textSecondary,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tab.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? GardenColors.forestGreen
                                : GardenColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
