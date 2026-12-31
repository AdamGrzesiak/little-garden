import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Phase 1 preview of the cozy Garden Shop (Seeds & Decorations).
class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static const _previewSeeds = <(String, int, String, Color)>[
    ('Daisy Seeds', 15, '3 min • Common', Color(0xFFFFF3C4)),
    ('Tulip Seeds', 30, '6 min • Common', GardenColors.softPink),
    ('Sunflower Seeds', 55, '10 min • Uncommon', Color(0xFFF6D57A)),
    ('Lavender Seeds', 85, '15 min • Rare', Color(0xFFD2C4E8)),
    ('Strawberry Seeds', 120, '20 min • Rare', Color(0xFFF0A2A2)),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Text('Garden Shop', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Seed packets and cozy decorations will unlock for purchase in Phase 2–4.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ..._previewSeeds.map((item) {
          final (name, price, subtitle, tint) = item;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.spa_rounded,
                        color: GardenColors.forestGreen,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: GardenColors.warmCream.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$price coins',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
