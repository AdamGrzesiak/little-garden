import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/garden_model.dart';
import '../models/plant_model.dart';
import '../models/player_model.dart';
import '../services/time_service.dart';

/// Cozy bottom sheet allowing the player to choose a seed from plants.json
/// and plant it in the selected bed.
class PlantingDialog extends StatelessWidget {
  const PlantingDialog({
    super.key,
    required this.slotIndex,
    required this.slotLabel,
  });

  final int slotIndex;
  final String slotLabel;

  static Future<bool?> show(
    BuildContext context, {
    required int slotIndex,
    required String slotLabel,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlantingDialog(
        slotIndex: slotIndex,
        slotLabel: slotLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final garden = context.watch<GardenState>();
    final player = context.watch<PlayerModel>();
    final plants = garden.plantService.allPlants;

    return Container(
      decoration: const BoxDecoration(
        color: GardenColors.creamBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: GardenColors.warmBorder, width: 1.8),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4.5,
                decoration: BoxDecoration(
                  color: GardenColors.warmBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plant in $slotLabel',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose a seed packet. Plants keep growing while you rest!',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: GardenColors.creamSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: GardenColors.warmBorder),
                  ),
                  child: Text(
                    '${player.coins} coins',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 370),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: plants.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final plant = plants[index];
                  final canAfford = player.coins >= plant.seedPrice;
                  return _PlantSeedRow(
                    plant: plant,
                    canAfford: canAfford,
                    onPlant: () async {
                      final ok = await garden.plantSeed(slotIndex, plant.id);
                      if (context.mounted && ok) {
                        Navigator.of(context).pop(true);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlantSeedRow extends StatelessWidget {
  const _PlantSeedRow({
    required this.plant,
    required this.canAfford,
    required this.onPlant,
  });

  final PlantDefinition plant;
  final bool canAfford;
  final VoidCallback onPlant;

  Color _parseAccent(String hex) {
    final clean = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$clean', radix: 16);
    return value == null ? GardenColors.leafGreen : Color(value);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _parseAccent(plant.accentHex);
    final durationLabel = TimeService.formatRemaining(
      Duration(seconds: plant.growthDurationSeconds),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GardenColors.creamSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GardenColors.warmBorder, width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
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
              children: [
                Text(
                  plant.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '$durationLabel • Harvest +${plant.harvestReward} coins • +${plant.xpReward} XP',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.2,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: canAfford ? onPlant : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: GardenColors.forestGreen,
              disabledBackgroundColor:
                  GardenColors.warmBorder.withValues(alpha: 0.6),
              foregroundColor: Colors.white,
              disabledForegroundColor: GardenColors.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: Text('${plant.seedPrice}'),
          ),
        ],
      ),
    );
  }
}
