import 'package:flutter/foundation.dart';

/// Tracks player level, experience, and coin balance.
class PlayerModel extends ChangeNotifier {
  PlayerModel({
    this._level = 1,
    this._totalXp = 35,
    this._xpInLevel = 35,
    this._xpToNextLevel = 100,
    this._coins = 120,
    this._title = 'Seedling Keeper',
  });

  int _level;
  int _totalXp;
  int _xpInLevel;
  int _xpToNextLevel;
  int _coins;
  String _title;

  int get level => _level;
  int get totalXp => _totalXp;
  int get xp => _xpInLevel;
  int get xpToNextLevel => _xpToNextLevel;
  int get coins => _coins;
  String get title => _title;

  double get xpProgress =>
      _xpToNextLevel <= 0 ? 0 : (_xpInLevel / _xpToNextLevel).clamp(0.0, 1.0);

  void updateState({
    int? level,
    int? totalXp,
    int? xpInLevel,
    int? xpToNextLevel,
    int? coins,
    String? title,
  }) {
    if (level != null) _level = level;
    if (totalXp != null) _totalXp = totalXp;
    if (xpInLevel != null) _xpInLevel = xpInLevel;
    if (xpToNextLevel != null) _xpToNextLevel = xpToNextLevel;
    if (coins != null) _coins = coins;
    if (title != null) _title = title;
    notifyListeners();
  }
}
