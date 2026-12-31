import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/economy_service.dart';
import '../services/plant_service.dart';
import '../services/save_service.dart';
import '../services/time_service.dart';
import 'buddy_model.dart';
import 'plant_model.dart';
import 'player_model.dart';

/// Represents what the player currently selected inside the isometric garden.
enum GardenSelectionType {
  none,
  slot,
  paczek,
}

/// Returned when a mature plant is harvested so UI can display a cozy celebration.
class HarvestResult {
  const HarvestResult({
    required this.plant,
    required this.reward,
  });

  final PlantDefinition plant;
  final RewardResult reward;
}

/// Persistent state of a single planting slot on the garden island.
class GardenSlotModel {
  const GardenSlotModel({
    required this.index,
    required this.label,
    this.plantId,
    this.plantedAtEpochMs,
    this.wateredAtEpochMs,
    this.growthBonusMs = 0,
    this.isUnlocked = true,
  });

  final int index;
  final String label;
  final String? plantId;
  final int? plantedAtEpochMs;
  final int? wateredAtEpochMs;
  final int growthBonusMs;
  final bool isUnlocked;

  bool get isEmpty => plantId == null;
  bool get isWatered => wateredAtEpochMs != null;

  GardenSlotModel copyWith({
    String? plantId,
    int? plantedAtEpochMs,
    int? wateredAtEpochMs,
    int? growthBonusMs,
    bool? isUnlocked,
    bool clearPlant = false,
  }) {
    if (clearPlant) {
      return GardenSlotModel(
        index: index,
        label: label,
        isUnlocked: isUnlocked ?? this.isUnlocked,
      );
    }
    return GardenSlotModel(
      index: index,
      label: label,
      plantId: plantId ?? this.plantId,
      plantedAtEpochMs: plantedAtEpochMs ?? this.plantedAtEpochMs,
      wateredAtEpochMs: wateredAtEpochMs ?? this.wateredAtEpochMs,
      growthBonusMs: growthBonusMs ?? this.growthBonusMs,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'index': index,
      'label': label,
      'plantId': plantId,
      'plantedAtEpochMs': plantedAtEpochMs,
      'wateredAtEpochMs': wateredAtEpochMs,
      'growthBonusMs': growthBonusMs,
      'isUnlocked': isUnlocked,
    };
  }

  factory GardenSlotModel.fromJson(Map<String, dynamic> json) {
    final index = (json['index'] as num?)?.toInt() ?? 0;
    return GardenSlotModel(
      index: index,
      label: json['label'] as String? ?? 'Garden Bed ${index + 1}',
      plantId: json['plantId'] as String?,
      plantedAtEpochMs: (json['plantedAtEpochMs'] as num?)?.toInt(),
      wateredAtEpochMs: (json['wateredAtEpochMs'] as num?)?.toInt(),
      growthBonusMs: (json['growthBonusMs'] as num?)?.toInt() ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? true,
    );
  }
}

