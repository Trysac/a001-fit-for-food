import 'package:fit_for_food_flutter_project/app.dart';
import 'package:fit_for_food_flutter_project/data/food_catalog.dart';
import 'package:fit_for_food_flutter_project/data/key_value_store.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SharedPreferencesStore.create();
  final catalog = await FoodCatalog.load();
  final controller = TrackerController(store: store, catalog: catalog);
  runApp(FitForFoodApp(controller: controller));
}
