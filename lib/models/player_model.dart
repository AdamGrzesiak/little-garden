import 'package:flutter/foundation.dart';

/// Tracks player level, experience, and coin balance.
class PlayerModel extends ChangeNotifier {
  PlayerModel({
    this.level = 1,
    this.xp = 35,
    this.xpToNextLevel = 100,
    this.coins = 120,
    this.title = 'Seedling Keeper',
  });

  final int level;
  final int xp;
  final int xpToNextLevel;
  final int coins;
  final String title;

  double get xpProgress =>
      xpToNextLevel <= 0 ? 0 : (xp / xpToNextLevel).clamp(0.0, 1.0);
}
