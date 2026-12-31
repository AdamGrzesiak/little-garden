import 'package:material_ui/material_ui.dart';

/// Top-level bottom navigation tabs for Little Garden.
enum GardenTab {
  garden(
    label: 'Garden',
    icon: Icons.yard_outlined,
    activeIcon: Icons.yard_rounded,
  ),
  shop(
    label: 'Shop',
    icon: Icons.storefront_outlined,
    activeIcon: Icons.storefront_rounded,
  ),
  collection(
    label: 'Collection',
    icon: Icons.local_florist_outlined,
    activeIcon: Icons.local_florist_rounded,
  ),
  paczek(
    label: 'Paczek',
    icon: Icons.favorite_outline_rounded,
    activeIcon: Icons.favorite_rounded,
  ),
  tasks(
    label: 'Tasks',
    icon: Icons.checklist_rounded,
    activeIcon: Icons.task_alt_rounded,
  );

  const GardenTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
