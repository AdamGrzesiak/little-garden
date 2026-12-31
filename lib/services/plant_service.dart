import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/garden_model.dart';
import '../models/plant_model.dart';

/// Snapshot of a growing plant's real-time progress derived from timestamps.
class PlantGrowthSnapshot {
  const PlantGrowthSnapshot({
    required this.definition,
    required this.stage,
    required this.progress,
    required this.remaining,
    required this.isMature,
  });

  final PlantDefinition definition;
  final GrowthStage stage;
  final double progress;
  final Duration remaining;
  final bool isMature;
}

/// Loads plant definitions from JSON and computes offline-safe growth stages.
class PlantService {
  PlantService({required List<PlantDefinition> plants})
      : _plants = List.unmodifiable(plants),
        _byId = {for (final p in plants) p.id: p};

  final List<PlantDefinition> _plants;
  final Map<String, PlantDefinition> _byId;

  List<PlantDefinition> get allPlants => _plants;

  PlantDefinition? getById(String? id) => id == null ? null : _byId[id];

  static Future<PlantService> loadFromAssets({
    String assetPath = 'lib/data/plants.json',
  }) async {
    final raw = await rootBundle.loadString(assetPath);
    return fromJsonString(raw);
  }

  static PlantService fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final list = (decoded['plants'] as List<dynamic>)
        .map((e) => PlantDefinition.fromJson(e as Map<String, dynamic>))
        .toList();
    return PlantService(plants: list);
  }

  /// Computes growth stage and remaining time purely from UTC timestamps.
  /// Plants never die or regress when offline.
  PlantGrowthSnapshot? evaluateSlot(GardenSlotModel slot, int nowEpochMs) {
    if (slot.isEmpty) return null;
    final def = getById(slot.plantId);
    if (def == null) return null;

    final totalMs = def.growthDurationSeconds * 1000;
    if (totalMs <= 0) {
      return PlantGrowthSnapshot(
        definition: def,
        stage: GrowthStage.mature,
        progress: 1.0,
        remaining: Duration.zero,
        isMature: true,
      );
    }

    final plantedAt = slot.plantedAtEpochMs ?? nowEpochMs;
    final elapsedMs = (nowEpochMs - plantedAt).clamp(0, totalMs * 10);
    final effectiveMs = elapsedMs + slot.growthBonusMs;
    final progress = (effectiveMs / totalMs).clamp(0.0, 1.0);
    final remainingMs = (totalMs - effectiveMs).clamp(0, totalMs);

    final stage = _stageForProgress(progress);
    return PlantGrowthSnapshot(
      definition: def,
      stage: stage,
      progress: progress,
      remaining: Duration(milliseconds: remainingMs),
      isMature: stage == GrowthStage.mature,
    );
  }

  /// Calculates the growth acceleration bonus (in ms) granted by watering.
  int wateringBonusMs(PlantDefinition definition) {
    final totalMs = definition.growthDurationSeconds * 1000;
    return (totalMs * definition.wateringBoostPercent / 100).round();
  }

  GrowthStage _stageForProgress(double progress) {
    if (progress >= 1.0) return GrowthStage.mature;
    if (progress >= 0.60) return GrowthStage.growing;
    if (progress >= 0.25) return GrowthStage.sprout;
    return GrowthStage.seed;
  }
}
