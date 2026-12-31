import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Phase 1 preview of the Botanical Collection journal.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  static const _species = <(String, String, bool, Color)>[
    ('Daisy', 'Common', true, Color(0xFFFFF3C4)),
    ('Tulip', 'Common', true, GardenColors.softPink),
    ('Sunflower', 'Uncommon', false, Color(0xFFF6D57A)),
    ('Lavender', 'Rare', false, Color(0xFFD2C4E8)),
    ('Strawberry', 'Rare', false, Color(0xFFF0A2A2)),
  ];

  @override
  Widget build(BuildContext context) {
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
          'Discover and harvest all five starter species in your botanical journal.',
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
          itemCount: _species.length,
          itemBuilder: (context, index) {
            final (name, rarity, discovered, tint) = _species[index];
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
                      name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      discovered ? rarity : 'Undiscovered',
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
