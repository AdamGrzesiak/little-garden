import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/player_model.dart';

/// Top resource HUD displaying player level, XP bar, and coin balance.
class ResourceBar extends StatelessWidget {
  const ResourceBar({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerModel>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          // Level badge + XP progress pill
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: GardenColors.creamSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: GardenColors.warmBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: GardenColors.woodDark.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          GardenColors.leafGreen,
                          GardenColors.forestGreen,
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: GardenColors.forestGreen.withValues(alpha: 0.28),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${player.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                player.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontSize: 12.5),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${player.xp}/${player.xpToNextLevel} XP',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: player.xpProgress,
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
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Coin balance pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: GardenColors.creamSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: GardenColors.warmBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: GardenColors.woodDark.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFDF7E), GardenColors.coinGold],
                    ),
                    border: Border.fromBorderSide(
                      BorderSide(color: GardenColors.coinShadow, width: 1.4),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.eco_rounded,
                    size: 13,
                    color: Color(0xFF8A5912),
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  '${player.coins}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
