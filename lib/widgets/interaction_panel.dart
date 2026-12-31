import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/buddy_model.dart';
import '../models/garden_model.dart';
import '../services/time_service.dart';
import 'planting_dialog.dart';
import 'reward_dialog.dart';

/// Contextual interaction card shown below the isometric garden.
/// Displays relevant planting, watering, harvesting, or PACZEK actions.
class InteractionPanel extends StatelessWidget {
  const InteractionPanel({
    super.key,
    required this.onPetPaczek,
    required this.onHarvested,
  });

  final VoidCallback onPetPaczek;
  final VoidCallback onHarvested;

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
          GardenSelectionType.paczek => _buildPaczekCard(context, buddy),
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
                  'Tap any planting bed to plant, water, or harvest — or tap Paczek!',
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

    if (slot.isEmpty) {
      return _buildEmptySlotCard(context, slot);
    }

    final snapshot = garden.evaluateSlot(slot.index);
    if (snapshot == null) return _buildEmptySlotCard(context, slot);

    if (snapshot.isMature) {
      return _buildMatureSlotCard(context, garden, slot, snapshot.definition.name,
          snapshot.definition.harvestReward);
    }

    final stageName = snapshot.stage.name[0].toUpperCase() +
        snapshot.stage.name.substring(1);
    final remainingText = TimeService.formatRemaining(snapshot.remaining);

    return Container(
      key: ValueKey('slot_growing_${slot.index}'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: GardenColors.leafGreen.withValues(alpha: 0.30),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.local_florist_rounded,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${snapshot.definition.name} • $stageName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      remainingText,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: GardenColors.forestGreen,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: snapshot.progress,
                    minHeight: 7,
                    backgroundColor:
                        GardenColors.warmCream.withValues(alpha: 0.55),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      GardenColors.forestGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (slot.isWatered)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: GardenColors.skyBlue.withValues(alpha: 0.30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.water_drop_rounded,
                      size: 15, color: Color(0xFF4F7C9B)),
                  SizedBox(width: 4),
                  Text(
                    'Watered',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4F7C9B),
                    ),
                  ),
                ],
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: () => garden.waterSlot(slot.index),
              style: ElevatedButton.styleFrom(
                backgroundColor: GardenColors.skyBlue,
                foregroundColor: GardenColors.textPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: const Icon(Icons.water_drop_rounded, size: 16),
              label: const Text('Water'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptySlotCard(BuildContext context, GardenSlotModel slot) {
    return Container(
      key: ValueKey('slot_empty_${slot.index}'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: GardenColors.warmCream.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.spa_outlined,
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
                  'Fresh soil ready for a new seed.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => PlantingDialog.show(
              context,
              slotIndex: slot.index,
              slotLabel: slot.label,
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Plant'),
          ),
        ],
      ),
    );
  }

  Widget _buildMatureSlotCard(
    BuildContext context,
    GardenState garden,
    GardenSlotModel slot,
    String plantName,
    int harvestReward,
  ) {
    return Container(
      key: ValueKey('slot_mature_${slot.index}'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: GardenColors.creamSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: GardenColors.coinGold, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: GardenColors.coinGold.withValues(alpha: 0.22),
            blurRadius: 14,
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
              color: GardenColors.warmCream.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: GardenColors.coinShadow,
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
                  '$plantName is Mature!',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Ready to harvest for +$harvestReward coins.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              final result = await garden.harvestSlot(slot.index);
              if (result != null) {
                onHarvested();
                if (context.mounted) {
                  await RewardDialog.show(context, result: result);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: GardenColors.coinGold,
              foregroundColor: GardenColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text('Harvest'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaczekCard(BuildContext context, BuddyModel buddy) {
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
