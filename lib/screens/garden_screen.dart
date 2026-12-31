import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../game/garden_game.dart';
import '../models/buddy_model.dart';
import '../models/garden_model.dart';
import '../widgets/interaction_panel.dart';

/// Main Garden screen hosting the Flame isometric miniature garden
/// (occupying ~58% of available screen height) and contextual interaction panel.
class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  GardenGame? _game;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game ??= GardenGame(
      gardenState: context.read<GardenState>(),
      buddyModel: context.read<BuddyModel>(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    // Target ~58% of the screen height for the isometric garden diorama
    final gardenHeight = (screenHeight * 0.58).clamp(300.0, 560.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveGardenHeight =
            gardenHeight.clamp(240.0, constraints.maxHeight * 0.78);

        return Column(
          children: [
            // Isometric Flame miniature garden viewport
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Container(
                height: effectiveGardenHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: GardenColors.warmBorder,
                    width: 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: GardenColors.woodDark.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: GameWidget(
                  game: _game!,
                  backgroundBuilder: (_) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          GardenColors.skyBlue,
                          Color(0xFFCCE0E8),
                          Color(0xFFF3E4C9),
                          GardenColors.creamBackground,
                        ],
                        stops: [0.0, 0.45, 0.78, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            // Contextual action card (only shows relevant controls)
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: InteractionPanel(
                    onPetPaczek: () => _game?.petPaczekFromUi(),
                    onHarvested: () => _game?.celebrateHarvest(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
