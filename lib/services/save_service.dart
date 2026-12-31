import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/buddy_model.dart';
import '../models/garden_model.dart';
import '../models/player_model.dart';

/// Versioned snapshot of persistent local game progression.
class SaveData {
  const SaveData({
    required this.version,
    required this.savedAtEpochMs,
    required this.coins,
    required this.totalXp,
    required this.slots,
    required this.discoveredPlantIds,
    required this.buddyEnergy,
    required this.buddyHappiness,
    required this.buddyFriendship,
  });

  static const int currentVersion = 1;

  final int version;
  final int savedAtEpochMs;
  final int coins;
  final int totalXp;
  final List<GardenSlotModel> slots;
  final Set<String> discoveredPlantIds;
  final int buddyEnergy;
  final int buddyHappiness;
  final int buddyFriendship;

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'savedAtEpochMs': savedAtEpochMs,
      'player': {
        'coins': coins,
        'totalXp': totalXp,
      },
      'slots': slots.map((s) => s.toJson()).toList(),
      'discoveredPlantIds': discoveredPlantIds.toList(),
      'buddy': {
        'energy': buddyEnergy,
        'happiness': buddyHappiness,
        'friendship': buddyFriendship,
      },
    };
  }

  /// Parses versioned save JSON safely, applying forward-compatible defaults
  /// so future fields never wipe existing progression.
  static SaveData? tryFromJson(Map<String, dynamic> json) {
    try {
      final version = (json['version'] as num?)?.toInt() ?? 1;
      final savedAt = (json['savedAtEpochMs'] as num?)?.toInt() ?? 0;

      final playerMap = json['player'] as Map<String, dynamic>? ?? const {};
      final coins = (playerMap['coins'] as num?)?.toInt() ?? 120;
      final totalXp = (playerMap['totalXp'] as num?)?.toInt() ?? 0;

      final rawSlots = json['slots'] as List<dynamic>? ?? const [];
      final slots = <GardenSlotModel>[];
      for (final item in rawSlots) {
        if (item is Map<String, dynamic>) {
          slots.add(GardenSlotModel.fromJson(item));
        }
      }

      final rawDiscovered =
          json['discoveredPlantIds'] as List<dynamic>? ?? const [];
      final discovered = rawDiscovered.whereType<String>().toSet();

      final buddyMap = json['buddy'] as Map<String, dynamic>? ?? const {};
      final energy = (buddyMap['energy'] as num?)?.toInt() ?? 85;
      final happiness = (buddyMap['happiness'] as num?)?.toInt() ?? 90;
      final friendship = (buddyMap['friendship'] as num?)?.toInt() ?? 20;

      return SaveData(
        version: version,
        savedAtEpochMs: savedAt,
        coins: coins.clamp(0, 99999999),
        totalXp: totalXp.clamp(0, 99999999),
        slots: slots,
        discoveredPlantIds: discovered,
        buddyEnergy: energy.clamp(0, 100),
        buddyHappiness: happiness.clamp(0, 100),
        buddyFriendship: friendship.clamp(0, 100),
      );
    } catch (e) {
      debugPrint('LittleGarden SaveData parse error: $e');
      return null;
    }
  }
}

/// Handles automatic versioned local persistence using SharedPreferences
/// with safe recovery on missing or corrupted data.
class SaveService {
  SaveService({this._prefs});

  static const String storageKey = 'little_garden_save_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Loads saved progression, returning null if none exists or data is corrupted.
  Future<SaveData?> load() async {
    try {
      final prefs = await _getPrefs();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return SaveData.tryFromJson(decoded);
    } catch (e) {
      debugPrint('LittleGarden SaveService load failed safely: $e');
      return null;
    }
  }

  /// Persists current game state automatically after important player actions.
  Future<bool> save({
    required PlayerModel player,
    required GardenState garden,
    required BuddyModel buddy,
    required int nowEpochMs,
  }) async {
    try {
      final prefs = await _getPrefs();
      final data = SaveData(
        version: SaveData.currentVersion,
        savedAtEpochMs: nowEpochMs,
        coins: player.coins,
        totalXp: player.totalXp,
        slots: garden.slots,
        discoveredPlantIds: garden.discoveredPlantIds,
        buddyEnergy: buddy.energy,
        buddyHappiness: buddy.happiness,
        buddyFriendship: buddy.friendship,
      );
      return await prefs.setString(storageKey, jsonEncode(data.toJson()));
    } catch (e) {
      debugPrint('LittleGarden SaveService save failed safely: $e');
      return false;
    }
  }

  Future<void> clear() async {
    final prefs = await _getPrefs();
    await prefs.remove(storageKey);
  }
}
