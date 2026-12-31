import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/player_model.dart';

/// Immutable level threshold loaded from levels.json.
class LevelDefinition {
  const LevelDefinition({
    required this.level,
    required this.xpRequired,
    required this.title,
  });

  final int level;
  final int xpRequired;
  final String title;

  factory LevelDefinition.fromJson(Map<String, dynamic> json) {
    return LevelDefinition(
      level: json['level'] as int,
      xpRequired: json['xpRequired'] as int,
      title: json['title'] as String,
    );
  }
}

/// Result returned after granting coins and XP (e.g. after harvesting).
class RewardResult {
  const RewardResult({
    required this.coinsEarned,
    required this.xpEarned,
    required this.leveledUp,
    required this.newLevel,
    required this.newTitle,
  });

  final int coinsEarned;
  final int xpEarned;
  final bool leveledUp;
  final int newLevel;
  final String newTitle;
}

/// Manages coins, XP rewards, and level progression using levels.json.
class EconomyService {
  EconomyService({required List<LevelDefinition> levels})
      : _levels = List.unmodifiable(
          [...levels]..sort((a, b) => a.level.compareTo(b.level)),
        );

  static const int plantXpReward = 5;
  static const int waterXpReward = 5;

  final List<LevelDefinition> _levels;

  List<LevelDefinition> get levels => _levels;

  static Future<EconomyService> loadFromAssets({
    String assetPath = 'lib/data/levels.json',
  }) async {
    final raw = await rootBundle.loadString(assetPath);
    return fromJsonString(raw);
  }

  static EconomyService fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final list = (decoded['levels'] as List<dynamic>)
        .map((e) => LevelDefinition.fromJson(e as Map<String, dynamic>))
        .toList();
    return EconomyService(levels: list);
  }

  bool canAfford(PlayerModel player, int cost) => player.coins >= cost;

  bool spendCoins(PlayerModel player, int cost) {
    if (cost < 0 || player.coins < cost) return false;
    player.updateState(coins: player.coins - cost);
    return true;
  }

  /// Grants coins and XP, recalculating level and XP-to-next-level cleanly.
  RewardResult grantReward(
    PlayerModel player, {
    int coins = 0,
    int xp = 0,
  }) {
    final previousLevel = player.level;
    final newTotalXp = player.totalXp + xp;
    final newCoins = player.coins + coins;

    final progress = computeLevelProgress(newTotalXp);
    player.updateState(
      coins: newCoins,
      totalXp: newTotalXp,
      level: progress.level,
      xpInLevel: progress.xpInLevel,
      xpToNextLevel: progress.xpToNextLevel,
      title: progress.title,
    );

    return RewardResult(
      coinsEarned: coins,
      xpEarned: xp,
      leveledUp: progress.level > previousLevel,
      newLevel: progress.level,
      newTitle: progress.title,
    );
  }

  /// Recomputes level display values from total accumulated XP (e.g. on save load).
  void syncPlayerLevel(PlayerModel player) {
    final progress = computeLevelProgress(player.totalXp);
    player.updateState(
      level: progress.level,
      xpInLevel: progress.xpInLevel,
      xpToNextLevel: progress.xpToNextLevel,
      title: progress.title,
    );
  }

  ({int level, int xpInLevel, int xpToNextLevel, String title})
      computeLevelProgress(int totalXp) {
    if (_levels.isEmpty) {
      return (
        level: 1,
        xpInLevel: totalXp,
        xpToNextLevel: 100,
        title: 'Seedling Keeper',
      );
    }

    var current = _levels.first;
    LevelDefinition? next;

    for (var i = 0; i < _levels.length; i++) {
      if (totalXp >= _levels[i].xpRequired) {
        current = _levels[i];
        next = (i + 1 < _levels.length) ? _levels[i + 1] : null;
      } else {
        break;
      }
    }

    if (next == null) {
      // Max level reached
      return (
        level: current.level,
        xpInLevel: 1,
        xpToNextLevel: 1,
        title: current.title,
      );
    }

    final span = (next.xpRequired - current.xpRequired).clamp(1, 1000000);
    final inLevel = (totalXp - current.xpRequired).clamp(0, span);
    return (
      level: current.level,
      xpInLevel: inLevel,
      xpToNextLevel: span,
      title: current.title,
    );
  }
}
