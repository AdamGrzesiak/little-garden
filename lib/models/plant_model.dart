/// Growth stages for every plant species in Little Garden.
enum GrowthStage {
  seed,
  sprout,
  growing,
  mature,
}

/// Rarity tiers for plants in the collection.
enum PlantRarity {
  common,
  uncommon,
  rare,
}

/// Immutable configuration for a plant species loaded from JSON.
class PlantDefinition {
  const PlantDefinition({
    required this.id,
    required this.name,
    required this.seedPrice,
    required this.growthDurationSeconds,
    required this.harvestReward,
    required this.xpReward,
    required this.rarity,
    required this.wateringBoostPercent,
    required this.accentHex,
  });

  final String id;
  final String name;
  final int seedPrice;
  final int growthDurationSeconds;
  final int harvestReward;
  final int xpReward;
  final PlantRarity rarity;
  final int wateringBoostPercent;
  final String accentHex;

  factory PlantDefinition.fromJson(Map<String, dynamic> json) {
    return PlantDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      seedPrice: json['seedPrice'] as int,
      growthDurationSeconds: json['growthDurationSeconds'] as int,
      harvestReward: json['harvestReward'] as int,
      xpReward: json['xpReward'] as int,
      rarity: PlantRarity.values.firstWhere(
        (r) => r.name == (json['rarity'] as String? ?? 'common'),
        orElse: () => PlantRarity.common,
      ),
      wateringBoostPercent: json['wateringBoostPercent'] as int? ?? 25,
      accentHex: json['accentColor'] as String? ?? '#A8C98A',
    );
  }
}
