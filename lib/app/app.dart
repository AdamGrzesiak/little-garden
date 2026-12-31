import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/buddy_model.dart';
import '../models/garden_model.dart';
import '../models/player_model.dart';
import '../screens/buddy_screen.dart';
import '../screens/collection_screen.dart';
import '../screens/garden_screen.dart';
import '../screens/shop_screen.dart';
import '../screens/tasks_screen.dart';
import '../services/economy_service.dart';
import '../services/plant_service.dart';
import '../services/save_service.dart';
import '../services/time_service.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/resource_bar.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget for Little Garden wiring services, persistence, and state providers.
class LittleGardenApp extends StatefulWidget {
  const LittleGardenApp({
    super.key,
    required this.plantService,
    required this.economyService,
    this.timeService,
    this.saveService,
    this.enableGrowthTicker = true,
  });

  final PlantService plantService;
  final EconomyService economyService;
  final TimeService? timeService;
  final SaveService? saveService;
  final bool enableGrowthTicker;

  @override
  State<LittleGardenApp> createState() => _LittleGardenAppState();
}

class _LittleGardenAppState extends State<LittleGardenApp> {
  late final PlayerModel _playerModel;
  late final BuddyModel _buddyModel;
  late final GardenState _gardenState;

  @override
  void initState() {
    super.initState();
    _playerModel = PlayerModel();
    _buddyModel = BuddyModel();
    _gardenState = GardenState(
      timeService: widget.timeService ?? TimeService(),
      plantService: widget.plantService,
      economyService: widget.economyService,
      saveService: widget.saveService ?? SaveService(),
      playerModel: _playerModel,
      buddyModel: _buddyModel,
      enableGrowthTicker: widget.enableGrowthTicker,
    );
    unawaited(_gardenState.initialize());
  }

  @override
  void dispose() {
    _gardenState.dispose();
    _buddyModel.dispose();
    _playerModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _playerModel),
        ChangeNotifierProvider.value(value: _buddyModel),
        ChangeNotifierProvider.value(value: _gardenState),
      ],
      child: MaterialApp(
        title: 'Little Garden',
        debugShowCheckedModeBanner: false,
        theme: GardenTheme.build(),
        home: const GardenShell(),
      ),
    );
  }
}

/// Persistent app shell hosting the top resource HUD, active tab content,
/// and bottom navigation bar.
class GardenShell extends StatefulWidget {
  const GardenShell({super.key});

  @override
  State<GardenShell> createState() => _GardenShellState();
}

class _GardenShellState extends State<GardenShell> {
  GardenTab _currentTab = GardenTab.garden;

  static const _screens = <Widget>[
    GardenScreen(),
    ShopScreen(),
    CollectionScreen(),
    BuddyScreen(),
    TasksScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GardenColors.creamBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ResourceBar(),
            Expanded(
              child: IndexedStack(
                index: _currentTab.index,
                children: _screens,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: GardenBottomNavigation(
        currentTab: _currentTab,
        onSelectTab: (tab) {
          if (tab == _currentTab) return;
          setState(() => _currentTab = tab);
        },
      ),
    );
  }
}
