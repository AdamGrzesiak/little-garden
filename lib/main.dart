import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'services/economy_service.dart';
import 'services/plant_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock portrait orientation for mobile gameplay.
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Load JSON game configurations before mounting the app.
  final plantService = await PlantService.loadFromAssets();
  final economyService = await EconomyService.loadFromAssets();

  runApp(
    LittleGardenApp(
      plantService: plantService,
      economyService: economyService,
    ),
  );
}
