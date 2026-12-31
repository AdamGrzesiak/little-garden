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
import '../widgets/bottom_navigation.dart';
import '../widgets/resource_bar.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget for Little Garden configuring state providers and theme.
class LittleGardenApp extends StatelessWidget {
  const LittleGardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerModel()),
        ChangeNotifierProvider(create: (_) => BuddyModel()),
        ChangeNotifierProvider(create: (_) => GardenState()),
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
