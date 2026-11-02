import 'package:fit_for_food_flutter_project/app.dart';
import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/state/demo_seed.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/add_food/add_food_page.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

/// `--dart-define=DEMO=true` starts with sample data (for screenshots).
const bool demoMode = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final KeyValueStore store = demoMode
      ? InMemoryKeyValueStore()
      : await SharedPreferencesStore.create();
  final catalog = await FoodCatalog.load();
  final controller = TrackerController(store: store, catalog: catalog);
  var initialTab = 0;
  final navigatorKey = GlobalKey<NavigatorState>();
  if (demoMode) {
    await seedDemoData(controller);
    // Optional `?tab=1`, `?theme=light|dark` and `?onboarding=1` query
    // parameters (web only) to capture each screen for the README.
    final params = Uri.base.queryParameters;
    initialTab = int.tryParse(params['tab'] ?? '') ?? 0;
    final theme = ThemeMode.values.asNameMap()[params['theme']];
    if (theme != null) await controller.setThemeMode(theme);
    if (params['onboarding'] == '1') await controller.resetAll();
    if (params['open'] == 'addFood') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) => ChangeNotifierProvider.value(
              value: controller,
              child: const AddFoodPage(),
            ),
          ),
        );
      });
    }
  }
  runApp(
    FitForFoodApp(
      controller: controller,
      initialTab: initialTab,
      navigatorKey: navigatorKey,
    ),
  );
}
