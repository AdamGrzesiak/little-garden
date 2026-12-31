import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_garden/app/app.dart';
import 'package:little_garden/game/components/decoration_component.dart';
import 'package:little_garden/game/components/garden_island.dart';
import 'package:little_garden/game/components/paczek_component.dart';
import 'package:little_garden/game/components/plant_slot.dart';
import 'package:little_garden/game/garden_game.dart';
import 'package:little_garden/models/buddy_model.dart';
import 'package:little_garden/models/garden_model.dart';

void main() {
  testWidgets('LittleGardenApp renders HUD, Flame garden, and 5-tab navigation',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LittleGardenApp());
    await tester.pump(const Duration(milliseconds: 200));

    // Top resource bar
    expect(find.text('Seedling Keeper'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);

    // Flame GameWidget mounted on Garden screen
    expect(find.byType(GameWidget<GardenGame>), findsOneWidget);

    // Contextual welcome card visible initially
    expect(find.text('Welcome to Little Garden'), findsOneWidget);

    // Bottom navigation tabs work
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

  test('GardenGame mounts island, cottage, 6 planting slots, and PACZEK',
      () async {
    final gardenState = GardenState();
    final buddyModel = BuddyModel();
    final game = GardenGame(
      gardenState: gardenState,
      buddyModel: buddyModel,
    );

    game.onGameResize(Vector2(360, 460));
    await game.onLoad();
    game.update(0.016);

    expect(game.world.children.whereType<GardenIslandComponent>().length, 1);
    expect(game.world.children.whereType<DecorationComponent>().length, 1);
    expect(game.world.children.whereType<PlantSlotComponent>().length, 6);
    expect(game.world.children.whereType<PaczekComponent>().length, 1);

    // Selecting a slot updates selection visuals
    gardenState.selectSlot(0);
    expect(gardenState.selectedSlot?.label, 'Sunny Bed 1');

    // Petting PACZEK triggers happy state and updates buddy model
    final initialHappiness = buddyModel.happiness;
    game.petPaczekFromUi();
    expect(buddyModel.happiness, greaterThan(initialHappiness));
    expect(gardenState.selectionType, GardenSelectionType.paczek);
  });
}
