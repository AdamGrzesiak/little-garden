import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/garden_model.dart';

/// Botanical Collection journal backed by plants.json and live player discoveries.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Color _parseAccent(String hex) {
    final clean = hex.replaceFirst('#', '');
    final value = int.tryParse('FF$clean', radix: 16);
    return value == null ? GardenColors.leafGreen : Color(value);
  }

  @override
  Widget build(BuildContext context) {
    final garden = context.watch<GardenState>();
    final species = garden.plantService.allPlants;
    final discoveredIds = garden.discoveredPlantIds;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          'Plant Collection',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Discovered ${discoveredIds.length} of ${species.length} starter species.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemCount: species.length,
          itemBuilder: (context, index) {
            final plant = species[index];
            final discovered = discoveredIds.contains(plant.id);
            final tint = _parseAccent(plant.accentHex);
            final rarityLabel = plant.rarity.name[0].toUpperCase() +
                plant.rarity.name.substring(1);

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: discovered
                            ? tint.withValues(alpha: 0.55)
                            : GardenColors.warmBorder.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        discovered
                            ? Icons.local_florist_rounded
                            : Icons.help_outline_rounded,
                        color: discovered
                            ? GardenColors.forestGreen
                            : GardenColors.textSecondary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      plant.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      discovered ? rarityLabel : 'Undiscovered',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
