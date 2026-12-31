import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_garden/app/app.dart';
import 'package:little_garden/game/components/decoration_component.dart';
import 'package:little_garden/game/components/garden_island.dart';
import 'package:little_garden/game/components/paczek_component.dart';
import 'package:little_garden/game/components/plant_slot.dart';
import 'package:little_garden/game/garden_game.dart';
import 'package:little_garden/models/buddy_model.dart';
import 'package:little_garden/models/garden_model.dart';
import 'package:little_garden/models/plant_model.dart';
import 'package:little_garden/models/player_model.dart';
import 'package:little_garden/services/economy_service.dart';
import 'package:little_garden/services/plant_service.dart';
import 'package:little_garden/services/save_service.dart';
import 'package:little_garden/services/time_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

PlantService _testPlantService() {
  return PlantService(
    plants: const [
      PlantDefinition(
        id: 'daisy',
        name: 'Daisy',
        seedPrice: 15,
        growthDurationSeconds: 180,
        harvestReward: 35,
        xpReward: 15,
        rarity: PlantRarity.common,
        wateringBoostPercent: 25,
        accentHex: '#FFF8DC',
      ),
      PlantDefinition(
        id: 'tulip',
        name: 'Tulip',
        seedPrice: 30,
        growthDurationSeconds: 360,
        harvestReward: 70,
        xpReward: 25,
        rarity: PlantRarity.common,
        wateringBoostPercent: 25,
        accentHex: '#E9A9A7',
      ),
    ],
  );
}

EconomyService _testEconomyService() {
  return EconomyService(
    levels: const [
      LevelDefinition(level: 1, xpRequired: 0, title: 'Seedling Keeper'),
      LevelDefinition(level: 2, xpRequired: 100, title: 'Sprout Friend'),
      LevelDefinition(level: 3, xpRequired: 240, title: 'Dew Collector'),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LittleGardenApp renders HUD, Flame garden, and 5-tab navigation',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      LittleGardenApp(
        plantService: _testPlantService(),
        economyService: _testEconomyService(),
        enableGrowthTicker: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Seedling Keeper'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.byType(GameWidget<GardenGame>), findsOneWidget);
    expect(find.text('Welcome to Little Garden'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Garden Shop'), findsOneWidget);

    await tester.tap(find.text('Collection'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Plant Collection'), findsOneWidget);

    await tester.tap(find.text('Paczek'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Pet Paczek'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Daily Tasks'), findsOneWidget);

    await tester.tap(find.text('Garden'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(GameWidget<GardenGame>), findsOneWidget);
  });

  test('Phase 2: planting, timestamp growth, watering, harvesting, and offline safety',
      () async {
    var fakeNow = DateTime.utc(2026, 12, 31, 10, 0, 0);
    final timeService = TimeService(clock: () => fakeNow);
    final plantService = _testPlantService();
    final economyService = _testEconomyService();
    final saveService = SaveService();
    final player = PlayerModel(coins: 120, totalXp: 80, xpInLevel: 80);
    final buddy = BuddyModel();

    final garden = GardenState(
      timeService: timeService,
      plantService: plantService,
      economyService: economyService,
      saveService: saveService,
      playerModel: player,
      buddyModel: buddy,
      enableGrowthTicker: false,
    );
    await garden.initialize();

    // Plant Tulip in empty Bed 2 (index 1), costs 30 coins, grants +5 XP
    final planted = await garden.plantSeed(1, 'tulip');
    expect(planted, isTrue);
    expect(player.coins, 90);
    expect(player.totalXp, 85);
    expect(garden.evaluateSlot(1)?.stage, GrowthStage.seed);

    // Water Bed 2 -> +25% speed bonus (90s of 360s) -> immediately reaches Sprout, +5 XP
    final watered = await garden.waterSlot(1);
    expect(watered, isTrue);
    expect(player.totalXp, 90);
    expect(garden.evaluateSlot(1)?.stage, GrowthStage.sprout);
    // Double watering is ignored
    expect(await garden.waterSlot(1), isFalse);

    // Simulate 30 days offline: plant is Mature and NEVER dies!
    fakeNow = fakeNow.add(const Duration(days: 30));
    final matureSnap = garden.evaluateSlot(1);
    expect(matureSnap?.stage, GrowthStage.mature);
    expect(matureSnap?.isMature, isTrue);

    // Harvest -> +70 coins, +25 XP (90 + 25 = 115 -> Level 2!)
    final result = await garden.harvestSlot(1);
    expect(result, isNotNull);
    expect(result!.reward.coinsEarned, 70);
    expect(result.reward.xpEarned, 25);
    expect(result.reward.leveledUp, isTrue);
    expect(player.level, 2);
    expect(player.coins, 160);
    expect(garden.slots[1].isEmpty, isTrue);
    expect(garden.discoveredPlantIds.contains('tulip'), isTrue);

    // Verify SaveService persisted state and restores cleanly on restart
    final restoredPlayer = PlayerModel();
    final restoredBuddy = BuddyModel();
    final restoredGarden = GardenState(
      timeService: timeService,
      plantService: plantService,
      economyService: economyService,
      saveService: saveService,
      playerModel: restoredPlayer,
      buddyModel: restoredBuddy,
      enableGrowthTicker: false,
    );
    await restoredGarden.initialize();

    expect(restoredPlayer.coins, 160);
    expect(restoredPlayer.level, 2);
    expect(restoredGarden.discoveredPlantIds.contains('tulip'), isTrue);
  });

  test('SaveService handles corrupted save JSON safely without throwing',
      () async {
    SharedPreferences.setMockInitialValues({
      SaveService.storageKey: '{not valid json!!!',
    });
    final saveService = SaveService();
    final loaded = await saveService.load();
    expect(loaded, isNull);
  });

  test('GardenGame mounts island, cottage, 6 planting slots, and PACZEK',
      () async {
    final player = PlayerModel();
    final buddy = BuddyModel();
    final gardenState = GardenState(
      timeService: TimeService(),
      plantService: _testPlantService(),
      economyService: _testEconomyService(),
      saveService: SaveService(),
      playerModel: player,
      buddyModel: buddy,
      enableGrowthTicker: false,
    );

    final game = GardenGame(
      gardenState: gardenState,
      buddyModel: buddy,
    );

    game.onGameResize(Vector2(360, 460));
    await game.onLoad();
    game.update(0.016);

    expect(game.world.children.whereType<GardenIslandComponent>().length, 1);
    expect(game.world.children.whereType<DecorationComponent>().length, 1);
    expect(game.world.children.whereType<PlantSlotComponent>().length, 6);
    expect(game.world.children.whereType<PaczekComponent>().length, 1);
  });
}
