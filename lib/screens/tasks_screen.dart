import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../models/quest_model.dart';

/// Phase 1 preview of Daily Tasks and cozy garden goals.
class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  static const _previewQuests = <QuestModel>[
    QuestModel(
      id: 'visit_garden',
      title: 'Morning Stroll',
      description: 'Visit your little garden today.',
      targetCount: 1,
      currentCount: 1,
      coinReward: 25,
      xpReward: 15,
    ),
    QuestModel(
      id: 'pet_paczek',
      title: 'Cozy Hello',
      description: 'Pet Paczek to brighten their day.',
      targetCount: 1,
      currentCount: 0,
      coinReward: 30,
      xpReward: 20,
    ),
    QuestModel(
      id: 'water_plants',
      title: 'Gentle Rain',
      description: 'Water 2 plants in your garden.',
      targetCount: 2,
      currentCount: 0,
      coinReward: 45,
      xpReward: 30,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Text('Daily Tasks', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Relaxed daily goals with gentle rewards. Live tracking & claiming arrive in Phase 4.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ..._previewQuests.map((quest) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            quest.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: GardenColors.warmCream.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${quest.coinReward} coins',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quest.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: quest.progress,
                        minHeight: 7,
                        backgroundColor:
                            GardenColors.warmCream.withValues(alpha: 0.55),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          GardenColors.forestGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
