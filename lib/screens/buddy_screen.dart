import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/buddy_model.dart';

/// Phase 1 companion screen for PACZEK showing cozy parameters.
class BuddyScreen extends StatelessWidget {
  const BuddyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final buddy = context.watch<BuddyModel>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Text('Paczek', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Your cozy living plant companion. Full Pet, Feed, and Play routines arrive in Phase 3.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFC9E2A8),
                        GardenColors.leafGreen,
                      ],
                    ),
                    border: Border.all(
                      color: GardenColors.forestGreen.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 42,
                    color: GardenColors.forestGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  buddy.statusLine,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 18),
                _StatRow(
                  label: 'Energy',
                  value: buddy.energy,
                  color: GardenColors.skyBlue,
                  icon: Icons.wb_sunny_rounded,
                ),
                const SizedBox(height: 12),
                _StatRow(
                  label: 'Happiness',
                  value: buddy.happiness,
                  color: GardenColors.softPink,
                  icon: Icons.favorite_rounded,
                ),
                const SizedBox(height: 12),
                _StatRow(
                  label: 'Friendship',
                  value: buddy.friendship,
                  color: GardenColors.leafGreen,
                  icon: Icons.auto_awesome_rounded,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: buddy.reactToPet,
                    icon: const Icon(Icons.favorite_rounded, size: 18),
                    label: const Text('Pet Paczek'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: GardenColors.forestGreen),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            Text('$value%', style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (value / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: GardenColors.warmCream.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
