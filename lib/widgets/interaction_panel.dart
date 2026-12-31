import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/buddy_model.dart';
import '../models/garden_model.dart';

/// Contextual interaction card shown below the isometric garden.
/// Displays relevant actions only when a planting slot or PACZEK is selected.
class InteractionPanel extends StatelessWidget {
  const InteractionPanel({
    super.key,
    required this.onPetPaczek,
  });

  final VoidCallback onPetPaczek;

  @override
  Widget build(BuildContext context) {
    final garden = context.watch<GardenState>();
    final buddy = context.watch<BuddyModel>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: switch (garden.selectionType) {
          GardenSelectionType.none => _buildIdleHint(context),
          GardenSelectionType.slot => _buildSlotCard(context, garden),
          GardenSelectionType.paczek => _buildPaczekCard(context, garden, buddy),
        },
      ),
    );
  }

  Widget _buildIdleHint(BuildContext context) {
    return Container(
      key: const ValueKey('idle'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: GardenColors.creamSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: GardenColors.warmBorder, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GardenColors.leafGreen.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.touch_app_rounded,
              color: GardenColors.forestGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Welcome to Little Garden',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap any planting bed to inspect it, or tap Paczek to say hello.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(BuildContext context, GardenState garden) {
    final slot = garden.selectedSlot;
    if (slot == null) return _buildIdleHint(context);

    final isEmpty = slot.isEmpty;
    final plantTitle = isEmpty
        ? 'Empty Soil Bed'
        : '${slot.plantId![0].toUpperCase()}${slot.plantId!.substring(1)} '
            '(${slot.stage!.name})';

    return Container(
      key: ValueKey('slot_${slot.index}'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: GardenColors.creamSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: GardenColors.leafGreen, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: GardenColors.forestGreen.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isEmpty
                  ? GardenColors.warmCream.withValues(alpha: 0.65)
                  : GardenColors.leafGreen.withValues(alpha: 0.32),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              isEmpty ? Icons.spa_outlined : Icons.local_florist_rounded,
              color: GardenColors.forestGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slot.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  isEmpty
                      ? '$plantTitle • Planting arrives in Phase 2'
                      : '$plantTitle • Watering & growth arrive in Phase 2',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: garden.clearSelection,
            icon: const Icon(Icons.close_rounded, size: 20),
            color: GardenColors.textSecondary,
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildPaczekCard(
    BuildContext context,
    GardenState garden,
    BuddyModel buddy,
  ) {
    return Container(
      key: const ValueKey('paczek'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: GardenColors.creamSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: GardenColors.softPink, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: GardenColors.softPink.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: GardenColors.softPink.withValues(alpha: 0.30),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFD47B78),
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Paczek',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  buddy.statusLine,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onPetPaczek,
            style: ElevatedButton.styleFrom(
              backgroundColor: GardenColors.softPink,
              foregroundColor: GardenColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('Pet'),
          ),
        ],
      ),
    );
  }
}