/// Coordinates planting, timestamp-based growth, watering, harvesting,
/// and automatic local persistence across the Flame view and Flutter HUD.
class GardenState extends ChangeNotifier {
  GardenState({
    required TimeService timeService,
    required this._plantService,
    required this._economyService,
    required this._saveService,
    required this._playerModel,
    required this._buddyModel,
    bool enableGrowthTicker = true,
  })  : _timeService = timeService,
        _slots = _defaultStarterSlots(timeService.nowEpochMs()) {
    _discoveredPlantIds.add('daisy');
    if (enableGrowthTicker) {
      _ticker = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _onTick(),
      );
    }
  }

  static List<GardenSlotModel> _defaultStarterSlots(int nowEpochMs) {
    return [
      GardenSlotModel(
        index: 0,
        label: 'Sunny Bed 1',
        plantId: 'daisy',
        // Start with a sprouting Daisy (~50s elapsed) so the garden feels alive immediately
        plantedAtEpochMs: nowEpochMs - 50000,
      ),
      const GardenSlotModel(index: 1, label: 'Sunny Bed 2'),
      const GardenSlotModel(index: 2, label: 'Meadow Bed 3'),
      const GardenSlotModel(index: 3, label: 'Meadow Bed 4'),
      const GardenSlotModel(index: 4, label: 'Cottage Bed 5'),
      const GardenSlotModel(index: 5, label: 'Cottage Bed 6'),
    ];
  }

  final TimeService _timeService;
  final PlantService _plantService;
  final EconomyService _economyService;
  final SaveService _saveService;
  final PlayerModel _playerModel;
  final BuddyModel _buddyModel;

  List<GardenSlotModel> _slots;
  final Set<String> _discoveredPlantIds = {};
  GardenSelectionType _selectionType = GardenSelectionType.none;
  int? _selectedSlotIndex;
  int _paczekTapCount = 0;
  bool _isLoaded = false;
  Timer? _ticker;

  List<GardenSlotModel> get slots => List.unmodifiable(_slots);
  Set<String> get discoveredPlantIds => Set.unmodifiable(_discoveredPlantIds);
  GardenSelectionType get selectionType => _selectionType;
  int? get selectedSlotIndex => _selectedSlotIndex;
  int get paczekTapCount => _paczekTapCount;
  bool get isLoaded => _isLoaded;
  PlantService get plantService => _plantService;
  EconomyService get economyService => _economyService;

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

  PlantGrowthSnapshot? evaluateSlot(int index) {
    if (index < 0 || index >= _slots.length) return null;
    return _plantService.evaluateSlot(_slots[index], _timeService.nowEpochMs());
  }

  /// Restores saved progression from SharedPreferences (if present and valid).
  Future<void> initialize() async {
    final saved = await _saveService.load();
    if (saved != null) {
      _playerModel.updateState(
        coins: saved.coins,
        totalXp: saved.totalXp,
      );
      _economyService.syncPlayerLevel(_playerModel);

      if (saved.slots.length == 6) {
        _slots = List<GardenSlotModel>.from(saved.slots);
      }
      _discoveredPlantIds
        ..clear()
        ..addAll(saved.discoveredPlantIds);
      _buddyModel.restore(
        energy: saved.buddyEnergy,
        happiness: saved.buddyHappiness,
        friendship: saved.buddyFriendship,
      );
    } else {
      _economyService.syncPlayerLevel(_playerModel);
    }

    _isLoaded = true;
    notifyListeners();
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
    unawaited(_persist());
  }

  void clearSelection() {
    if (_selectionType == GardenSelectionType.none) return;
    _selectionType = GardenSelectionType.none;
    _selectedSlotIndex = null;
    notifyListeners();
  }

  /// Plants a seed in an empty slot, deducts seed price, awards planting XP, and saves.
  Future<bool> plantSeed(int slotIndex, String plantId) async {
    if (slotIndex < 0 || slotIndex >= _slots.length) return false;
    final slot = _slots[slotIndex];
    if (!slot.isEmpty || !slot.isUnlocked) return false;

    final def = _plantService.getById(plantId);
    if (def == null) return false;
    if (!_economyService.spendCoins(_playerModel, def.seedPrice)) {
      return false;
    }

    final now = _timeService.nowEpochMs();
    _slots[slotIndex] = slot.copyWith(
      plantId: def.id,
      plantedAtEpochMs: now,
      wateredAtEpochMs: null,
      growthBonusMs: 0,
    );
    _discoveredPlantIds.add(def.id);
    _economyService.grantReward(_playerModel, xp: EconomyService.plantXpReward);
    notifyListeners();
    await _persist();
    return true;
  }

  /// Accelerates a growing plant's growth once per planting cycle and saves.
  Future<bool> waterSlot(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= _slots.length) return false;
    final slot = _slots[slotIndex];
    if (slot.isEmpty || slot.isWatered) return false;

    final snapshot = evaluateSlot(slotIndex);
    if (snapshot == null || snapshot.isMature) return false;

    final bonusMs = _plantService.wateringBonusMs(snapshot.definition);
    _slots[slotIndex] = slot.copyWith(
      wateredAtEpochMs: _timeService.nowEpochMs(),
      growthBonusMs: slot.growthBonusMs + bonusMs,
    );
    _economyService.grantReward(_playerModel, xp: EconomyService.waterXpReward);
    notifyListeners();
    await _persist();
    return true;
  }

  /// Harvests a mature plant, grants coins & XP, clears the bed, and saves.
  Future<HarvestResult?> harvestSlot(int slotIndex) async {
    if (slotIndex < 0 || slotIndex >= _slots.length) return null;
    final slot = _slots[slotIndex];
    if (slot.isEmpty) return null;

    final snapshot = evaluateSlot(slotIndex);
    if (snapshot == null || !snapshot.isMature) return null;

    final def = snapshot.definition;
    _slots[slotIndex] = slot.copyWith(clearPlant: true);
    _discoveredPlantIds.add(def.id);
    final reward = _economyService.grantReward(
      _playerModel,
      coins: def.harvestReward,
      xp: def.xpReward,
    );
    _buddyModel.celebrate();
    notifyListeners();
    await _persist();

    return HarvestResult(plant: def, reward: reward);
  }

  void _onTick() {
    // Only rebuild listeners if at least one bed currently has a plant
    if (_slots.any((s) => !s.isEmpty)) {
      notifyListeners();
    }
  }

  Future<void> _persist() {
    return _saveService.save(
      player: _playerModel,
      garden: this,
      buddy: _buddyModel,
      nowEpochMs: _timeService.nowEpochMs(),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
