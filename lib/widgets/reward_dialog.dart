import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/garden_model.dart';

/// Cozy celebration dialog displayed when a mature plant is harvested.
class RewardDialog extends StatelessWidget {
  const RewardDialog({
    super.key,
    required this.result,
  });

  final HarvestResult result;

  static Future<void> show(
    BuildContext context, {
    required HarvestResult result,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => RewardDialog(result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reward = result.reward;

    return Dialog(
      backgroundColor: GardenColors.creamSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: GardenColors.warmBorder, width: 1.8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GardenColors.leafGreen.withValues(alpha: 0.35),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 34,
                color: GardenColors.forestGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Harvested ${result.plant.name}!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Your garden grew beautifully.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RewardBadge(
                  icon: Icons.eco_rounded,
                  label: '+${reward.coinsEarned} coins',
                  tint: GardenColors.warmCream,
                ),
                const SizedBox(width: 10),
                _RewardBadge(
                  icon: Icons.star_rounded,
                  label: '+${reward.xpEarned} XP',
                  tint: GardenColors.leafGreen.withValues(alpha: 0.45),
                ),
              ],
            ),
            if (reward.leveledUp) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: GardenColors.softPink.withValues(alpha: 0.30),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: GardenColors.softPink),
                ),
                child: Text(
                  'Level ${reward.newLevel} reached • ${reward.newTitle}!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Collect'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardBadge extends StatelessWidget {
  const _RewardBadge({
    required this.icon,
    required this.label,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: GardenColors.textPrimary),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}
