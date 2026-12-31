/// Model for daily tasks and cozy achievements.
class QuestModel {
  const QuestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    required this.currentCount,
    required this.coinReward,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String description;
  final int targetCount;
  final int currentCount;
  final int coinReward;
  final int xpReward;

  bool get isCompleted => currentCount >= targetCount;

  double get progress =>
      targetCount <= 0 ? 1.0 : (currentCount / targetCount).clamp(0.0, 1.0);
}
