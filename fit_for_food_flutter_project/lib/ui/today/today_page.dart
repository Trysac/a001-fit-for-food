import 'package:fit_for_food_flutter_project/domain/meal_type.dart';
import 'package:fit_for_food_flutter_project/state/tracker_controller.dart';
import 'package:fit_for_food_flutter_project/ui/add_food/add_food_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Today's diary: total calories against the target and the logged meals.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackerController>();
    final targets = controller.targets!;
    final totals = controller.todayTotals;
    final entries = controller.todayEntries;
    return Scaffold(
      appBar: AppBar(title: Text('Hi, ${controller.profile!.name}')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('today.addFood'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<bool>(
          builder: (_) => ChangeNotifierProvider.value(
              value: controller, child: const AddFoodPage()),
        )),
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${totals.kcal.round()} / ${targets.kcal} kcal',
            key: const Key('today.total'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          for (final meal in MealType.values)
            for (final e in entries.where((e) => e.meal == meal))
              ListTile(
                title: Text(e.foodName),
                subtitle: Text('${meal.label} · ${e.amount.round()} ${e.unit}'),
                trailing: Text('${e.nutrition.kcal.round()} kcal'),
              ),
        ],
      ),
    );
  }
}
