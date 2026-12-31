import 'package:flutter/foundation.dart';

/// Mood states supported by PACZEK.
enum BuddyMood {
  idle,
  happy,
  pet,
  sleep,
  celebrate,
}

/// Tracks PACZEK's cozy, non-punitive companion parameters.
class BuddyModel extends ChangeNotifier {
  BuddyModel({
    int energy = 85,
    int happiness = 90,
    int friendship = 20,
    this._mood = BuddyMood.idle,
  })  : _energy = energy.clamp(0, 100),
        _happiness = happiness.clamp(0, 100),
        _friendship = friendship.clamp(0, 100);

  int _energy;
  int _happiness;
  int _friendship;
  BuddyMood _mood;

  int get energy => _energy;
  int get happiness => _happiness;
  int get friendship => _friendship;
  BuddyMood get mood => _mood;

  String get statusLine {
    switch (_mood) {
      case BuddyMood.happy:
      case BuddyMood.pet:
        return 'Paczek wiggles happily! "Hello, friend!"';
      case BuddyMood.sleep:
        return 'Paczek is enjoying a warm sunbeam nap.';
      case BuddyMood.celebrate:
        return 'Paczek is doing a tiny leaf dance!';
      case BuddyMood.idle:
        return 'Paczek is soaking up the garden breeze.';
    }
  }

  void reactToPet() {
    _mood = BuddyMood.pet;
    _happiness = (_happiness + 2).clamp(0, 100);
    notifyListeners();
  }

  void celebrate() {
    _mood = BuddyMood.celebrate;
    notifyListeners();
  }

  void setIdle() {
    if (_mood == BuddyMood.idle) return;
    _mood = BuddyMood.idle;
    notifyListeners();
  }

  void restore({
    required int energy,
    required int happiness,
    required int friendship,
  }) {
    _energy = energy.clamp(0, 100);
    _happiness = happiness.clamp(0, 100);
    _friendship = friendship.clamp(0, 100);
    notifyListeners();
  }
}
