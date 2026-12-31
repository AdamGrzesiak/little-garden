import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../../models/buddy_model.dart';
import '../../models/garden_model.dart';
import 'camera/garden_camera.dart';
import 'components/ambient_component.dart';
import 'components/decoration_component.dart';
import 'components/garden_island.dart';
import 'components/paczek_component.dart';
import 'components/plant_slot.dart';

/// Main FlameGame driving the interactive isometric Little Garden diorama.
class GardenGame extends FlameGame with TapCallbacks {
  GardenGame({
    required this.gardenState,
    required this.buddyModel,
  }) : super(
          world: World(),
        );

  final GardenState gardenState;
  final BuddyModel buddyModel;

  final List<PlantSlotComponent> _slotComponents = [];
  late final PaczekComponent _paczekComponent;

  /// Six spacious isometric planting slot positions arranged in two neat rows.
  static final List<Vector2> _slotPositions = [
    // Front-left row (Beds 1–3)
    Vector2(-86, 12),
    Vector2(-38, 36),
    Vector2(10, 60),
    // Mid-right row (Beds 4–6)
    Vector2(-12, -16),
    Vector2(36, 8),
    Vector2(84, 32),
  ];

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera = GardenCameraConfig.create(world: world);

    // 1. Sky backdrop, clouds, sunlight motes, butterfly
    await world.add(AmbientComponent());

    // 2. Isometric grass island, soil cliff, stone path, wooden fence
    await world.add(GardenIslandComponent());

    // 3. Cozy cottage, flowering bushes, watering can
    await world.add(DecorationComponent());

    // 4. Six interactive isometric planting slots
    for (var i = 0; i < _slotPositions.length; i++) {
      final slotComp = PlantSlotComponent(
        slotIndex: i,
        position: _slotPositions[i],
        priority: 10 + i,
        onSlotTapped: _handleSlotTapped,
      );
      _slotComponents.add(slotComp);
      await world.add(slotComp);
    }

    // 5. Cute living plant buddy PACZEK in the sunlit upper-right clearing
    _paczekComponent = PaczekComponent(
      position: Vector2(92, -12),
      onTapped: _handlePaczekTapped,
    );
    await world.add(_paczekComponent);

    gardenState.addListener(_syncVisuals);
    _syncVisuals();
  }

  @override
  void onRemove() {
    gardenState.removeListener(_syncVisuals);
    super.onRemove();
  }

  @override
  void onTapUp(TapUpEvent event) {
    if (!event.handled) {
      gardenState.clearSelection();
    }
  }

  void _handleSlotTapped(int index) {
    gardenState.selectSlot(index);
  }

  void _handlePaczekTapped() {
    buddyModel.reactToPet();
    gardenState.selectPaczek();
  }

  void petPaczekFromUi() {
    _paczekComponent.triggerHappyReaction();
    buddyModel.reactToPet();
    gardenState.selectPaczek();
  }

  void celebrateHarvest() {
    _paczekComponent.triggerHappyReaction();
  }

  void _syncVisuals() {
    final slots = gardenState.slots;
    final selectedSlot = gardenState.selectedSlotIndex;
    for (var i = 0; i < _slotComponents.length && i < slots.length; i++) {
      final comp = _slotComponents[i];
      comp.syncState(
        slot: slots[i],
        snapshot: gardenState.evaluateSlot(i),
        selected: gardenState.selectionType == GardenSelectionType.slot &&
            selectedSlot == i,
      );
    }
    _paczekComponent.isSelected =
        gardenState.selectionType == GardenSelectionType.paczek;
  }
}
