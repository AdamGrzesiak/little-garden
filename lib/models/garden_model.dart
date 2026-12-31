import 'package:flutter/foundation.dart';

import 'plant_model.dart';

/// Represents what the player currently selected inside the isometric garden.
enum GardenSelectionType {
  none,
  slot,
  paczek,
}

/// State of a single planting slot on the garden island.
class GardenSlotModel {
  const GardenSlotModel({
    required this.index,
    required this.label,
    this.plantId,
    this.stage,
    this.isUnlocked = true,
  });

  final int index;
  final String label;
  final String? plantId;
  final GrowthStage? stage;
  final bool isUnlocked;

  bool get isEmpty => plantId == null;
}

/// Holds the current Phase 1 garden state and selection for the HUD & Flame view.
class GardenState extends ChangeNotifier {
  GardenState()
      : _slots = const [
          GardenSlotModel(
            index: 0,
            label: 'Sunny Bed 1',
            plantId: 'daisy',
            stage: GrowthStage.sprout,
          ),
          GardenSlotModel(
            index: 1,
            label: 'Sunny Bed 2',
            plantId: 'tulip',
            stage: GrowthStage.growing,
          ),
          GardenSlotModel(index: 2, label: 'Meadow Bed 3'),
          GardenSlotModel(index: 3, label: 'Meadow Bed 4'),
          GardenSlotModel(index: 4, label: 'Cottage Bed 5'),
          GardenSlotModel(index: 5, label: 'Cottage Bed 6'),
        ];

  final List<GardenSlotModel> _slots;
  GardenSelectionType _selectionType = GardenSelectionType.none;
  int? _selectedSlotIndex;
  int _paczekTapCount = 0;

  List<GardenSlotModel> get slots => List.unmodifiable(_slots);
  GardenSelectionType get selectionType => _selectionType;
  int? get selectedSlotIndex => _selectedSlotIndex;
  int get paczekTapCount => _paczekTapCount;

  GardenSlotModel? get selectedSlot {
    final idx = _selectedSlotIndex;
    if (_selectionType != GardenSelectionType.slot ||
        idx == null ||
        idx < 0 ||
        idx >= _slots.length) {
      return null;
    }
    return _slots[idx];
  }

  void selectSlot(int index) {
    if (index < 0 || index >= _slots.length) return;
    if (_selectionType == GardenSelectionType.slot &&
        _selectedSlotIndex == index) {
      clearSelection();
      return;
    }
    _selectionType = GardenSelectionType.slot;
    _selectedSlotIndex = index;
    notifyListeners();
  }

  void selectPaczek() {
    _selectionType = GardenSelectionType.paczek;
    _selectedSlotIndex = null;
    _paczekTapCount++;
    notifyListeners();
  }

  void clearSelection() {
    if (_selectionType == GardenSelectionType.none) return;
    _selectionType = GardenSelectionType.none;
    _selectedSlotIndex = null;
    notifyListeners();
  }
}
